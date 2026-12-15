import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'data/auth_session.dart';
import 'data/event.dart';
import 'data/event_marker_icons.dart';
import 'data/event_query.dart';
import 'data/events_api.dart';
import 'data/locality_catalog.dart';
import 'data/locale_controller.dart';
import 'data/map_event_markers.dart';
import 'data/map_location.dart';
import 'data/search_radius.dart';
import 'event_detail_screen.dart';

import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';

import 'search_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/caliu_search_field.dart';
import 'widgets/location_settings.dart';
import 'widgets/map_event_preview.dart';

/// Hides Google POIs and place labels (demo feedback: no external info).
const String _mapStyleNoPois = '''
[
  {"featureType":"poi","stylers":[{"visibility":"off"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]}
]
''';

/// Margin outside the visible window so pins arrive before being seen.
const double _viewportMargin = 0.4;

/// Approximate center of Catalonia (no-location mode, #300).
const LatLng _cataloniaCenter = LatLng(41.70, 1.70);

/// Approximate bounds of Catalonia (#117 / #300).
final LatLngBounds _cataloniaBounds = LatLngBounds(
  southwest: const LatLng(40.52, 0.15),
  northeast: const LatLng(42.86, 3.33),
);

/// Banner of the no-location mode chosen by the user in Profile (#301).
const String _bannerDisabledByUser = 'i18n.mapBannerDisabledByUser';

enum _LocationMode {
  /// Centered on the user's position.
  user,

  /// Without usable GPS: Catalonia + manual search (#300).
  noLocation,
}

class MapView extends StatefulWidget {
  const MapView({
    super.key,
    this.isActive = true,
    this.radius,
    this.eventsApi,
    this.locationService,
    this.localeController,
    this.requestPermissionOnStart = true,
    this.authSession,
  }) : focusedEvent = null;

  const MapView.forEvent({
    super.key,
    required Event event,
    this.localeController,
  }) : focusedEvent = event,
       isActive = true,
       radius = null,
       eventsApi = null,
       locationService = null,
       authSession = null,
       requestPermissionOnStart = false;

  final Event? focusedEvent;

  /// Whether the Map tab is the visible one (the map stays mounted in the
  /// `IndexedStack`).
  final bool isActive;

  /// If false, it is only requested automatically when opening the map without
  /// a session; with a session InitialPermissions coordinates it.
  final bool requestPermissionOnStart;

  /// Injectable in tests; by default, the app's secure session.
  final AuthSessionStore? authSession;
  final SearchRadius? radius;

  /// Injectable for tests (MockClient); in production it uses the default API.
  final EventsApi? eventsApi;

  /// Injectable for the permission tests (#299 / #300).
  final MapLocationService? locationService;

  /// By default, [LocaleController.shared].
  final LocaleController? localeController;

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> with WidgetsBindingObserver {
  late final EventsApi _eventsApi = widget.eventsApi ?? EventsApi();
  late final LocaleController _locales =
      widget.localeController ?? LocaleController.shared;
  late final MapLocationService _location =
      widget.locationService ?? MapLocationService();
  late final SearchRadius _radius;
  late final AuthSessionStore _authSession =
      widget.authSession ?? AuthSession();
  Future<void>? _bootstrapping;

  GoogleMapController? mapController;
  Set<Marker> _markers = {};
  Set<ClusterManager> _clusterManagers = {};

  /// #44: event of the tapped marker (quick preview).
  Event? _selected;
  final Map<String, Event> _eventsById = {};

  bool _eventsRequestInFlight = false;
  bool _mapReadyToShow = false;
  bool _acceptCameraIdleReloads = false;
  bool _locating = false;

  LatLng _focus = _cataloniaCenter;
  _LocationMode _locationMode = _LocationMode.noLocation;
  String? _locationBanner;
  double? _markerPixelRatio;
  Map<(String, bool), BitmapDescriptor> _markerIcons = {};
  bool _permissionDeniedForever = false;

  /// Manual comarca/municipality search (no-location mode).
  List<EventLocation> _placeCatalog = const [];
  String _filterComarca = '';
  String _filterMunicipality = '';

  static const double _initialZoom = 14;
  static const double _cataloniaZoom = 7.5;

  /// Full municipality catalog (asset). The API one only aligns names.
  LocalityCatalog? _localities;
  bool _localitiesLoading = false;
  String? _localitiesError;
  LocalityOption? _selectedLocality;
  bool _placeHasNoEvents = false;
  bool _placeHasNoCoordinates = false;

  CameraPosition? _lastCamera;
  LatLngBounds? _loadedBounds;
  double? _loadedZoom;
  Timer? _cameraIdleTimer;
  int _loadGeneration = 0;

  /// ClusterManager generation (renewed when switching to cluster mode).
  int _clusterGeneration = 0;
  bool _clusteringEnabled = true;

  /// When zooming out: forces a refresh on idle (larger visible area).
  bool _pendingWideReload = false;

  /// Area where we have already confirmed there are no events (avoids a fetch
  /// loop).
  LatLngBounds? _confirmedEmptyBounds;

  /// Avoids two consecutive animations if the same cluster is tapped quickly
  /// (#115).
  bool _clusterZoomInFlight = false;

  bool get _hasUserLocation => _locationMode == _LocationMode.user;
  bool get _showingEventLocation => widget.focusedEvent?.hasLocation == true;
  bool get _hasPlaceFilter =>
      _filterComarca.isNotEmpty || _filterMunicipality.isNotEmpty;
  bool get _showManualPlaceSearch =>
      !_showingEventLocation && !_hasUserLocation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    if (_markerPixelRatio != pixelRatio) {
      _markerPixelRatio = pixelRatio;
      unawaited(_prepareMarkerIcons(pixelRatio));
    }
  }

  Future<void> _prepareMarkerIcons(double pixelRatio) async {
    final icons = await Future.wait([
      for (final category in eventMarkerStyles.keys)
        for (final selected in [false, true])
          EventMarkerIcons.load(
            category,
            selected: selected,
            devicePixelRatio: pixelRatio,
          ).then((icon) => MapEntry((category, selected), icon)),
    ]);
    if (!mounted || _markerPixelRatio != pixelRatio) return;
    setState(() {
      _markerIcons = Map.fromEntries(icons);
      if (_eventsById.isNotEmpty) {
        _applyMarkersFromEvents(
          _eventsById.values,
          recreateClusterManager: false,
        );
      }
    });
  }

  @override
  void dispose() {
    _cameraIdleTimer?.cancel();
    if (!_showingEventLocation) {
      WidgetsBinding.instance.removeObserver(this);
      _locales.removeListener(_localeChanged);
      _radius.removeListener(_radiusChanged);
      _location.preference.removeListener(_locationPreferenceChanged);
      if (widget.radius == null) _radius.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (_showingEventLocation) {
      final event = widget.focusedEvent!;
      _focus = event.location!;
      _selected = event;
      _eventsById[event.id] = event;
      _clusteringEnabled = false;
      _applyMarkersFromEvents([event], recreateClusterManager: false);
      _mapReadyToShow = true;
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    _radius = widget.radius ?? SearchRadius();
    _radius.addListener(_radiusChanged);
    _location.preference.addListener(_locationPreferenceChanged);
    _locales.addListener(_localeChanged);
    unawaited(_bootstrapping = _bootstrap());
  }

  @override
  void didUpdateWidget(covariant MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive && !_showingEventLocation) {
      unawaited(_onOpened());
    }
  }

  Future<bool> _mayRequestPermissionOnOpen() async {
    if (widget.requestPermissionOnStart) return true;
    if (!widget.isActive) return false;
    try {
      final token = await _authSession.readToken();
      return mounted && widget.isActive && (token == null || token.isEmpty);
    } catch (_) {
      // If the session cannot be verified, we do not interfere with
      // InitialPermissions.
      return false;
    }
  }

  Future<void> _onOpened() async {
    await _bootstrapping;
    if (!mounted || !widget.isActive) return;
    final requestIfNeeded = await _mayRequestPermissionOnOpen();
    if (!mounted || !widget.isActive) return;
    await _recheckPermissionOnResume(requestIfNeeded: requestIfNeeded);
  }

  void _localeChanged() {
    if (!mounted || _showingEventLocation) return;
    unawaited(_reloadKeepingPlace());
  }

  /// #301: the user enables or disables location in Profile.
  void _locationPreferenceChanged() {
    if (!mounted || _locating) return;
    unawaited(_applyLocationPreference());
  }

  Future<void> _applyLocationPreference() async {
    await _resolveAndApplyFocus(
      requestIfNeeded: true,
      forceRequestEvenIfAsked: false,
    );
    if (!mounted) return;
    await _reloadKeepingPlace();
  }

  /// On returning from Settings: if we were still without location, re-checks the
  /// permission.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_showingEventLocation || _locating) return;
    if (_locationMode != _LocationMode.noLocation) return;
    unawaited(_recheckPermissionOnResume());
  }

  /// Re-checks the permission without resetting the camera if we are still
  /// without location.
  Future<void> _recheckPermissionOnResume({
    bool requestIfNeeded = false,
  }) async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final result = await _resolveFocus(
        requestIfNeeded: requestIfNeeded,
        forceRequestEvenIfAsked: false,
      );
      if (!mounted) return;

      if (result.mode == _LocationMode.user) {
        setState(() {
          _focus = result.focus;
          _locationMode = result.mode;
          _locationBanner = result.banner;
          _permissionDeniedForever = result.deniedForever;
          _filterComarca = '';
          _filterMunicipality = '';
          _locating = false;
        });
        await _moveCameraToFocus();
        if (!mounted) return;
        _loadedBounds = null;
        _loadedZoom = null;
        _confirmedEmptyBounds = null;
        await _loadAroundFocus(focus: _focus, notifyIfEmpty: false);
        return;
      }

      // Still without location: only banner / state; keeps the camera and the place
      // filter.
      setState(() {
        _locationBanner = result.banner;
        _permissionDeniedForever = result.deniedForever;
        _locating = false;
      });
    } finally {
      if (mounted && _locating) {
        setState(() => _locating = false);
      }
    }
  }

  void _radiusChanged() {
    ++_loadGeneration;
    _loadedBounds = null;
    _loadedZoom = null;
    _confirmedEmptyBounds = null;
    setState(() {
      _markers = {};
      _clusterManagers = {};
      _selected = null;
      _eventsById.clear();
      _eventsRequestInFlight = false;
    });
    if (!_radius.locating) {
      unawaited(_showRadiusAndReload());
    }
  }

  Future<void> _showRadiusAndReload() async {
    final center = _radius.center;
    final km = _radius.radiusKm;
    if (center != null && km != null && mapController != null) {
      try {
        await mapController!.animateCamera(
          CameraUpdate.newLatLngBounds(_boundsAround(center, km), 32),
        );
      } catch (_) {
        // The map may be just being created; the filter stays active.
      }
    }
    if (mounted) await _reloadForVisibleRegion(force: true);
  }

  Future<void> _bootstrap() async {
    final requestIfNeeded = await _mayRequestPermissionOnOpen();
    if (!mounted) return;
    // #299: rationale + request only the first time; if already denied →
    // no-location mode.
    await _resolveAndApplyFocus(
      requestIfNeeded: requestIfNeeded,
      forceRequestEvenIfAsked: false,
    );
    if (!mounted) return;
    if (_showManualPlaceSearch) {
      unawaited(_ensureLocalities());
      unawaited(_ensurePlaceCatalog());
    }
    setState(() => _mapReadyToShow = true);
  }

  /// #153 / #299 / #300: GPS if possible; otherwise, Catalonia + banner + manual
  /// search.
  Future<void> _resolveAndApplyFocus({
    required bool requestIfNeeded,
    required bool forceRequestEvenIfAsked,
  }) async {
    setState(() => _locating = true);
    try {
      final result = await _resolveFocus(
        requestIfNeeded: requestIfNeeded,
        forceRequestEvenIfAsked: forceRequestEvenIfAsked,
      );
      if (!mounted) return;
      setState(() {
        _focus = result.focus;
        _locationMode = result.mode;
        _locationBanner = result.banner;
        _permissionDeniedForever = result.deniedForever;
        _locating = false;
        if (result.mode == _LocationMode.user) {
          _filterComarca = '';
          _filterMunicipality = '';
          _selectedLocality = null;
          _placeHasNoEvents = false;
          _placeHasNoCoordinates = false;
        }
      });
      if (_showManualPlaceSearch) {
        unawaited(_ensureLocalities());
        unawaited(_ensurePlaceCatalog());
      }
      await _moveCameraToFocus();
    } finally {
      if (mounted && _locating) {
        setState(() => _locating = false);
      }
    }
  }

  Future<
    ({LatLng focus, _LocationMode mode, String? banner, bool deniedForever})
  >
  _resolveFocus({
    required bool requestIfNeeded,
    required bool forceRequestEvenIfAsked,
  }) async {
    try {
      if (!await _location.isLocationAllowed()) {
        return (
          focus: _cataloniaCenter,
          mode: _LocationMode.noLocation,
          banner: _bannerDisabledByUser,
          deniedForever: false,
        );
      }

      final serviceEnabled = await _location.isServiceEnabled();
      if (!serviceEnabled) {
        return (
          focus: _cataloniaCenter,
          mode: _LocationMode.noLocation,
          banner: 'i18n.mapBannerServiceOff',
          deniedForever: false,
        );
      }

      var permission = await _location.checkPermission();
      final granted =
          permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;

      if (!granted &&
          permission != LocationPermission.deniedForever &&
          requestIfNeeded) {
        final alreadyAsked = await _location.wasPermissionRequested();
        final mayAsk =
            permission == LocationPermission.denied &&
            (!alreadyAsked || forceRequestEvenIfAsked);
        if (mayAsk) {
          final proceed = await _showLocationRationale();
          // Also marks it if cancelled («Ara no»): the rationale is shown only
          // once.
          await _location.markPermissionRequested();
          if (proceed == true) {
            permission = await _location.requestPermission();
          } else {
            return (
              focus: _cataloniaCenter,
              mode: _LocationMode.noLocation,
              banner: 'i18n.mapBannerDenied',
              deniedForever: false,
            );
          }
        }
      }

      if (permission == LocationPermission.denied) {
        return (
          focus: _cataloniaCenter,
          mode: _LocationMode.noLocation,
          banner: 'i18n.mapBannerDenied',
          deniedForever: false,
        );
      }

      if (permission == LocationPermission.deniedForever) {
        return (
          focus: _cataloniaCenter,
          mode: _LocationMode.noLocation,
          banner: 'i18n.mapBannerDeniedForever',
          deniedForever: true,
        );
      }

      final position = await _location.currentPosition();
      return (
        focus: position,
        mode: _LocationMode.user,
        banner: null,
        deniedForever: false,
      );
    } catch (_) {
      return (
        focus: _cataloniaCenter,
        mode: _LocationMode.noLocation,
        banner: 'i18n.mapBannerGpsFailed',
        deniedForever: false,
      );
    }
  }

  Future<bool?> _showLocationRationale() async {
    if (!mounted) return false;
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        key: const ValueKey('map-location-rationale'),
        title: Text(AppLocalizations.of(context).mapRationaleTitle),
        content: Text(AppLocalizations.of(context).mapRationaleBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).mapRationaleNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: CaliuColors.maroon),
            child: Text(AppLocalizations.of(context).mapRationaleContinue),
          ),
        ],
      ),
    );
  }

  Future<void> _moveCameraToFocus() async {
    if (_selectedLocality != null &&
        _locationMode != _LocationMode.user &&
        _hasPlaceFilter) {
      await _centerOnLocality(_selectedLocality!);
      return;
    }
    final controller = mapController;
    if (controller == null) return;
    try {
      if (_locationMode == _LocationMode.noLocation && !_hasPlaceFilter) {
        _lastCamera = const CameraPosition(
          target: _cataloniaCenter,
          zoom: _cataloniaZoom,
        );
        await controller.animateCamera(
          CameraUpdate.newLatLngBounds(_cataloniaBounds, 28),
        );
      } else {
        _lastCamera = CameraPosition(target: _focus, zoom: _initialZoom);
        await controller.animateCamera(
          CameraUpdate.newLatLngZoom(_focus, _initialZoom),
        );
      }
    } catch (_) {
      // The map may not be ready yet.
    }
  }

  Future<void> _offerOpenSettings() async {
    if (!mounted) return;
    if (!_location.canOpenSettings) {
      // In the browser there are no settings to open: it is explained directly.
      await openLocationSettings(context, _location);
      return;
    }
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).mapOpenSettingsTitle),
        content: Text(AppLocalizations.of(context).mapOpenSettingsBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).mapRationaleNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: CaliuColors.maroon),
            child: Text(AppLocalizations.of(context).mapOpenSettingsConfirm),
          ),
        ],
      ),
    );
    if (open == true && mounted) {
      await openLocationSettings(context, _location);
    }
  }

  Future<void> _onRecenterPressed() async {
    if (_locating) return;
    await _resolveAndApplyFocus(
      requestIfNeeded: true,
      forceRequestEvenIfAsked: true,
    );
    if (!mounted) return;
    if (_permissionDeniedForever) {
      await _offerOpenSettings();
    }
    if (!mounted) return;
    await _reloadKeepingPlace();
  }

  Future<void> _reloadKeepingPlace() async {
    _loadedBounds = null;
    _loadedZoom = null;
    _confirmedEmptyBounds = null;
    if (_hasPlaceFilter) {
      final selected = _selectedLocality;
      if (selected != null) await _centerOnLocality(selected);
      await _loadForPlaceFilter();
    } else {
      await _loadAroundFocus(focus: _focus, notifyIfEmpty: false);
    }
  }

  Future<void> _ensureLocalities() async {
    if (_localitiesLoading || _localities != null) return;
    setState(() {
      _localitiesLoading = true;
      _localitiesError = null;
    });
    try {
      final catalog = await LocalityCatalog.load();
      if (!mounted) return;
      setState(() {
        _localities = catalog;
        _localitiesLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _localitiesLoading = false;
        _localitiesError = 'i18n.mapLocationsLoadError';
      });
    }
  }

  /// Names as the API has them, to match articles («l'Hospitalet»).
  Future<void>? _placeCatalogFuture;

  Future<void> _ensurePlaceCatalog() {
    if (_placeCatalog.isNotEmpty) return Future.value();
    final pending = _placeCatalogFuture;
    if (pending != null) return pending;
    final run = _loadPlaceCatalog();
    _placeCatalogFuture = run;
    return run;
  }

  Future<void> _loadPlaceCatalog() async {
    try {
      final rows = await _eventsApi.fetchLocations();
      if (!mounted) return;
      setState(() => _placeCatalog = rows);
    } catch (_) {
      _placeCatalogFuture = null;
    }
  }

  Future<void> _onLocalitySelected(LocalityOption option) async {
    await _ensurePlaceCatalog();
    if (!mounted) return;
    final query = resolvePlaceQuery(option, _placeCatalog);
    setState(() {
      _selectedLocality = option;
      _filterComarca = query.comarca;
      _filterMunicipality = query.municipality ?? '';
      _placeHasNoEvents = false;
      _placeHasNoCoordinates = false;
      _loadedBounds = null;
      _loadedZoom = null;
      _confirmedEmptyBounds = null;
    });
    await _centerOnLocality(option);
    if (!mounted) return;
    await _loadForPlaceFilter();
  }

  Future<void> _clearPlaceFilter() async {
    setState(() {
      _selectedLocality = null;
      _filterComarca = '';
      _filterMunicipality = '';
      _placeHasNoEvents = false;
      _placeHasNoCoordinates = false;
      _focus = _cataloniaCenter;
      _loadedBounds = null;
      _loadedZoom = null;
      _confirmedEmptyBounds = null;
    });
    await _moveCameraToFocus();
    if (mounted) await _reloadForVisibleRegion(force: true);
  }

  /// Municipality: official point, zoom 12. Comarca: bounding box of its
  /// municipalities.
  Future<void> _centerOnLocality(LocalityOption option) async {
    final controller = mapController;
    if (option.isComarca) {
      final bounds = LatLngBounds(
        southwest: LatLng(option.south!, option.west!),
        northeast: LatLng(option.north!, option.east!),
      );
      _focus = _boundsCenter(bounds);
      _lastCamera = CameraPosition(target: _focus, zoom: _cataloniaZoom);
      if (controller == null) return;
      try {
        await controller.animateCamera(
          CameraUpdate.newLatLngBounds(bounds, 32),
        );
      } catch (_) {
        // The map may not be ready yet.
      }
      return;
    }
    _focus = LatLng(option.lat!, option.lng!);
    _lastCamera = CameraPosition(
      target: _focus,
      zoom: localityMunicipalityZoom,
    );
    if (controller == null) return;
    try {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(_focus, localityMunicipalityZoom),
      );
    } catch (_) {
      // The map may not be ready yet.
    }
  }

  Future<void> _loadForPlaceFilter() async {
    if (!mounted || !_hasPlaceFilter) return;
    final generation = ++_loadGeneration;
    _eventsRequestInFlight = true;
    try {
      final page = await _eventsApi.fetchEvents(
        EventQuery(
          comarca: _filterComarca.isEmpty ? null : _filterComarca,
          municipality: _filterMunicipality.isEmpty
              ? null
              : _filterMunicipality,
          limit: 250,
          price: _radius.price,
        ),
      );
      if (!mounted || generation != _loadGeneration) return;
      final withLocation = page.items.where((e) => e.hasLocation).toList();
      final byId = indexEventsWithLocation(withLocation);
      _eventsById
        ..clear()
        ..addAll(byId);
      _confirmedEmptyBounds = null;
      setState(() {
        _clusteringEnabled = shouldClusterAtZoom(
          _lastCamera?.zoom ?? _initialZoom,
        );
        _applyMarkersFromEvents(
          withLocation,
          recreateClusterManager:
              _clusteringEnabled && _clusterManagers.isEmpty,
        );
        _selected = selectionAfterReload(_selected, _eventsById);
        _eventsRequestInFlight = false;
        _placeHasNoEvents = page.items.isEmpty;
        _placeHasNoCoordinates = page.items.isNotEmpty && withLocation.isEmpty;
      });
    } on EventsApiException catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      _eventsRequestInFlight = false;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      _eventsRequestInFlight = false;
      _showMessage('i18n.mapEventsLoadError');
    }
  }

  LatLngBounds _expandBounds(LatLngBounds bounds, double marginFraction) {
    final latSpan = (bounds.northeast.latitude - bounds.southwest.latitude)
        .abs();
    final lngSpan = (bounds.northeast.longitude - bounds.southwest.longitude)
        .abs();
    final latPad = latSpan * marginFraction;
    final lngPad = lngSpan * marginFraction;
    return LatLngBounds(
      southwest: LatLng(
        bounds.southwest.latitude - latPad,
        bounds.southwest.longitude - lngPad,
      ),
      northeast: LatLng(
        bounds.northeast.latitude + latPad,
        bounds.northeast.longitude + lngPad,
      ),
    );
  }

  bool _boundsContain(LatLngBounds outer, LatLngBounds inner) {
    return outer.southwest.latitude <= inner.southwest.latitude &&
        outer.southwest.longitude <= inner.southwest.longitude &&
        outer.northeast.latitude >= inner.northeast.latitude &&
        outer.northeast.longitude >= inner.northeast.longitude;
  }

  bool _isUsableBounds(LatLngBounds bounds) {
    final latSpan = (bounds.northeast.latitude - bounds.southwest.latitude)
        .abs();
    final lngSpan = (bounds.northeast.longitude - bounds.southwest.longitude)
        .abs();
    return latSpan > 0.002 && lngSpan > 0.002 && latSpan < 40 && lngSpan < 40;
  }

  LatLng _boundsCenter(LatLngBounds bounds) {
    return LatLng(
      (bounds.southwest.latitude + bounds.northeast.latitude) / 2,
      (bounds.southwest.longitude + bounds.northeast.longitude) / 2,
    );
  }

  double _radiusKmForBounds(LatLngBounds bounds) {
    final meters = Geolocator.distanceBetween(
      bounds.southwest.latitude,
      bounds.southwest.longitude,
      bounds.northeast.latitude,
      bounds.northeast.longitude,
    );
    return (meters / 2000).clamp(3.0, 60.0);
  }

  LatLngBounds _boundsAround(LatLng center, double radiusKm) {
    final latDelta = radiusKm / 111.0;
    final lngDelta = radiusKm / 85.0;
    return LatLngBounds(
      southwest: LatLng(
        center.latitude - latDelta,
        center.longitude - lngDelta,
      ),
      northeast: LatLng(
        center.latitude + latDelta,
        center.longitude + lngDelta,
      ),
    );
  }

  Future<void> _reloadForVisibleRegion({
    bool force = false,
    bool notifyIfEmpty = false,
    bool notifyErrors = false,
  }) async {
    if (!mounted) return;

    LatLngBounds visible;
    final controller = mapController;
    if (controller != null) {
      try {
        visible = await controller.getVisibleRegion();
        if (!_isUsableBounds(visible)) {
          visible = _boundsAround(_lastCamera?.target ?? _focus, 8);
        }
      } catch (_) {
        visible = _boundsAround(_lastCamera?.target ?? _focus, 8);
      }
    } else {
      visible = _boundsAround(_lastCamera?.target ?? _focus, 8);
    }

    final zoom = _lastCamera?.zoom ?? _initialZoom;
    // Zooming out: the window grows; the loaded margin may still “contain”
    // the view and a fetch must be forced (otherwise, new areas without pins).
    final zoomedOutSinceLoad =
        _loadedZoom != null && zoom < (_loadedZoom! - 0.6);

    final alreadyConfirmedEmpty =
        _confirmedEmptyBounds != null &&
        _boundsContain(_confirmedEmptyBounds!, visible);

    if (!force) {
      // Area already known to be empty → do not insist (the manual refresh does
      // force it).
      if (alreadyConfirmedEmpty) return;
      if (_eventsRequestInFlight) return;
      if (!zoomedOutSinceLoad &&
          _loadedBounds != null &&
          _boundsContain(_loadedBounds!, visible)) {
        return;
      }
    }

    final queryBounds = _expandBounds(visible, _viewportMargin);
    final center = _boundsCenter(queryBounds);
    final radiusKm = _radiusKmForBounds(queryBounds);

    await _loadEventMarkers(
      lat: center.latitude,
      lng: center.longitude,
      radiusKm: radiusKm,
      queryBounds: queryBounds,
      notifyIfEmpty: notifyIfEmpty,
      notifyErrors: notifyErrors,
    );
  }

  Future<void> _loadAroundFocus({
    required LatLng focus,
    bool notifyIfEmpty = false,
  }) async {
    const radiusKm = 12.0;
    final queryBounds = _expandBounds(
      _boundsAround(focus, radiusKm / (1 + _viewportMargin)),
      _viewportMargin,
    );
    await _loadEventMarkers(
      lat: focus.latitude,
      lng: focus.longitude,
      radiusKm: radiusKm,
      queryBounds: queryBounds,
      notifyIfEmpty: notifyIfEmpty,
      notifyErrors: notifyIfEmpty,
    );
  }

  Future<void> _loadEventMarkers({
    required double lat,
    required double lng,
    required double radiusKm,
    required LatLngBounds queryBounds,
    bool notifyIfEmpty = false,
    bool notifyErrors = true,
  }) async {
    if (!mounted || _radius.locating) return;
    if (_hasPlaceFilter) {
      await _loadForPlaceFilter();
      return;
    }
    final selectedCenter = _radius.center;
    if (selectedCenter != null && _radius.radiusKm != null) {
      lat = selectedCenter.latitude;
      lng = selectedCenter.longitude;
      radiusKm = _radius.radiusKm!;
    }
    final generation = ++_loadGeneration;
    _eventsRequestInFlight = true;

    try {
      final events = await _eventsApi.fetchNearby(
        lat: lat,
        lng: lng,
        radiusKm: radiusKm,
        limit: 250,
        price: _radius.price,
      );
      if (!mounted || generation != _loadGeneration) return;

      final withLocation = events.where((e) => e.hasLocation).toList();
      final byId = indexEventsWithLocation(withLocation);
      _eventsById
        ..clear()
        ..addAll(byId);
      _loadedBounds = queryBounds;
      _loadedZoom = _lastCamera?.zoom ?? _initialZoom;
      // If there is nothing: mark the area so we do not request it again in a
      // loop.
      _confirmedEmptyBounds = withLocation.isEmpty ? queryBounds : null;

      setState(() {
        _clusteringEnabled = shouldClusterAtZoom(
          _lastCamera?.zoom ?? _initialZoom,
        );
        // Do not recreate the ClusterManager on every fetch: it is slow and
        // flickers.
        _applyMarkersFromEvents(
          withLocation,
          recreateClusterManager:
              _clusteringEnabled && _clusterManagers.isEmpty,
        );
        _selected = selectionAfterReload(_selected, _eventsById);
        _eventsRequestInFlight = false;
      });

      if (notifyIfEmpty && withLocation.isEmpty) {
        _showMessage(AppLocalizations.of(context).mapNoEventsInRadius);
      }
    } on EventsApiException catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      _eventsRequestInFlight = false;
      if (notifyErrors) _showMessage(e.message);
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      _eventsRequestInFlight = false;
      if (notifyErrors) {
        _showMessage('i18n.mapEventsLoadError');
      }
    }
  }

  /// Updates `_markers` / `_clusterManagers` from the in-memory events.
  ///
  /// [recreateClusterManager]: true on new loads or when returning to
  /// cluster mode (avoids ghost clusters); false if only the pins change.
  void _applyMarkersFromEvents(
    Iterable<Event> events, {
    required bool recreateClusterManager,
  }) {
    if (_clusteringEnabled &&
        (recreateClusterManager || _clusterManagers.isEmpty)) {
      _clusterGeneration++;
    }
    final markerSet = buildEventMarkerSet(
      events,
      clusterGeneration: _clusterGeneration,
      cluster: _clusteringEnabled,
      selectedEventId: _selected?.id,
      iconForEvent: (event) =>
          _markerIcons[(
            eventMarkerCategory(event.categories.firstOrNull),
            event.id == _selected?.id,
          )] ??
          BitmapDescriptor.defaultMarker,
      onTap: _selectEvent,
      onClusterTap: _onClusterTap,
    );
    _clusterManagers = markerSet.clusterManagers;
    _markers = markerSet.markers;
  }

  /// #115: when tapping a cluster, zooms the camera in (bounds, or zoom if they
  /// coincide).
  Future<void> _onClusterTap(Cluster cluster) async {
    if (_clusterZoomInFlight) return;
    final controller = mapController;
    if (controller == null) return;

    final focus = focusForClusterTap(
      bounds: cluster.bounds,
      position: cluster.position,
      currentZoom: _lastCamera?.zoom ?? _initialZoom,
      maxZoom: kMapMaxZoom,
    );

    final CameraUpdate? update = switch (focus) {
      ClusterTapFitBounds(:final bounds, :final paddingPx) =>
        CameraUpdate.newLatLngBounds(bounds, paddingPx),
      ClusterTapZoomTo(:final center, :final zoom) =>
        CameraUpdate.newLatLngZoom(center, zoom),
      ClusterTapNoop() => null,
    };
    if (update == null) return;

    _clusterZoomInFlight = true;
    try {
      await controller.animateCamera(update);
    } catch (_) {
      // Map not ready or invalid bounds.
    } finally {
      _clusterZoomInFlight = false;
    }
  }

  void _syncClusteringWithZoom(double zoom) {
    final shouldCluster = shouldClusterAtZoom(zoom);
    if (shouldCluster == _clusteringEnabled) return;
    if (!mounted) return;
    final enablingClusters = shouldCluster;
    setState(() {
      _clusteringEnabled = shouldCluster;
      // Cache pins right away (without waiting for the network).
      _applyMarkersFromEvents(
        _eventsById.values,
        recreateClusterManager: enablingClusters,
      );
    });
    if (enablingClusters) {
      // Zooming out: cache pins already visible; on idle it forces a fetch of the
      // wide area.
      _pendingWideReload = true;
      _loadedZoom = null;
      _loadedBounds = null;
      _confirmedEmptyBounds = null;
    }
  }

  void _selectEvent(Event event) {
    setState(() {
      _selected = _eventsById[event.id] ?? event;
      _applyMarkersFromEvents(
        _eventsById.values,
        recreateClusterManager: false,
      );
    });
  }

  void _clearSelection() {
    if (_selected == null) return;
    setState(() {
      _selected = null;
      _applyMarkersFromEvents(
        _eventsById.values,
        recreateClusterManager: false,
      );
    });
  }

  void _openDetail(Event event) {
    if (_showingEventLocation) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(
          eventId: event.id,
          initialEvent: _eventsById[event.id] ?? event,
        ),
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizeMessage(AppLocalizations.of(context), message)),
      ),
    );
  }

  Future<void> _refresh() async {
    _confirmedEmptyBounds = null;
    await _reloadForVisibleRegion(
      force: true,
      notifyIfEmpty: true,
      notifyErrors: true,
    );
  }

  void _onCameraMove(CameraPosition position) {
    _lastCamera = position;
    // Dissolves / groups according to the zoom (the native ClusterManager has
    // no maxZoom).
    _syncClusteringWithZoom(position.zoom);
  }

  void _onCameraIdle() {
    if (!_acceptCameraIdleReloads) return;
    _cameraIdleTimer?.cancel();
    _cameraIdleTimer = Timer(const Duration(milliseconds: 180), () {
      final force = _pendingWideReload;
      _pendingWideReload = false;
      unawaited(
        _reloadForVisibleRegion(
          force: force,
          notifyIfEmpty: false,
          notifyErrors: false,
        ),
      );
    });
  }

  Future<void> _onMapCreated(GoogleMapController controller) async {
    mapController = controller;
    _lastCamera = CameraPosition(target: _focus, zoom: _initialZoom);
    await _moveCameraToFocus();
    await _loadAroundFocus(focus: _focus, notifyIfEmpty: false);

    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    await _reloadForVisibleRegion(force: true, notifyIfEmpty: true);
    if (!mounted) return;
    _acceptCameraIdleReloads = true;
  }

  Widget _buildManualPlaceSearch() {
    final catalog = _localities;
    return Material(
      key: const ValueKey('map-manual-place-search'),
      color: CaliuColors.maroonDeep,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: CaliuSearchFieldStyle.borderSide),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => Autocomplete<LocalityOption>(
                  displayStringForOption: (option) => option.label,
                  optionsBuilder: (value) {
                    if (catalog == null) {
                      return const Iterable<LocalityOption>.empty();
                    }
                    return catalog.suggest(value.text);
                  },
                  onSelected: (option) {
                    FocusManager.instance.primaryFocus?.unfocus();
                    unawaited(_onLocalitySelected(option));
                  },
                  optionsViewBuilder: (context, onSelected, options) =>
                      CaliuSearchSuggestions<LocalityOption>(
                        width: constraints.maxWidth,
                        options: options,
                        displayStringForOption: (option) => option.label,
                        onSelected: onSelected,
                      ),
                  fieldViewBuilder:
                      (context, controller, focusNode, onSubmitted) {
                        final l10n = AppLocalizations.of(context);
                        return TextField(
                          key: const ValueKey('map-locality-field'),
                          controller: controller,
                          focusNode: focusNode,
                          style: CaliuSearchFieldStyle.textStyle,
                          cursorColor: CaliuSearchFieldStyle.foregroundColor,
                          decoration: CaliuSearchFieldStyle.decoration(
                            hintText: l10n.mapLocalityHint,
                            suffixIcon: ListenableBuilder(
                              listenable: controller,
                              builder: (context, _) {
                                if (controller.text.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                return IconButton(
                                  color: CaliuSearchFieldStyle.foregroundColor,
                                  tooltip: l10n.searchClear,
                                  onPressed: () {
                                    controller.clear();
                                    unawaited(_clearPlaceFilter());
                                  },
                                  icon: const Icon(Icons.close, size: 18),
                                );
                              },
                            ),
                          ),
                          onChanged: (text) {
                            final selected = _selectedLocality;
                            if (selected != null && text != selected.label) {
                              unawaited(_clearPlaceFilter());
                            }
                          },
                          onSubmitted: (_) => onSubmitted(),
                        );
                      },
                ),
              ),
              if (_localitiesError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    localizeMessage(
                      AppLocalizations.of(context),
                      _localitiesError!,
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: CaliuColors.beige,
                    ),
                  ),
                ),
              if (_placeHasNoEvents || _placeHasNoCoordinates)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _placeHasNoCoordinates
                        ? AppLocalizations.of(context).mapNoCoordinatesForPlace
                        : AppLocalizations.of(context).mapNoEventsForPlace,
                    key: const ValueKey('map-locality-empty'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: CaliuColors.beige,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Text(AppLocalizations.of(context).mapTitle),
        actions: _showingEventLocation
            ? null
            : [
                IconButton(
                  tooltip: _hasUserLocation
                      ? AppLocalizations.of(context).mapRecenter
                      : AppLocalizations.of(context).mapEnableLocation,
                  onPressed: _locating ? null : _onRecenterPressed,
                  icon: _locating
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          _hasUserLocation
                              ? Icons.my_location
                              : Icons.location_disabled,
                        ),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).mapSearch,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SearchScreen(
                          radius: _radius,
                          api: _eventsApi,
                          initialLocation: _hasPlaceFilter
                              ? EventLocation(
                                  comarca: _filterComarca,
                                  municipality: _filterMunicipality,
                                )
                              : null,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.search),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).mapRefresh,
                  onPressed: _eventsRequestInFlight ? null : _refresh,
                  icon: const Icon(Icons.refresh),
                ),
              ],
      ),
      body: !_mapReadyToShow
          ? const ColoredBox(color: CaliuColors.beige)
          : Column(
              children: [
                if (_locationBanner != null)
                  Material(
                    key: const ValueKey('map-location-banner'),
                    color: CaliuColors.beigeCard,
                    child: ListTile(
                      dense: true,
                      leading: Icon(
                        _permissionDeniedForever
                            ? Icons.location_off
                            : Icons.location_city,
                        color: CaliuColors.maroon,
                      ),
                      title: Text(
                        localizeMessage(
                          AppLocalizations.of(context),
                          _locationBanner!,
                        ),
                        style: const TextStyle(fontSize: 13),
                      ),
                      trailing: _locationBanner == _bannerDisabledByUser
                          ? null
                          : _permissionDeniedForever
                          ? TextButton(
                              key: const ValueKey('map-location-settings'),
                              onPressed: () =>
                                  openLocationSettings(context, _location),
                              child: Text(
                                AppLocalizations.of(context).mapSettings,
                              ),
                            )
                          : TextButton(
                              onPressed: _locating ? null : _onRecenterPressed,
                              child: Text(
                                AppLocalizations.of(context).mapRetry,
                              ),
                            ),
                    ),
                  ),
                if (_showManualPlaceSearch) _buildManualPlaceSearch(),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: GoogleMap(
                          onMapCreated: _showingEventLocation
                              ? null
                              : _onMapCreated,
                          style: _mapStyleNoPois,
                          initialCameraPosition: CameraPosition(
                            target: _focus,
                            zoom: _hasUserLocation
                                ? _initialZoom
                                : _cataloniaZoom,
                          ),
                          // #117: camera restricted to Catalonia.
                          cameraTargetBounds: _showingEventLocation
                              ? CameraTargetBounds.unbounded
                              : CameraTargetBounds(_cataloniaBounds),
                          minMaxZoomPreference: const MinMaxZoomPreference(
                            7,
                            kMapMaxZoom,
                          ),
                          // #153: only if we have permission (avoids odd behavior).
                          myLocationEnabled: _hasUserLocation,
                          myLocationButtonEnabled: false,
                          mapToolbarEnabled: false,
                          compassEnabled: true,
                          // #114/#115: native clustering + zoom when tapping the
                          // cluster.
                          clusterManagers: _clusterManagers,
                          markers: _markers,
                          onCameraMove: _showingEventLocation
                              ? null
                              : _onCameraMove,
                          onCameraIdle: _showingEventLocation
                              ? null
                              : _onCameraIdle,
                          // #44: tapping the map outside a marker closes the preview.
                          onTap: (_) => _clearSelection(),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: MapEventPreview(
                          selected: _selected,
                          active: widget.isActive,
                          closeOnBack: !_showingEventLocation,
                          onOpen: _openDetail,
                          onClose: _clearSelection,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

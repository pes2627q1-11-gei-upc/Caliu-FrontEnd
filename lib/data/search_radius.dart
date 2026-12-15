import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'event_query.dart';
import 'location_preference.dart';

/// State shared by the search and the map; it does not modify the preferences.
class SearchRadius extends ChangeNotifier {
  SearchRadius({
    Future<LatLng> Function()? locate,
    LocationPreference? preference,
    bool followPreference = true,
  }) : _preference = preference ?? LocationPreference.shared,
       _locate =
           locate ??
           (() => _currentPosition(preference ?? LocationPreference.shared)) {
    if (followPreference) _preference.addListener(_preferenceChanged);
  }

  static const minKm = 0.1;
  static const maxKm = 500.0;
  static const unavailableMessage = 'i18n.searchLocationRequired';
  static const disabledMessage = 'i18n.mapBannerDisabledByUser';
  final LocationPreference _preference;
  final Future<LatLng> Function() _locate;
  LatLng? center;
  double? radiusKm;

  /// Confirmed price filter (#157): `free` | `paid` | null.
  String? price;
  bool locating = false;
  String? error;
  bool _disposed = false;
  int _generation = 0;

  /// Editing copy: it shares the GPS provider, but does not notify the map.
  SearchRadius fork() =>
      SearchRadius(
          locate: _locate,
          preference: _preference,
          followPreference: false,
        )
        ..center = center
        ..radiusKm = radiusKm
        ..price = price;

  /// #301: without location, filtering with the last position cannot continue.
  void _preferenceChanged() {
    if (_preference.enabled || _disposed) return;
    if (center == null && radiusKm == null && !locating) return;
    clear();
  }

  void adopt(SearchRadius draft) {
    ++_generation;
    center = draft.center;
    radiusKm = draft.radiusKm;
    price = draft.price;
    locating = false;
    error = null;
    notifyListeners();
  }

  /// Updates the provisional (draft) or confirmed price and notifies.
  void updatePrice(String? value) {
    assert(
      EventPriceFilter.isValid(value),
      'price ha de ser free, paid o null',
    );
    if (price == value) return;
    price = value;
    notifyListeners();
  }

  Future<void> apply(double km) async {
    if (!km.isFinite || km < minKm || km > maxKm) {
      throw ArgumentError.value(km, 'km');
    }
    final generation = ++_generation;
    if (center != null) {
      radiusKm = km;
      error = null;
      notifyListeners();
      return;
    }
    locating = true;
    radiusKm = null;
    center = null;
    error = null;
    notifyListeners();
    try {
      final position = await _locate();
      if (_disposed || generation != _generation) return;
      center = position;
      radiusKm = km;
    } catch (_) {
      if (_disposed || generation != _generation) return;
      error = _preference.enabled ? unavailableMessage : disabledMessage;
    }
    if (_disposed || generation != _generation) return;
    locating = false;
    notifyListeners();
  }

  /// Removes the radius and cancels the pending location lookup.
  void clear() {
    ++_generation;
    radiusKm = null;
    center = null;
    locating = false;
    error = null;
    notifyListeners();
  }

  void clearAll() {
    price = null;
    clear();
  }

  static Future<LatLng> _currentPosition(LocationPreference preference) async {
    await preference.load();
    if (!preference.enabled) {
      throw StateError('Location denied');
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw StateError('Location disabled');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw StateError('Location denied');
    }
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
      timeLimit: const Duration(seconds: 15),
    );
    return LatLng(position.latitude, position.longitude);
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _preference.removeListener(_preferenceChanged);
    super.dispose();
  }
}

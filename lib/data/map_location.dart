import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'location_preference.dart';

/// Accés a GPS i permisos del mapa. Injectable als tests.
class MapLocationService {
  MapLocationService({
    Future<bool> Function()? isServiceEnabled,
    Future<LocationPermission> Function()? checkPermission,
    Future<LocationPermission> Function()? requestPermission,
    Future<LatLng> Function()? currentPosition,
    Future<bool> Function()? openAppSettings,
    Future<bool> Function()? wasPermissionRequested,
    Future<void> Function()? markPermissionRequested,
    FlutterSecureStorage? storage,
    LocationPreference? preference,
    bool isWeb = kIsWeb,
  }) : preference = preference ?? LocationPreference.shared,
       canOpenSettings = !isWeb,
       _isServiceEnabled =
           isServiceEnabled ?? Geolocator.isLocationServiceEnabled,
       _checkPermission = checkPermission ?? Geolocator.checkPermission,
       _requestPermission = requestPermission ?? Geolocator.requestPermission,
       _currentPosition = currentPosition ?? _defaultCurrentPosition,
       _openAppSettings = openAppSettings ?? Geolocator.openAppSettings,
       _wasPermissionRequested =
           wasPermissionRequested ??
           (() => _defaultWasAsked(storage ?? const FlutterSecureStorage())),
       _markPermissionRequested =
           markPermissionRequested ??
           (() => _defaultMarkAsked(storage ?? const FlutterSecureStorage()));

  static const _askedKey = 'map_location_permission_asked';

  /// Preferència «usar la meva ubicació» (#301): si és false, no es llegeix GPS.
  final LocationPreference preference;

  /// Des del navegador no es pot obrir la configuració del sistema
  /// (`geolocator_web` llança una excepció): cal explicar-ho a l'usuari.
  final bool canOpenSettings;

  final Future<bool> Function() _isServiceEnabled;
  final Future<LocationPermission> Function() _checkPermission;
  final Future<LocationPermission> Function() _requestPermission;
  final Future<LatLng> Function() _currentPosition;
  final Future<bool> Function() _openAppSettings;
  final Future<bool> Function() _wasPermissionRequested;
  final Future<void> Function() _markPermissionRequested;

  Future<bool> isServiceEnabled() => _isServiceEnabled();

  Future<LocationPermission> checkPermission() => _checkPermission();

  /// Carrega la preferència i diu si es pot llegir la ubicació del dispositiu.
  Future<bool> isLocationAllowed() async {
    await preference.load();
    return preference.enabled;
  }

  Future<LocationPermission> requestPermission() async {
    if (!await isLocationAllowed()) return LocationPermission.denied;
    return _requestPermission();
  }

  /// Únic punt de lectura de posició del mapa: respecta la preferència.
  Future<LatLng> currentPosition() async {
    if (!await isLocationAllowed()) {
      throw StateError('i18n.mapBannerDisabledByUser');
    }
    return _currentPosition();
  }

  /// Obre la configuració de l'app. `false` si no s'ha pogut obrir (web o error).
  Future<bool> openAppSettings() async {
    if (!canOpenSettings) return false;
    try {
      return await _openAppSettings();
    } catch (_) {
      return false;
    }
  }

  Future<bool> wasPermissionRequested() => _wasPermissionRequested();

  Future<void> markPermissionRequested() => _markPermissionRequested();

  static Future<LatLng> _defaultCurrentPosition() async {
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
      timeLimit: const Duration(seconds: 8),
    );
    return LatLng(position.latitude, position.longitude);
  }

  static Future<bool> _defaultWasAsked(FlutterSecureStorage storage) async {
    try {
      return await storage.read(key: _askedKey) == '1';
    } catch (_) {
      return false;
    }
  }

  static Future<void> _defaultMarkAsked(FlutterSecureStorage storage) async {
    try {
      await storage.write(key: _askedKey, value: '1');
    } catch (_) {
      // Sense persistència: el mode sense ubicació continua funcionant.
    }
  }
}

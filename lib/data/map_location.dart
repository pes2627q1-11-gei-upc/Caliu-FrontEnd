import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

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
  }) : _isServiceEnabled =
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

  final Future<bool> Function() _isServiceEnabled;
  final Future<LocationPermission> Function() _checkPermission;
  final Future<LocationPermission> Function() _requestPermission;
  final Future<LatLng> Function() _currentPosition;
  final Future<bool> Function() _openAppSettings;
  final Future<bool> Function() _wasPermissionRequested;
  final Future<void> Function() _markPermissionRequested;

  Future<bool> isServiceEnabled() => _isServiceEnabled();

  Future<LocationPermission> checkPermission() => _checkPermission();

  Future<LocationPermission> requestPermission() => _requestPermission();

  Future<LatLng> currentPosition() => _currentPosition();

  Future<bool> openAppSettings() => _openAppSettings();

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

import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_session.dart';
import 'map_location.dart';
import 'push_notifications.dart';

/// Primera entrada amb sessió: notificacions i després ubicació, un cop
/// per instal·lació. No forma part de la càrrega de dades del compte.
class InitialPermissions {
  InitialPermissions({
    required this._session,
    required this._enablePush,
    required this._location,
    this._preferences,
  });

  static final shared = InitialPermissions(
    session: AuthSession(),
    enablePush: PushNotificationService.shared.enable,
    location: MapLocationService(),
  );

  static const preferenceKey = 'initial_permissions_requested';

  final AuthSessionStore _session;
  final Future<void> Function() _enablePush;
  final MapLocationService _location;
  SharedPreferences? _preferences;
  Future<void>? _requesting;
  bool _attempted = false;

  /// [canRequest] comprova que la pantalla principal continua visible.
  /// Les crides simultànies comparteixen la mateixa seqüència.
  Future<void> requestOnce({required bool Function() canRequest}) =>
      _requesting ??= _request(canRequest)
          .whenComplete(() => _requesting = null);

  Future<bool> _hasSession() async {
    final token = await _session.readToken();
    return token != null && token.isNotEmpty;
  }

  Future<bool> _canRequest(bool Function() canRequest) async =>
      canRequest() && await _hasSession() && canRequest();

  Future<void> _request(bool Function() canRequest) async {
    try {
      if (_attempted || !await _canRequest(canRequest)) return;
      final prefs = _preferences ??= await SharedPreferences.getInstance();
      if (prefs.getBool(preferenceKey) == true) {
        _attempted = true;
        return;
      }
      if (!await _canRequest(canRequest)) return;
      // Abans dels diàlegs: una denegació o un reinici no els ha de repetir.
      _attempted = true;
      if (!await prefs.setBool(preferenceKey, true)) return;
      if (!await _canRequest(canRequest)) return;
      try {
        await _enablePush();
      } catch (_) {
        // Un error de notificacions no impedeix demanar la ubicació.
      }
      if (!await _canRequest(canRequest)) return;
      if (!await _location.isLocationAllowed() || !canRequest()) return;
      // El mapa pot haver-ho demanat abans d'iniciar sessió, fins i tot
      // si l'usuari ho ha denegat o ha tancat la raó amb «Ara no».
      if (await _location.wasPermissionRequested()) return;
      // El mapa no ha de repetir automàticament la raó després d'una denegació.
      await _location.markPermissionRequested();
      final permission = await _location.checkPermission();
      if (permission == LocationPermission.denied &&
          await _canRequest(canRequest)) {
        await _location.requestPermission();
      }
    } catch (_) {
      // La persistència i els plugins poden fallar: l'app continua igual.
    }
  }
}

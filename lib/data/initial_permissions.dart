import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_session.dart';
import 'map_location.dart';
import 'push_notifications.dart';

/// First signed-in entry: notifications and then location, once
/// per installation. It is not part of the account data load.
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

  /// [canRequest] checks that the main screen is still visible.
  /// Simultaneous calls share the same sequence.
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
      // Before the dialogs: a denial or a restart must not repeat them.
      _attempted = true;
      if (!await prefs.setBool(preferenceKey, true)) return;
      if (!await _canRequest(canRequest)) return;
      try {
        await _enablePush();
      } catch (_) {
        // A notifications error does not prevent asking for the location.
      }
      if (!await _canRequest(canRequest)) return;
      if (!await _location.isLocationAllowed() || !canRequest()) return;
      // The map may have asked for it before signing in, even
      // if the user denied it or closed the rationale with «Ara no».
      if (await _location.wasPermissionRequested()) return;
      // The map must not automatically repeat the rationale after a denial.
      await _location.markPermissionRequested();
      final permission = await _location.checkPermission();
      if (permission == LocationPermission.denied &&
          await _canRequest(canRequest)) {
        await _location.requestPermission();
      }
    } catch (_) {
      // Persistence and plugins may fail: the app continues the same.
    }
  }
}

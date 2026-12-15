import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'approx_location_api.dart';
import 'auth_session.dart';
import 'device_tokens_api.dart';
import 'location_preference.dart';
import 'push_notifications.dart';
import 'recommendations_location.dart';

/// Reads the device location without asking for permission, or null if it is
/// not possible (preference disabled, no permission or no service).
typedef NearbyLocationReader = Future<RecommendationsLocation?> Function(
  LocationPreference preference,
);

Future<RecommendationsLocation?> _readLocation(LocationPreference preference) =>
    recommendationsLocationIfAllowed(preference: preference);

/// Approximate location for nearby event notifications (H.U #20, #401).
///
/// With a session, it sends the backend the device location rounded to about
/// 1 km (`PUT /users/me/location`), only if the app already has the permission
/// (it never asks for it) and the user has not disabled «Usar la meva
/// ubicació». It sends it again if it has changed or if more than [resendAfter]
/// has passed, so the backend does not consider it expired. When the user
/// disables location, it deletes it from the backend (`DELETE`).
///
/// [UserDataSync] calls it when opening the app and signing in ([load]) and
/// when signing out ([clear]). Only on Android and iOS: the web does not
/// receive push notifications. It never fails and never writes the location to
/// the logs.
class NearbyLocationSync {
  NearbyLocationSync({
    required this._api,
    required this._session,
    required this.preference,
    required this._platform,
    this._read = _readLocation,
    this._preferences = SharedPreferences.getInstance,
    this._clock = DateTime.now,
  }) : _wasEnabled = preference.enabled {
    preference.addListener(_onPreferenceChanged);
  }

  /// App instance.
  static final NearbyLocationSync shared = NearbyLocationSync(
    api: HttpApproxLocationApi(),
    session: AuthSession(),
    preference: LocationPreference.shared,
    platform: currentDevicePlatform(),
  );

  /// It is sent again even if it has not changed: the backend discards
  /// locations older than 30 days.
  static const resendAfter = Duration(hours: 12);

  /// Last location sent from this device: `lat,lng,milliseconds`.
  static const sentKey = 'nearby_location_sent';

  final ApproxLocationApi _api;
  final AuthSessionStore _session;
  final LocationPreference preference;
  final DevicePlatform? _platform;
  final NearbyLocationReader _read;
  final Future<SharedPreferences> Function() _preferences;
  final DateTime Function() _clock;

  /// Pending deletion (`DELETE`) that could not be done yet: without a session
  /// or with an error. It is retried on every [load] while location is
  /// disabled.
  static const pendingRemovalKey = 'nearby_location_removal_pending';

  bool _wasEnabled;
  Future<void>? _loading;
  Future<void>? _removing;

  /// Changes when disabling location and when signing out: a read or a
  /// send started before no longer writes anything (see [_isStale]).
  int _generation = 0;

  /// Rounds to 2 decimals (about 1 km), like the backend: the exact position
  /// never leaves the device.
  static double approximate(double value) => (value * 100).round() / 100;

  /// Sends the location if needed or, if it is disabled, retries the pending
  /// deletion. Calls made while one is in progress share it.
  Future<void> load() {
    final current = _loading;
    if (current != null) return current;
    late final Future<void> loading;
    loading = _sync().whenComplete(() {
      if (identical(_loading, loading)) _loading = null;
    });
    return _loading = loading;
  }

  Future<void> _sync() async {
    if (_platform == null) return;
    // An ongoing deletion finishes first: this way it cannot arrive after the
    // PUT.
    await _removing;
    await preference.load();
    if (preference.enabled) {
      await _send();
    } else {
      await _retryRemoval();
    }
  }

  bool _isStale(int generation) =>
      generation != _generation || !preference.enabled;

  Future<void> _send() async {
    final generation = _generation;
    try {
      final token = await _session.readToken();
      if (token == null || token.isEmpty || _isStale(generation)) return;
      final location = await _read(preference);
      if (location == null || _isStale(generation)) return;
      final lat = approximate(location.lat);
      final lng = approximate(location.lng);
      final prefs = await _preferences();
      final now = _clock();
      if (_isStale(generation) ||
          _alreadySent(prefs.getString(sentKey), lat, lng, now)) {
        return;
      }
      await _api.save(authToken: token, lat: lat, lng: lng);
      // If meanwhile it was disabled or the session was closed, it is not
      // remembered: the deletion waits for this send and arrives after it.
      if (_isStale(generation)) return;
      await prefs.setString(sentKey, '$lat,$lng,${now.millisecondsSinceEpoch}');
      await prefs.remove(pendingRemovalKey);
    } catch (error) {
      _logFailure('enviar la ubicació', error);
    }
  }

  bool _alreadySent(String? saved, double lat, double lng, DateTime now) {
    final parts = saved?.split(',') ?? const <String>[];
    if (parts.length != 3) return false;
    final sentAt = int.tryParse(parts[2]);
    return double.tryParse(parts[0]) == lat &&
        double.tryParse(parts[1]) == lng &&
        sentAt != null &&
        now.difference(DateTime.fromMillisecondsSinceEpoch(sentAt)) <
            resendAfter;
  }

  /// On sign-out: whatever is still in progress no longer writes anything, and
  /// the next account does its own load and sends its location.
  void clear() {
    _generation++;
    _loading = null;
    _forgetSent().ignore();
  }

  Future<void> _forgetSent() async {
    try {
      await (await _preferences()).remove(sentKey);
    } catch (error) {
      _logFailure('oblidar la ubicació enviada', error);
    }
  }

  // It also fires when loading the saved preference: if it was disabled,
  // the deletion is repeated (it is idempotent) and so it is done even if a
  // previous attempt had failed.
  void _onPreferenceChanged() {
    final enabled = preference.enabled;
    if (enabled == _wasEnabled) return;
    _wasEnabled = enabled;
    (enabled ? load() : _remove()).ignore();
  }

  /// Disabling location: invalidates the ongoing reads and sends,
  /// waits for them to finish and, last, deletes it from the backend.
  Future<void> _remove() {
    if (_platform == null) return Future<void>.value();
    _generation++;
    final inFlight = _loading;
    _loading = null;
    return _removing = _removeAfter(inFlight)
        .whenComplete(() => _removing = null);
  }

  Future<void> _removeAfter(Future<void>? inFlight) async {
    try {
      final prefs = await _preferences();
      await prefs.setBool(pendingRemovalKey, true);
      await prefs.remove(sentKey);
    } catch (error) {
      _logFailure('oblidar la ubicació enviada', error);
    }
    // A PUT that had already gone out must arrive before the DELETE.
    await inFlight;
    await _retryRemoval();
  }

  /// Performs the pending deletion, if there is one and there is a session. If
  /// it fails, it stays pending for the next load.
  Future<void> _retryRemoval() async {
    try {
      final prefs = await _preferences();
      if (prefs.getBool(pendingRemovalKey) != true) return;
      final token = await _session.readToken();
      if (token == null || token.isEmpty) return;
      await _api.remove(authToken: token);
      if (preference.enabled) return; // re-enabled: it will be sent
      await prefs.remove(pendingRemovalKey);
    } catch (error) {
      _logFailure('esborrar la ubicació', error);
    }
  }

  // Only the error type: never the location or the token.
  void _logFailure(String action, Object error) {
    debugPrint(
      'Esdeveniments propers: no s’ha pogut $action (${error.runtimeType}).',
    );
  }
}

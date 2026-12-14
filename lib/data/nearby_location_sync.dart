import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'approx_location_api.dart';
import 'auth_session.dart';
import 'device_tokens_api.dart';
import 'location_preference.dart';
import 'push_notifications.dart';
import 'recommendations_location.dart';

/// Llegeix la ubicació del dispositiu sense demanar permís, o null si no es
/// pot (preferència desactivada, sense permís o sense servei).
typedef NearbyLocationReader = Future<RecommendationsLocation?> Function(
  LocationPreference preference,
);

Future<RecommendationsLocation?> _readLocation(LocationPreference preference) =>
    recommendationsLocationIfAllowed(preference: preference);

/// Ubicació aproximada per als avisos d'esdeveniments propers (H.U #20, #401).
///
/// Amb sessió, envia al backend la ubicació del dispositiu arrodonida a uns
/// 1 km (`PUT /users/me/location`), només si l'app ja té el permís (mai el
/// demana) i l'usuari no ha desactivat «Usar la meva ubicació». La torna a
/// enviar si ha canviat o si fa més de [resendAfter], perquè el backend no la
/// doni per caducada. Quan l'usuari desactiva la ubicació, l'esborra del
/// backend (`DELETE`).
///
/// [UserDataSync] la crida en obrir l'app i en entrar ([load]) i en tancar la
/// sessió ([clear]). Només a Android i iOS: el web no rep notificacions push.
/// No falla mai i no escriu mai la ubicació als logs.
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

  /// Instància de l'app.
  static final NearbyLocationSync shared = NearbyLocationSync(
    api: HttpApproxLocationApi(),
    session: AuthSession(),
    preference: LocationPreference.shared,
    platform: currentDevicePlatform(),
  );

  /// Es torna a enviar encara que no hagi canviat: el backend descarta les
  /// ubicacions de fa més de 30 dies.
  static const resendAfter = Duration(hours: 12);

  /// Última ubicació enviada en aquest dispositiu: `lat,lng,mil·lisegons`.
  static const sentKey = 'nearby_location_sent';

  final ApproxLocationApi _api;
  final AuthSessionStore _session;
  final LocationPreference preference;
  final DevicePlatform? _platform;
  final NearbyLocationReader _read;
  final Future<SharedPreferences> Function() _preferences;
  final DateTime Function() _clock;

  bool _wasEnabled;
  Future<void>? _loading;

  /// Arrodoneix a 2 decimals (uns 1 km), com el backend: la posició exacta no
  /// surt mai del dispositiu.
  static double approximate(double value) => (value * 100).round() / 100;

  /// Envia la ubicació si cal. Les crides mentre n'hi ha una en curs la
  /// comparteixen.
  Future<void> load() =>
      _loading ??= _send().whenComplete(() => _loading = null);

  Future<void> _send() async {
    if (_platform == null) return;
    try {
      final token = await _session.readToken();
      if (token == null || token.isEmpty) return;
      final location = await _read(preference);
      if (location == null) return;
      final lat = approximate(location.lat);
      final lng = approximate(location.lng);
      final prefs = await _preferences();
      final now = _clock();
      if (_alreadySent(prefs.getString(sentKey), lat, lng, now)) return;
      await _api.save(authToken: token, lat: lat, lng: lng);
      await prefs.setString(sentKey, '$lat,$lng,${now.millisecondsSinceEpoch}');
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

  /// En tancar la sessió: el compte següent ha d'enviar la seva.
  void clear() => _forgetSent().ignore();

  Future<void> _forgetSent() async {
    try {
      await (await _preferences()).remove(sentKey);
    } catch (error) {
      _logFailure('oblidar la ubicació enviada', error);
    }
  }

  // També salta en carregar la preferència desada: si estava desactivada,
  // l'esborrat es repeteix (és idempotent) i així es fa encara que un intent
  // anterior hagués fallat.
  void _onPreferenceChanged() {
    final enabled = preference.enabled;
    if (enabled == _wasEnabled) return;
    _wasEnabled = enabled;
    (enabled ? load() : _remove()).ignore();
  }

  Future<void> _remove() async {
    if (_platform == null) return;
    await _forgetSent();
    try {
      final token = await _session.readToken();
      if (token == null || token.isEmpty) return;
      await _api.remove(authToken: token);
    } catch (error) {
      _logFailure('esborrar la ubicació', error);
    }
  }

  // Només el tipus d'error: mai la ubicació ni el token.
  void _logFailure(String action, Object error) {
    debugPrint(
      'Esdeveniments propers: no s’ha pogut $action (${error.runtimeType}).',
    );
  }
}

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

  /// Esborrament pendent (`DELETE`) que encara no s'ha pogut fer: sense sessió
  /// o amb un error. Es reintenta a cada [load] mentre la ubicació estigui
  /// desactivada.
  static const pendingRemovalKey = 'nearby_location_removal_pending';

  bool _wasEnabled;
  Future<void>? _loading;
  Future<void>? _removing;

  /// Canvia en desactivar la ubicació i en tancar la sessió: una lectura o un
  /// enviament començats abans ja no escriuen res (vegeu [_isStale]).
  int _generation = 0;

  /// Arrodoneix a 2 decimals (uns 1 km), com el backend: la posició exacta no
  /// surt mai del dispositiu.
  static double approximate(double value) => (value * 100).round() / 100;

  /// Envia la ubicació si cal o, si està desactivada, reintenta l'esborrament
  /// pendent. Les crides mentre n'hi ha una en curs la comparteixen.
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
    // Un esborrament en curs acaba abans: així no pot arribar després del PUT.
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
      // Si mentrestant s'ha desactivat o s'ha tancat la sessió, no es recorda:
      // l'esborrament espera aquest enviament i arriba després.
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

  /// En tancar la sessió: el que encara és en curs ja no escriu res, i el
  /// compte següent fa la seva pròpia càrrega i envia la seva ubicació.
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

  // També salta en carregar la preferència desada: si estava desactivada,
  // l'esborrat es repeteix (és idempotent) i així es fa encara que un intent
  // anterior hagués fallat.
  void _onPreferenceChanged() {
    final enabled = preference.enabled;
    if (enabled == _wasEnabled) return;
    _wasEnabled = enabled;
    (enabled ? load() : _remove()).ignore();
  }

  /// Desactivar la ubicació: invalida les lectures i els enviaments en curs,
  /// n'espera l'acabament i, en últim lloc, l'esborra del backend.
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
    // Un PUT que ja havia sortit ha d'arribar abans que el DELETE.
    await inFlight;
    await _retryRemoval();
  }

  /// Fa l'esborrament pendent, si n'hi ha i hi ha sessió. Si falla, queda
  /// pendent per a la propera càrrega.
  Future<void> _retryRemoval() async {
    try {
      final prefs = await _preferences();
      if (prefs.getBool(pendingRemovalKey) != true) return;
      final token = await _session.readToken();
      if (token == null || token.isEmpty) return;
      await _api.remove(authToken: token);
      if (preference.enabled) return; // s'ha tornat a activar: ja s'enviarà
      await prefs.remove(pendingRemovalKey);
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

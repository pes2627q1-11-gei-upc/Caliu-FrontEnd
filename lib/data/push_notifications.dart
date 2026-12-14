import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_session.dart';
import 'device_tokens_api.dart';
import 'firebase_push_messaging.dart';

/// El que l'app necessita de Firebase Cloud Messaging. Als tests es fa servir
/// una implementació falsa: no cal Firebase real.
abstract interface class PushMessaging {
  /// Inicialitza Firebase. Llança si l'app no té la configuració de Firebase.
  Future<void> initialize();

  /// Demana el permís de notificacions (iOS i Android 13+). `true` si es pot
  /// notificar.
  Future<bool> requestPermission();

  /// `true` si ja es pot notificar, sense mostrar cap diàleg.
  Future<bool> hasPermission();

  Future<String?> getToken();

  Stream<String> get onTokenRefresh;

  /// Invalida el token d'aquest dispositiu: FCM deixa d'entregar-hi missatges.
  Future<void> deleteToken();

  /// Dades (`data`) de la notificació que ha obert l'app des de tancada.
  Future<Map<String, String>?> initialNotification();

  /// Dades de les notificacions que obren l'app des de segon pla.
  Stream<Map<String, String>> get onNotificationOpened;
}

/// Rep les dades (`data`) d'una notificació que l'usuari ha tocat.
typedef PushNotificationHandler = void Function(Map<String, String> data);

/// Tipus de les notificacions de recordatori «Hi aniré» (backend #271).
const eventReminderType = 'event_reminder';

/// Tipus del recordatori «Hi aniré» del dia abans, a les 18:00 (backend #404).
const eventReminderDayBeforeType = 'event_reminder_day_before';

/// Tipus de les notificacions d'un missatge nou al xat d'un esdeveniment
/// (backend #401).
const eventChatType = 'event_chat';

/// Tipus de les notificacions d'esdeveniments nous a prop (backend #401).
const nearbyEventType = 'nearby_event';

/// Id de l'esdeveniment si [data] és una notificació del tipus [type]
/// (`{ type, eventId }`); si no, null.
String? _eventIdOf(Map<String, String> data, String type) {
  if (data['type'] != type) return null;
  final id = data['eventId'];
  return id == null || id.isEmpty ? null : id;
}

/// Id de l'esdeveniment si [data] és d'un recordatori «Hi aniré», el del
/// mateix dia (`event_reminder`) o el del dia abans
/// (`event_reminder_day_before`, #404); si no, null.
String? eventReminderId(Map<String, String> data) =>
    _eventIdOf(data, eventReminderType) ??
    _eventIdOf(data, eventReminderDayBeforeType);

/// Id de l'esdeveniment si [data] és d'un missatge nou al xat
/// (`{ type: 'event_chat', eventId }`); si no, null.
String? eventChatId(Map<String, String> data) =>
    _eventIdOf(data, eventChatType);

/// Id de l'esdeveniment (el primer de l'avís) si [data] és d'esdeveniments
/// nous a prop (`{ type: 'nearby_event', eventId }`); si no, null.
String? nearbyEventId(Map<String, String> data) =>
    _eventIdOf(data, nearbyEventType);

/// Plataforma d'aquest dispositiu per al backend, o null si l'app no hi
/// registra notificacions push. El web queda fora de moment: necessitaria la
/// clau VAPID i el service worker `firebase-messaging-sw.js`.
DevicePlatform? currentDevicePlatform() {
  if (kIsWeb) return null;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => DevicePlatform.android,
    TargetPlatform.iOS => DevicePlatform.ios,
    _ => null,
  };
}

/// Notificacions push (H.U #20, tasca #272): amb sessió, demana el permís,
/// obté el token FCM i el registra al backend (`PUT /users/me/devices`), i el
/// torna a enviar quan FCM el renova.
///
/// No falla mai: si Firebase no està configurat, la plataforma no en té o
/// l'usuari no dona permís, l'app funciona igual però sense notificacions.
/// Mai escriu el token FCM ni el de sessió als logs.
///
/// [UserDataSync] el crida en obrir l'app i en entrar ([load]) i en tancar o
/// caducar la sessió ([clear]). La primera entrada amb sessió demana el
/// permís amb [enable]; «Hi aniré» conserva també aquest punt d'entrada.
class PushNotificationService {
  PushNotificationService({
    required this._messaging,
    required this._api,
    required this._session,
    required this._platform,
  });

  /// Instància de l'app.
  static final PushNotificationService shared = PushNotificationService(
    messaging: FirebasePushMessaging(),
    api: HttpDeviceTokensApi(),
    session: AuthSession(),
    platform: currentDevicePlatform(),
  );

  final PushMessaging _messaging;
  final DeviceTokensApi _api;
  final AuthSessionStore _session;
  final DevicePlatform? _platform;

  Future<bool>? _ready;
  Future<bool>? _permissionRequest;

  /// Canvia a cada [load] i [clear]: un registre en curs que ja no és l'últim
  /// (p. ex. s'ha tancat la sessió mentre es demanava el permís) s'atura.
  int _generation = 0;
  StreamSubscription<String>? _refreshSubscription;

  /// S'ha obtingut un token en aquesta execució i encara no s'ha invalidat.
  bool _hasToken = false;
  Future<void>? _deleting;

  PushNotificationHandler? _openedHandler;
  StreamSubscription<Map<String, String>>? _openedSubscription;

  /// Registra aquest dispositiu per a la sessió desada, si n'hi ha i si
  /// l'usuari ja havia donat permís: aquí no es mostra mai el diàleg. Les
  /// crides repetides (arrencada, login, registre) són segures: el `PUT` és
  /// idempotent i l'última crida guanya.
  Future<void> load() => _register(askPermission: false);

  /// Com [load], però demana el permís si encara no se n'ha donat. Es crida
  /// en la primera entrada amb sessió i quan l'usuari marca «Hi aniré»
  /// (vegeu `GoingController.onMarkedGoing`).
  Future<void> enable() => _register(askPermission: true);

  Future<void> _register({required bool askPermission}) async {
    final generation = ++_generation;
    try {
      if (!await _isReady() || _isStale(generation)) return;
      final authToken = await _session.readToken();
      if (authToken == null || authToken.isEmpty || _isStale(generation)) {
        return;
      }
      final allowed = askPermission
          ? await _requestPermission()
          // Una càrrega silenciosa durant el diàleg ha d'esperar la resposta:
          // és l'última generació i serà qui registri el token.
          : await (_permissionRequest ?? _messaging.hasPermission());
      if (!allowed || _isStale(generation)) return;
      // Abans del token: si encara no n'hi ha (p. ex. a iOS fins que arriba
      // el d'APNs), el registrarà quan FCM l'emeti.
      _refreshSubscription ??= _messaging.onTokenRefresh.listen(
        _onTokenRefresh,
      );
      // El token d'una sessió anterior s'ha d'acabar d'invalidar abans de
      // demanar-ne un de nou.
      await _deleting;
      if (_isStale(generation)) return;
      final token = await _messaging.getToken();
      if (token == null || token.isEmpty || _isStale(generation)) return;
      _hasToken = true;
      await _send(authToken, token);
    } catch (error) {
      _logFailure('registrar el dispositiu', error);
    }
  }

  /// Deixa de rebre notificacions en aquest dispositiu (en tancar o caducar
  /// la sessió). El backend ja esborra els tokens de la sessió en el logout;
  /// a més, s'invalida el token FCM perquè, encara que el servidor no hagi
  /// confirmat el logout, no hi arribin recordatoris del compte anterior.
  void clear() {
    _generation++;
    _refreshSubscription?.cancel();
    _refreshSubscription = null;
    if (_hasToken) {
      _hasToken = false;
      _deleting = _deleteToken();
    }
  }

  /// Punt d'entrada de la tasca #273: [handler] rep les dades de cada
  /// notificació que l'usuari toca, inclosa la que ha obert l'app des de
  /// tancada. Vegeu [eventReminderId].
  void setOpenedHandler(PushNotificationHandler handler) {
    _openedHandler = handler;
    _listenOpened();
  }

  Future<void> _listenOpened() async {
    try {
      if (!await _isReady() || _openedSubscription != null) return;
      _openedSubscription = _messaging.onNotificationOpened.listen(
        (data) => _openedHandler?.call(data),
      );
      final initial = await _messaging.initialNotification();
      if (initial != null) _openedHandler?.call(initial);
    } catch (error) {
      _logFailure('escoltar les notificacions obertes', error);
    }
  }

  Future<bool> _isReady() => _ready ??= _initialize();

  Future<bool> _initialize() async {
    if (_platform == null) return false;
    try {
      await _messaging.initialize();
      return true;
    } catch (error) {
      _logFailure('inicialitzar Firebase', error);
      return false;
    }
  }

  bool _isStale(int generation) => generation != _generation;

  /// Una sola petició alhora: si es torna a carregar mentre el diàleg és
  /// obert, la nova crida espera la mateixa resposta.
  Future<bool> _requestPermission() => _permissionRequest ??= _messaging
      .requestPermission()
      .whenComplete(() => _permissionRequest = null);

  Future<void> _onTokenRefresh(String token) async {
    final generation = _generation;
    try {
      final authToken = await _session.readToken();
      if (authToken == null || authToken.isEmpty || _isStale(generation)) {
        return;
      }
      _hasToken = true;
      await _send(authToken, token);
    } catch (error) {
      _logFailure('enviar el token renovat', error);
    }
  }

  Future<void> _send(String authToken, String token) => _api.register(
    authToken: authToken,
    deviceToken: token,
    platform: _platform!,
  );

  Future<void> _deleteToken() async {
    try {
      await _messaging.deleteToken();
    } catch (error) {
      _logFailure('invalidar el token', error);
    }
  }

  // Només el tipus d'error: el missatge podria incloure dades del dispositiu.
  void _logFailure(String action, Object error) {
    debugPrint(
      'Notificacions push: no s’ha pogut $action (${error.runtimeType}).',
    );
  }
}

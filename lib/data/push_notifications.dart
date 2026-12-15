import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_session.dart';
import 'device_tokens_api.dart';
import 'firebase_push_messaging.dart';

/// What the app needs from Firebase Cloud Messaging. Tests use
/// a fake implementation: no real Firebase is needed.
abstract interface class PushMessaging {
  /// Initializes Firebase. Throws if the app does not have the Firebase
  /// configuration.
  Future<void> initialize();

  /// Requests the notification permission (iOS and Android 13+). `true` if
  /// notifications are allowed.
  Future<bool> requestPermission();

  /// `true` if notifications are already allowed, without showing any dialog.
  Future<bool> hasPermission();

  Future<String?> getToken();

  Stream<String> get onTokenRefresh;

  /// Invalidates this device's token: FCM stops delivering messages to it.
  Future<void> deleteToken();

  /// Data (`data`) of the notification that opened the app from terminated.
  Future<Map<String, String>?> initialNotification();

  /// Data of the notifications that open the app from the background.
  Stream<Map<String, String>> get onNotificationOpened;
}

/// Receives the data (`data`) of a notification the user has tapped.
typedef PushNotificationHandler = void Function(Map<String, String> data);

/// Type of the «Hi aniré» reminder notifications (backend #271).
const eventReminderType = 'event_reminder';

/// Type of the day-before «Hi aniré» reminder, at 18:00 (backend #404).
const eventReminderDayBeforeType = 'event_reminder_day_before';

/// Type of the notifications of a new message in an event chat
/// (backend #401).
const eventChatType = 'event_chat';

/// Type of the new nearby events notifications (backend #401).
const nearbyEventType = 'nearby_event';

/// Event id if [data] is a notification of type [type]
/// (`{ type, eventId }`); otherwise, null.
String? _eventIdOf(Map<String, String> data, String type) {
  if (data['type'] != type) return null;
  final id = data['eventId'];
  return id == null || id.isEmpty ? null : id;
}

/// Event id if [data] is from a «Hi aniré» reminder, the
/// same-day one (`event_reminder`) or the day-before one
/// (`event_reminder_day_before`, #404); otherwise, null.
String? eventReminderId(Map<String, String> data) =>
    _eventIdOf(data, eventReminderType) ??
    _eventIdOf(data, eventReminderDayBeforeType);

/// Event id if [data] is from a new chat message
/// (`{ type: 'event_chat', eventId }`); otherwise, null.
String? eventChatId(Map<String, String> data) =>
    _eventIdOf(data, eventChatType);

/// Event id (the first in the notification) if [data] is about new nearby
/// events (`{ type: 'nearby_event', eventId }`); otherwise, null.
String? nearbyEventId(Map<String, String> data) =>
    _eventIdOf(data, nearbyEventType);

/// This device's platform for the backend, or null if the app does not
/// register push notifications on it. The web is left out for now: it would
/// need the VAPID key and the `firebase-messaging-sw.js` service worker.
DevicePlatform? currentDevicePlatform() {
  if (kIsWeb) return null;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => DevicePlatform.android,
    TargetPlatform.iOS => DevicePlatform.ios,
    _ => null,
  };
}

/// Push notifications (H.U #20, task #272): with a session, it requests the
/// permission, gets the FCM token and registers it in the backend (`PUT
/// /users/me/devices`), and sends it again when FCM renews it.
///
/// It never fails: if Firebase is not configured, the platform does not have it
/// or the user does not grant permission, the app works the same but without
/// notifications. It never writes the FCM token or the session token to the
/// logs.
///
/// [UserDataSync] calls it when opening the app and signing in ([load]) and on
/// sign-out or session expiry ([clear]). The first signed-in entry asks for the
/// permission with [enable]; «Hi aniré» also keeps this entry point.
class PushNotificationService {
  PushNotificationService({
    required this._messaging,
    required this._api,
    required this._session,
    required this._platform,
  });

  /// App instance.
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

  /// Changes on every [load] and [clear]: an ongoing registration that is no
  /// longer the last one (e.g. the session was closed while asking for the
  /// permission) stops.
  int _generation = 0;
  StreamSubscription<String>? _refreshSubscription;

  /// A token has been obtained in this run and has not been invalidated yet.
  bool _hasToken = false;
  Future<void>? _deleting;

  PushNotificationHandler? _openedHandler;
  StreamSubscription<Map<String, String>>? _openedSubscription;

  /// Registers this device for the saved session, if there is one and if
  /// the user had already granted permission: the dialog is never shown here.
  /// Repeated calls (startup, login, sign-up) are safe: the `PUT` is
  /// idempotent and the last call wins.
  Future<void> load() => _register(askPermission: false);

  /// Like [load], but asks for the permission if it has not been granted yet.
  /// Called on the first signed-in entry and when the user marks «Hi aniré»
  /// (see `GoingController.onMarkedGoing`).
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
          // A silent load during the dialog must wait for the answer:
          // it is the last generation and will be the one registering the
          // token.
          : await (_permissionRequest ?? _messaging.hasPermission());
      if (!allowed || _isStale(generation)) return;
      // Before the token: if there is none yet (e.g. on iOS until the
      // APNs one arrives), it will register it when FCM emits it.
      _refreshSubscription ??= _messaging.onTokenRefresh.listen(
        _onTokenRefresh,
      );
      // The token of a previous session must finish being invalidated before
      // requesting a new one.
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

  /// Stops receiving notifications on this device (on sign-out or session
  /// expiry). The backend already deletes the session's tokens on logout;
  /// also, the FCM token is invalidated so that, even if the server has not
  /// confirmed the logout, no reminders of the previous account arrive.
  void clear() {
    _generation++;
    _refreshSubscription?.cancel();
    _refreshSubscription = null;
    if (_hasToken) {
      _hasToken = false;
      _deleting = _deleteToken();
    }
  }

  /// Entry point of task #273: [handler] receives the data of each
  /// notification the user taps, including the one that opened the app from
  /// terminated. See [eventReminderId].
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

  /// A single request at a time: if it is loaded again while the dialog is
  /// open, the new call waits for the same answer.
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

  // Only the error type: the message could include device data.
  void _logFailure(String action, Object error) {
    debugPrint(
      'Notificacions push: no s’ha pogut $action (${error.runtimeType}).',
    );
  }
}

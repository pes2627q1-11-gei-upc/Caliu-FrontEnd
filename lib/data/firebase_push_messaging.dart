import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'push_notifications.dart';

/// [PushMessaging] amb Firebase Cloud Messaging (#272).
///
/// Firebase s'inicialitza amb la configuració nativa del projecte
/// (`android/app/google-services.json` i `ios/Runner/GoogleService-Info.plist`).
/// Si no hi és, [initialize] llança i [PushNotificationService] desactiva les
/// notificacions sense afectar la resta de l'app.
///
/// Fa servir el token de registre FCM clàssic (`getToken`, `onTokenRefresh`,
/// `deleteToken`), obsolet a firebase_messaging 17: l'API nova (`register`,
/// `onRegistered`) dona un Firebase Installation ID per a l'enviament directe,
/// i el backend (#270, #271) envia amb `sendEachForMulticast`, que espera
/// tokens de registre. Canviar-ho demanaria canviar també el backend.
class FirebasePushMessaging implements PushMessaging {
  // Només després d'[initialize]: sense una app de Firebase, llança.
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  Future<void> initialize() async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // A iOS, sense això les notificacions no es mostren amb l'app oberta.
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  @override
  Future<bool> requestPermission() async =>
      _canNotify(await _messaging.requestPermission());

  @override
  Future<bool> hasPermission() async =>
      _canNotify(await _messaging.getNotificationSettings());

  static bool _canNotify(NotificationSettings settings) =>
      settings.authorizationStatus == AuthorizationStatus.authorized ||
      settings.authorizationStatus == AuthorizationStatus.provisional;

  @override
  // ignore: deprecated_member_use
  Future<String?> getToken() => _messaging.getToken();

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  // ignore: deprecated_member_use
  Future<void> deleteToken() => _messaging.deleteToken();

  @override
  Future<Map<String, String>?> initialNotification() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _dataOf(message);
  }

  @override
  Stream<Map<String, String>> get onNotificationOpened =>
      FirebaseMessaging.onMessageOpenedApp.map(_dataOf);

  static Map<String, String> _dataOf(RemoteMessage message) => {
    for (final entry in message.data.entries) entry.key: '${entry.value}',
  };
}

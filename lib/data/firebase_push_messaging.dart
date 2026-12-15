import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'push_notifications.dart';

/// [PushMessaging] with Firebase Cloud Messaging (#272).
///
/// Firebase is initialized with the project's native configuration
/// (`android/app/google-services.json` and
/// `ios/Runner/GoogleService-Info.plist`). If it is missing, [initialize] throws
/// and [PushNotificationService] disables notifications without affecting the
/// rest of the app.
///
/// It uses the classic FCM registration token (`getToken`, `onTokenRefresh`,
/// `deleteToken`), deprecated in firebase_messaging 17: the new API (`register`,
/// `onRegistered`) gives a Firebase Installation ID for direct sending,
/// and the backend (#270, #271) sends with `sendEachForMulticast`, which expects
/// registration tokens. Changing it would also require changing the backend.
class FirebasePushMessaging implements PushMessaging {
  // Only after [initialize]: without a Firebase app, it throws.
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  Future<void> initialize() async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // On iOS, without this notifications are not shown with the app open.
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

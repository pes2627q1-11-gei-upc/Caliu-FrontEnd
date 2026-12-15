import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

/// Platforms the backend accepts for FCM tokens (#270).
enum DevicePlatform { android, ios, web }

class DeviceTokensException implements Exception {
  const DeviceTokensException({this.statusCode});

  final int? statusCode;
  bool get isUnauthorized => statusCode == 401;

  // Without the token: it must never end up in the logs.
  @override
  String toString() => 'DeviceTokensException(statusCode: $statusCode)';
}

/// Device registration to receive push notifications (H.U #20, #272).
abstract interface class DeviceTokensApi {
  /// Associates [deviceToken] (FCM) with the session of [authToken]. It is
  /// idempotent: it can be called again on every startup or when FCM renews the
  /// token.
  Future<void> register({
    required String authToken,
    required String deviceToken,
    required DevicePlatform platform,
  });
}

/// `PUT /users/me/devices` with `{ token, platform }` → 204 (backend #270).
///
/// `DELETE /users/me/devices` is not called when signing out: the backend
/// already deletes the session's tokens in `POST /auth/logout`, and the app
/// invalidates the FCM token locally (see `PushNotificationService.clear`).
class HttpDeviceTokensApi implements DeviceTokensApi {
  HttpDeviceTokensApi({this._client, String? baseUrl})
    : _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client? _client;
  final String _baseUrl;

  @override
  Future<void> register({
    required String authToken,
    required String deviceToken,
    required DevicePlatform platform,
  }) async {
    if (authToken.isEmpty) {
      throw const DeviceTokensException(statusCode: 401);
    }
    final client = _client ?? http.Client();
    try {
      final response = await client
          .put(
            Uri.parse('$_baseUrl/users/me/devices'),
            headers: {
              'authorization': 'Bearer $authToken',
              'content-type': 'application/json',
            },
            body: jsonEncode({'token': deviceToken, 'platform': platform.name}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw DeviceTokensException(statusCode: response.statusCode);
      }
    } on DeviceTokensException {
      rethrow;
    } on Exception {
      throw const DeviceTokensException();
    } finally {
      if (_client == null) client.close();
    }
  }
}

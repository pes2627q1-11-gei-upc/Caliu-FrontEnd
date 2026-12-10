import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

/// Plataformes que accepta el backend per als tokens FCM (#270).
enum DevicePlatform { android, ios, web }

class DeviceTokensException implements Exception {
  const DeviceTokensException({this.statusCode});

  final int? statusCode;
  bool get isUnauthorized => statusCode == 401;

  // Sense el token: no ha d'acabar mai als logs.
  @override
  String toString() => 'DeviceTokensException(statusCode: $statusCode)';
}

/// Registre del dispositiu per rebre notificacions push (H.U #20, #272).
abstract interface class DeviceTokensApi {
  /// Associa [deviceToken] (FCM) a la sessió de [authToken]. És idempotent:
  /// es pot tornar a cridar a cada arrencada o quan FCM renova el token.
  Future<void> register({
    required String authToken,
    required String deviceToken,
    required DevicePlatform platform,
  });
}

/// `PUT /users/me/devices` amb `{ token, platform }` → 204 (backend #270).
///
/// No es crida `DELETE /users/me/devices` en tancar la sessió: el backend ja
/// esborra els tokens de la sessió a `POST /auth/logout`, i l'app invalida el
/// token FCM localment (vegeu `PushNotificationService.clear`).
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

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

/// Error de `/users/me/location`. Mai porta la ubicació: no ha d'acabar als
/// logs.
class ApproxLocationException implements Exception {
  const ApproxLocationException({this.statusCode});

  final int? statusCode;

  @override
  String toString() => 'ApproxLocationException(statusCode: $statusCode)';
}

/// Ubicació aproximada per als avisos d'esdeveniments propers (H.U #20, #401).
abstract interface class ApproxLocationApi {
  /// `PUT /users/me/location`: desa la ubicació (el backend l'arrodoneix).
  Future<void> save({
    required String authToken,
    required double lat,
    required double lng,
  });

  /// `DELETE /users/me/location`: l'esborra. Idempotent.
  Future<void> remove({required String authToken});
}

class HttpApproxLocationApi implements ApproxLocationApi {
  HttpApproxLocationApi({this._client, String? baseUrl})
    : _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client? _client;
  final String _baseUrl;

  @override
  Future<void> save({
    required String authToken,
    required double lat,
    required double lng,
  }) => _request('PUT', authToken, {'lat': lat, 'lng': lng});

  @override
  Future<void> remove({required String authToken}) =>
      _request('DELETE', authToken, null);

  Future<void> _request(
    String method,
    String authToken,
    Map<String, double>? body,
  ) async {
    final request = http.Request(
      method,
      Uri.parse('$_baseUrl/users/me/location'),
    )..headers['authorization'] = 'Bearer $authToken';
    if (body != null) {
      request
        ..headers['content-type'] = 'application/json'
        ..body = jsonEncode(body);
    }
    final client = _client ?? http.Client();
    final int status;
    try {
      status = (await client.send(request).timeout(const Duration(seconds: 15)))
          .statusCode;
    } on Exception {
      throw const ApproxLocationException();
    } finally {
      if (_client == null) client.close();
    }
    if (status < 200 || status >= 300) {
      throw ApproxLocationException(statusCode: status);
    }
  }
}

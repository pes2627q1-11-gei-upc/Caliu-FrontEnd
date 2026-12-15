import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_session.dart';
import 'event.dart';
import 'going_api.dart';

/// «Hi aniré» against the backend (H.U #17, task #241).
///
/// Endpoints (backend OpenAPI):
/// - `GET /users/me/going` → `{ "items": [Event] }`, from the most recent mark
///   to the oldest, without archived events.
/// - `PUT /events/{id}/going` → 204 (idempotent). 409 if the event has already
///   ended
///   or is archived.
/// - `DELETE /events/{id}/going` → 204 (idempotent).
///
/// All respond 401 without a session and 404 if the event does not exist.
class HttpGoingApi implements GoingApi {
  HttpGoingApi({
    http.Client? client,
    String? baseUrl,
    AuthSessionStore? session,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? apiBaseUrl,
       _session = session ?? AuthSession();

  final http.Client _client;
  final String _baseUrl;
  final AuthSessionStore _session;

  static const _timeout = Duration(seconds: 15);

  static const _unauthorized = GoingApiException(
    'i18n.goingSessionRequired',
    statusCode: 401,
  );

  @override
  Future<List<Event>> fetchGoing() async {
    final response = await _send('GET', '/users/me/going');
    _requireStatus(response, 200, 'i18n.goingLoadError');
    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const GoingApiException('i18n.goingLoadError');
    }
    final items = decoded is Map<String, dynamic> ? decoded['items'] : null;
    if (items is! List) throw const GoingApiException('i18n.goingLoadError');
    return [
      for (final item in items.whereType<Map<String, dynamic>>())
        Event.fromJson(item),
    ];
  }

  @override
  Future<void> setGoing(Event event, {required bool going}) async {
    if (event.id.isEmpty) {
      throw const GoingApiException('i18n.goingEventMissing', statusCode: 400);
    }
    final path = '/events/${Uri.encodeComponent(event.id)}/going';
    final response = await _send(going ? 'PUT' : 'DELETE', path);
    _requireStatus(response, 204, 'i18n.goingUpdateError');
  }

  Future<http.Response> _send(String method, String path) async {
    final String? token;
    try {
      token = await _session.readToken();
    } on Exception {
      throw _unauthorized;
    }
    // Without a session there is no need to make the request: the UI will ask
    // for login.
    if (token == null || token.isEmpty) throw _unauthorized;

    final headers = {'authorization': 'Bearer $token'};
    final uri = Uri.parse('$_baseUrl$path');
    try {
      final request = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'PUT' => _client.put(uri, headers: headers),
        'DELETE' => _client.delete(uri, headers: headers),
        _ => throw StateError('Mètode HTTP no admès: $method'),
      };
      return await request.timeout(_timeout);
    } on Exception {
      throw const GoingApiException('i18n.goingNetworkError');
    }
  }

  void _requireStatus(http.Response response, int expected, String fallback) {
    final status = response.statusCode;
    if (status == expected) return;
    final message = switch (status) {
      401 => _unauthorized.message,
      404 => 'i18n.goingEventNotFound',
      409 => 'i18n.goingEventEnded',
      _ => fallback,
    };
    throw GoingApiException(message, statusCode: status);
  }
}

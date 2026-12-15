import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_session.dart';
import 'event.dart';
import 'events_api.dart';
import 'favorite_alerts_api.dart';
import 'favorites_api.dart';

/// Common HTTP client of the favorites and their alerts (task #207).
///
/// Endpoints (backend OpenAPI):
/// - `GET /users/me/favorites` → `{ "items": [Event + notificacionsActives] }`
/// - `POST /users/me/favorites` → `{ "eventId" }`, 204 (idempotent)
/// - `DELETE /users/me/favorites/{eventId}` → 204 (idempotent)
/// - `PATCH /users/me/favorites/{eventId}` → `{ "notificacionsActives" }`, 204
class FavoritesHttpClient {
  FavoritesHttpClient({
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

  /// The account's favorites, with the alert state of each one.
  Future<List<(Event, bool)>> fetchFavorites() async {
    final response = await _send(
      'GET',
      '/users/me/favorites',
      queryParameters: {'lang': defaultEventsLanguageCode()},
    );
    _requireStatus(response, 200, 'i18n.favoritesLoadError');
    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const FavoritesApiException('i18n.favoritesResponseError');
    }
    final items = decoded is Map<String, dynamic> ? decoded['items'] : null;
    if (items is! List) {
      throw const FavoritesApiException('i18n.favoritesFormatError');
    }
    return [
      for (final item in items.whereType<Map<String, dynamic>>())
        (Event.fromJson(item), item['notificacionsActives'] != false),
    ];
  }

  Future<void> add(String eventId) async {
    final response = await _send(
      'POST',
      '/users/me/favorites',
      body: {'eventId': eventId},
    );
    _requireStatus(
      response,
      204,
      'i18n.favoritesAddError',
      notFoundMessage: 'i18n.favoritesEventMissing',
    );
  }

  Future<void> remove(String eventId) async {
    final response = await _send('DELETE', '/users/me/favorites/$eventId');
    _requireStatus(response, 204, 'i18n.favoritesApiRemoveError');
  }

  Future<void> setAlertsEnabled(String eventId, {required bool enabled}) async {
    final response = await _send(
      'PATCH',
      '/users/me/favorites/$eventId',
      body: {'notificacionsActives': enabled},
    );
    _requireStatus(
      response,
      204,
      'i18n.favoritesApiAlertsError',
      notFoundMessage: 'i18n.favoritesEventNotSaved',
    );
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
  }) async {
    final String? token;
    try {
      token = await _session.readToken();
    } on Exception {
      throw _unauthorized;
    }
    // Without a session there is no need to even make the request: the UI will
    // ask for login (#191).
    if (token == null || token.isEmpty) throw _unauthorized;

    final headers = <String, String>{
      'authorization': 'Bearer $token',
      if (body != null) 'content-type': 'application/json',
    };
    final uri = Uri.parse('$_baseUrl$path')
        .replace(queryParameters: queryParameters);
    final encoded = body == null ? null : jsonEncode(body);
    try {
      final request = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(uri, headers: headers, body: encoded),
        'PATCH' => _client.patch(uri, headers: headers, body: encoded),
        'DELETE' => _client.delete(uri, headers: headers),
        _ => throw StateError('Mètode HTTP no admès: $method'),
      };
      return await request.timeout(_timeout);
    } on Exception {
      throw const FavoritesApiException('i18n.favoritesNetworkError');
    }
  }

  static const _unauthorized = FavoritesApiException(
    'i18n.favoritesSessionRequired',
    statusCode: 401,
  );

  void _requireStatus(
    http.Response response,
    int expected,
    String fallback, {
    String? notFoundMessage,
  }) {
    final status = response.statusCode;
    if (status == expected) return;
    if (status == 401) throw _unauthorized;
    if (status == 404 && notFoundMessage != null) {
      throw FavoritesApiException(notFoundMessage, statusCode: 404);
    }
    throw FavoritesApiException(fallback, statusCode: status);
  }
}

/// Favorites against the backend (task #207). The app does not keep any copy on
/// the device (task #292).
class HttpFavoritesApi implements FavoritesApi {
  HttpFavoritesApi(this._client);

  final FavoritesHttpClient _client;

  @override
  Future<List<Event>> fetchFavorites() async => [
    for (final (event, _) in await _client.fetchFavorites()) event,
  ];

  @override
  Future<void> addFavorite(Event event) => _client.add(event.id);

  @override
  Future<void> removeFavorite(String eventId) => _client.remove(eventId);

  /// There is no dedicated endpoint: the list is queried.
  @override
  Future<bool> isFavorite(String eventId) async =>
      (await _client.fetchFavorites()).any((f) => f.$1.id == eventId);
}

/// Favorites' alerts against the backend (task #207). The state comes from the
/// same favorites `GET`.
class HttpFavoriteAlertsApi implements FavoriteAlertsApi {
  HttpFavoriteAlertsApi(this._client);

  final FavoritesHttpClient _client;

  @override
  Future<Set<String>> fetchMuted() async => {
    for (final (event, alertsEnabled) in await _client.fetchFavorites())
      if (!alertsEnabled) event.id,
  };

  @override
  Future<void> setAlertsEnabled(String eventId, {required bool enabled}) =>
      _client.setAlertsEnabled(eventId, enabled: enabled);
}

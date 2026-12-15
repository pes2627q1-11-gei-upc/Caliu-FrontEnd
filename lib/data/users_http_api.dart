import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_session.dart';
import 'event.dart';
import 'users_api.dart';
import 'warnings_api.dart';

/// Public profile, follow and follower lists against the real backend
/// (replaces [MockUsersApi]).
///
/// Endpoints (backend OpenAPI):
/// - `GET /users/{username}` → `{ id, username, avatarUrl, sharedEventsCount,
///   isFollowing }`
/// - `POST` and `DELETE /users/{id}/follow` → 204 (idempotent)
/// - `GET /users/{id}/followers` and `GET /users/{id}/following` →
///   `{ items: [{ id, username }], total }`
/// - `GET /users/{id}/favorites` → `{ items: [Event] }` (pending in the
///   backend)
/// - `GET /users/search?q=&page=&limit=` → `{ items: [{ id, username,
///   avatarUrl }], page, limit, total }`
/// - `GET /users/me/warnings` and `PUT /users/me/warnings/{id}/read`: pending
///   moderation warnings ([WarningsApi], task #326)
///
/// The backend has no `/users/me/followers`: for the own account
/// ([ownProfileId]) the real id is fetched first with `GET /users/me`.
class HttpUsersApi implements UsersApi, WarningsApi {
  HttpUsersApi({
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

  /// Real id of the own account, saved for the token it was read with.
  (String token, String id)? _ownId;

  @override
  Future<PublicUser> fetchPublicProfile(String username) async {
    final response = await _send(
      'GET',
      '/users/${Uri.encodeComponent(username)}',
      unauthorizedMessage: 'i18n.publicSessionRequired',
    );
    // An invalid name (400) cannot correspond to any user either.
    if (response.statusCode == 400 || response.statusCode == 404) {
      throw _notFound;
    }
    _requireStatus(response, 200, 'i18n.publicApiLoadError');
    final json = _decodeMap(response, 'i18n.publicProfileFormatError');
    final user = PublicUser.fromJson(json);
    return PublicUser(
      id: user.id,
      username: user.username,
      avatarUrl: _absoluteUrl(user.avatarUrl),
      sharedEventsCount: user.sharedEventsCount,
      isFollowing: user.isFollowing,
    );
  }

  @override
  Future<UserSearchPage> searchUsers(
    String query, {
    int page = 1,
    int limit = userSearchPageSize,
  }) async {
    final q = query.trim();
    final params = Uri(
      queryParameters: {'q': q, 'page': '$page', 'limit': '$limit'},
    ).query;
    final response = await _send(
      'GET',
      '/users/search?$params',
      unauthorizedMessage: 'i18n.socialSearchSessionRequired',
    );
    // An invalid text (400) cannot match any username.
    if (response.statusCode == 400) {
      return UserSearchPage.empty(page: page, limit: limit);
    }
    _requireStatus(response, 200, 'i18n.socialSearchApiError');
    final json = _decodeMap(response, 'i18n.socialSearchFormatError');
    final items = json['items'];
    final total = json['total'];
    if (items is! List || total is! num) {
      throw const UsersApiException('i18n.socialSearchFormatError');
    }
    final pageValue = json['page'];
    final limitValue = json['limit'];
    return UserSearchPage(
      items: List.unmodifiable([
        for (final item in items.whereType<Map<String, dynamic>>())
          if (item['id'] is String && item['username'] is String)
            PublicUser(
              id: item['id'] as String,
              username: item['username'] as String,
              avatarUrl: _absoluteUrl(_nonEmpty(item['avatarUrl'])),
            ),
      ]),
      page: pageValue is num ? pageValue.toInt() : page,
      limit: limitValue is num ? limitValue.toInt() : limit,
      total: total.toInt(),
    );
  }

  @override
  Future<void> follow(String userId) => _followRequest('POST', userId);

  @override
  Future<void> unfollow(String userId) => _followRequest('DELETE', userId);

  @override
  Future<List<PublicUser>> fetchFollowers(String userId) =>
      _fetchList(userId, 'followers');

  @override
  Future<List<PublicUser>> fetchFollowing(String userId) =>
      _fetchList(userId, 'following');

  Future<void> _followRequest(String method, String userId) async {
    final response = await _send(
      method,
      '/users/${Uri.encodeComponent(userId)}/follow',
      unauthorizedMessage: 'i18n.publicFollowSessionRequired',
    );
    switch (response.statusCode) {
      case 204:
        return;
      case 400:
        throw const UsersApiException(
          'i18n.publicCannotFollowSelf',
          statusCode: 400,
        );
      case 404:
        throw _notFound;
    }
    _requireStatus(response, 204, 'i18n.publicApiFollowError');
  }

  Future<List<PublicUser>> _fetchList(String userId, String list) async {
    final id = userId == ownProfileId ? await _resolveOwnId() : userId;
    final response = await _send(
      'GET',
      '/users/${Uri.encodeComponent(id)}/$list',
      unauthorizedMessage: 'i18n.followListSessionRequired',
    );
    if (response.statusCode == 400 || response.statusCode == 404) {
      throw _notFound;
    }
    _requireStatus(response, 200, 'i18n.followListApiLoadError');
    final json = _decodeMap(response, 'i18n.followListFormatError');
    final items = json['items'];
    if (items is! List) {
      throw const UsersApiException('i18n.followListFormatError');
    }
    return List.unmodifiable([
      for (final item in items.whereType<Map<String, dynamic>>())
        if (item['id'] is String && item['username'] is String)
          PublicUser(
            id: item['id'] as String,
            username: item['username'] as String,
            avatarUrl: _absoluteUrl(_nonEmpty(item['avatarUrl'])),
          ),
    ]);
  }

  @override
  Future<String> fetchOwnUserId() => _resolveOwnId();

  @override
  Future<List<Event>> fetchUserFavorites(String userId) async {
    final id = userId == ownProfileId ? await _resolveOwnId() : userId;
    final response = await _send(
      'GET',
      '/users/${Uri.encodeComponent(id)}/favorites',
      unauthorizedMessage: 'i18n.publicSessionRequired',
    );
    if (response.statusCode == 400 || response.statusCode == 404) {
      throw _notFound;
    }
    _requireStatus(response, 200, 'i18n.publicFavoritesApiLoadError');
    final items = _decodeMap(
      response,
      'i18n.publicFavoritesFormatError',
    )['items'];
    if (items is! List) {
      throw const UsersApiException('i18n.publicFavoritesFormatError');
    }
    try {
      return List.unmodifiable([
        for (final item in items.whereType<Map<String, dynamic>>())
          Event.fromJson(item),
      ]);
    } on Object {
      throw const UsersApiException('i18n.publicFavoritesFormatError');
    }
  }

  @override
  Future<List<UserWarning>> fetchPendingWarnings() async {
    final response = await _send(
      'GET',
      '/users/me/warnings',
      unauthorizedMessage: 'i18n.publicSessionRequired',
    );
    _requireStatus(response, 200, 'i18n.publicApiLoadError');
    final items = _decodeMap(
      response,
      'i18n.publicProfileFormatError',
    )['items'];
    if (items is! List) {
      throw const UsersApiException('i18n.publicProfileFormatError');
    }
    // The server sends them from most recent to oldest; they are shown in
    // the order they arrived.
    return List.unmodifiable([
      for (final item in items.reversed.whereType<Map<String, dynamic>>())
        ?UserWarning.fromJson(item),
    ]);
  }

  @override
  Future<void> markWarningRead(String warningId) async {
    final response = await _send(
      'PUT',
      '/users/me/warnings/${Uri.encodeComponent(warningId)}/read',
      unauthorizedMessage: 'i18n.publicSessionRequired',
    );
    // 404: it no longer exists or does not belong to this account; no need to
    // show it again.
    if (response.statusCode == 404) return;
    _requireStatus(response, 204, 'i18n.publicApiLoadError');
  }

  /// Real id of the authenticated account (`GET /users/me`), saved for the
  /// token.
  Future<String> _resolveOwnId() async {
    final token = await _readToken();
    final cached = _ownId;
    if (cached != null && cached.$1 == token) return cached.$2;
    final response = await _send(
      'GET',
      '/users/me',
      unauthorizedMessage: 'i18n.followListSessionRequired',
    );
    _requireStatus(response, 200, 'i18n.publicOwnProfileLoadError');
    final id = _decodeMap(response, 'i18n.publicProfileFormatError')['id'];
    if (id is! String) {
      throw const UsersApiException('i18n.publicProfileFormatError');
    }
    _ownId = (token, id);
    return id;
  }

  static const _notFound = UsersApiException(
    'i18n.publicApiUserMissing',
    statusCode: 404,
  );

  Future<String> _readToken({String? unauthorizedMessage}) async {
    final String? token;
    try {
      token = await _session.readToken();
    } on Exception {
      throw UsersApiException(
        unauthorizedMessage ?? 'i18n.publicSignInRequired',
        statusCode: 401,
      );
    }
    if (token == null || token.isEmpty) {
      throw UsersApiException(
        unauthorizedMessage ?? 'i18n.publicSignInRequired',
        statusCode: 401,
      );
    }
    return token;
  }

  Future<http.Response> _send(
    String method,
    String path, {
    required String unauthorizedMessage,
  }) async {
    // Without a session there is no need to even make the request.
    final token = await _readToken(unauthorizedMessage: unauthorizedMessage);
    final headers = {'authorization': 'Bearer $token'};
    final uri = Uri.parse('$_baseUrl$path');
    final http.Response response;
    try {
      response = await switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(uri, headers: headers),
        'PUT' => _client.put(uri, headers: headers),
        'DELETE' => _client.delete(uri, headers: headers),
        _ => throw StateError('Mètode HTTP no admès: $method'),
      }.timeout(_timeout);
    } on Exception {
      throw const UsersApiException('i18n.publicNetworkError');
    }
    if (response.statusCode == 401) {
      throw UsersApiException(unauthorizedMessage, statusCode: 401);
    }
    return response;
  }

  void _requireStatus(http.Response response, int expected, String fallback) {
    if (response.statusCode == expected) return;
    throw UsersApiException(fallback, statusCode: response.statusCode);
  }

  Map<String, dynamic> _decodeMap(http.Response response, String message) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      // Falls through to the error below.
    }
    throw UsersApiException(message);
  }

  static String? _nonEmpty(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  /// Photos may arrive with a path relative to the server.
  String? _absoluteUrl(String? url) {
    if (url == null || url.startsWith('http')) return url;
    return '$_baseUrl${url.startsWith('/') ? '' : '/'}$url';
  }
}

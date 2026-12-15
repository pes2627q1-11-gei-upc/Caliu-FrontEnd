import 'auth_session.dart';
import 'event.dart';
import 'users_http_api.dart';

class UsersApiException implements Exception {
  const UsersApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

/// Public profile of another user (H.U #60). It only contains public data:
/// never the email or any other private field.
class PublicUser {
  const PublicUser({
    required this.id,
    required this.username,
    this.avatarUrl,
    this.sharedEventsCount = 0,
    this.isFollowing = false,
  });

  final String id;
  final String username;
  final String? avatarUrl;

  /// Events you have both attended.
  final int sharedEventsCount;

  /// The authenticated user already follows them (H.U #61).
  final bool isFollowing;

  PublicUser copyWith({bool? isFollowing}) => PublicUser(
    id: id,
    username: username,
    avatarUrl: avatarUrl,
    sharedEventsCount: sharedEventsCount,
    isFollowing: isFollowing ?? this.isFollowing,
  );

  /// Reads the public DTO. Ignores any other field that might arrive.
  factory PublicUser.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final username = json['username'];
    if (id is! String || username is! String) {
      throw const UsersApiException('i18n.publicModelFormatError');
    }
    final avatar = json['avatarUrl'];
    final shared = json['sharedEventsCount'];
    return PublicUser(
      id: id,
      username: username,
      avatarUrl: avatar is String && avatar.isNotEmpty ? avatar : null,
      sharedEventsCount: shared is num ? shared.toInt() : 0,
      isFollowing: json['isFollowing'] == true,
    );
  }
}

/// Minimum length of the user search text (H.U #353).
const userSearchMinLength = 2;

/// Maximum length: that of a username.
const userSearchMaxLength = 30;

/// Results per page requested by the app (the backend limits it to 50).
const userSearchPageSize = 20;

/// Same characters a username allows in the backend: letters, numbers,
/// dots, hyphens and underscores.
final _userSearchShape = RegExp(
  '^[\\p{L}\\p{N}_.-]{$userSearchMinLength,$userSearchMaxLength}\$',
  unicode: true,
);

/// Whether [query] (already trimmed) can match some username.
/// The backend rejects a search with other characters (400) and it cannot find
/// anyone, so the app does not even make it.
bool isSearchableUserQuery(String query) => _userSearchShape.hasMatch(query);

/// Results page of `GET /users/search` (task #358).
class UserSearchPage {
  const UserSearchPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  const UserSearchPage.empty({this.page = 1, this.limit = userSearchPageSize})
    : items = const [],
      total = 0;

  /// Public profiles found: only id, username and avatar (RNF-12).
  final List<PublicUser> items;
  final int page;
  final int limit;

  /// Total users matching the search (across all pages).
  final int total;

  /// There are results left to load in the next pages.
  bool get hasMore => items.isNotEmpty && page * limit < total;
}

/// Public profiles of community users.
///
/// Backend endpoints (OpenAPI); see [HttpUsersApi]:
/// - `GET /users/{username}` →
///   `{ "id", "username", "avatarUrl", "sharedEventsCount", "isFollowing" }`
///   (without email)
/// - `POST /users/{id}/follow` and `DELETE /users/{id}/follow` (H.U #61,
///   task #181): following is idempotent and one cannot follow oneself
/// - `GET /users/{id}/followers` and `GET /users/{id}/following` (H.U #62,
///   task #183) → `{ "items": [{ id, username, avatarUrl? }], total }`
///   (`avatarUrl` pending in the backend; until it is there, the initial is
///   shown)
/// - `GET /users/{id}/favorites` → `{ "items": [Event] }` (pending in the
///   backend): another user's favorites, without the alert state
/// - `GET /users/search?q=&page=&limit=` (H.U #353, task #355) →
///   `{ "items": [{ id, username, avatarUrl }], page, limit, total }`
/// - 404 if the user does not exist; 401 without a valid JWT
abstract interface class UsersApi {
  Future<PublicUser> fetchPublicProfile(String username);

  /// Searches users by username (partial match, case-insensitive).
  /// The authenticated user never appears in the results.
  Future<UserSearchPage> searchUsers(
    String query, {
    int page = 1,
    int limit = userSearchPageSize,
  });

  /// Starts following user [userId]. If already following, does nothing.
  Future<void> follow(String userId);

  /// Stops following user [userId]. If not following, does nothing.
  Future<void> unfollow(String userId);

  /// Users who follow [userId].
  Future<List<PublicUser>> fetchFollowers(String userId);

  /// Users that [userId] follows.
  Future<List<PublicUser>> fetchFollowing(String userId);

  /// Real id of the authenticated account, so the own profile is not opened
  /// from another user's lists.
  Future<String> fetchOwnUserId();

  /// Favorites of user [userId], from most recent to oldest.
  Future<List<Event>> fetchUserFavorites(String userId);
}

/// Explicit identifier of the own account for the follower and following
/// lists (review of PR #32). The own profile uses it instead of
/// the real id so it does not depend on how the backend identifies the user:
/// the HTTP implementation will translate it to `/users/me/followers` and
/// `/users/me/following`, or to the token id.
const ownProfileId = 'me';

/// Instance used by the app: the real backend.
UsersApi createUsersApi({AuthSessionStore? session}) =>
    HttpUsersApi(session: session);

/// Implementation with mocked data, for tests.
///
/// It stores a one-directional follow graph (follower → followed). The
/// authenticated user is [currentUserId] or, if none is given, [ownProfileId].
/// The lists only accept ids of known users or [ownProfileId]: any
/// other id is a 404.
class MockUsersApi implements UsersApi {
  MockUsersApi({
    this.session,
    List<PublicUser>? seed,
    Map<String, Set<String>>? follows,
    this.latency = const Duration(milliseconds: 300),
    this.currentUserId,
    Map<String, List<Event>> favorites = const {},
  }) : _users = {for (final u in seed ?? samplePublicUsers) u.username: u},
       _favorites = favorites {
    final graph = follows ?? (seed == null ? sampleFollows : null);
    if (graph != null) {
      graph.forEach((follower, followed) => _graph[follower] = {...followed});
    } else {
      _graph[_me] = {
        for (final u in _users.values)
          if (u.isFollowing) u.id,
      };
    }
  }

  /// Id of the authenticated user, to reject following oneself.
  final String? currentUserId;

  /// If null, the session is not checked.
  final AuthSessionStore? session;

  /// Artificial delay to simulate the network (zero in tests).
  final Duration latency;

  final Map<String, PublicUser> _users;

  /// User id → their favorites.
  final Map<String, List<Event>> _favorites;

  /// Follower → ids of the users they follow.
  final Map<String, Set<String>> _graph = {};

  String get _me => currentUserId ?? ownProfileId;

  Set<String> get _myFollowing => _graph.putIfAbsent(_me, () => {});

  @override
  Future<PublicUser> fetchPublicProfile(String username) async {
    await _simulateRequest(
      'Cal iniciar sessió per veure perfils d\'altres usuaris',
    );
    final user = _users[username];
    if (user == null) {
      throw const UsersApiException(
        'Aquest usuari no existeix',
        statusCode: 404,
      );
    }
    return user.copyWith(isFollowing: _myFollowing.contains(user.id));
  }

  @override
  Future<UserSearchPage> searchUsers(
    String query, {
    int page = 1,
    int limit = userSearchPageSize,
  }) async {
    await _simulateRequest('Cal iniciar sessió per cercar usuaris');
    final q = query.trim();
    if (!isSearchableUserQuery(q)) {
      return UserSearchPage.empty(page: page, limit: limit);
    }
    final needle = q.toLowerCase();
    final matches = [
      for (final user in _users.values)
        if (user.id != _me && user.username.toLowerCase().contains(needle))
          user.copyWith(isFollowing: _myFollowing.contains(user.id)),
    ];
    matches.sort(_compareUsernames);
    final start = (page - 1) * limit;
    return UserSearchPage(
      items: List.unmodifiable(matches.skip(start).take(limit)),
      page: page,
      limit: limit,
      total: matches.length,
    );
  }

  @override
  Future<void> follow(String userId) async {
    await _simulateRequest('Cal iniciar sessió per seguir altres usuaris');
    _requireUser(userId);
    if (userId == _me) {
      throw const UsersApiException(
        'No et pots seguir a tu mateix',
        statusCode: 400,
      );
    }
    _myFollowing.add(userId);
  }

  @override
  Future<void> unfollow(String userId) async {
    await _simulateRequest('Cal iniciar sessió per seguir altres usuaris');
    _requireUser(userId);
    _myFollowing.remove(userId);
  }

  @override
  Future<List<PublicUser>> fetchFollowers(String userId) async {
    await _simulateRequest('Cal iniciar sessió per veure els seguidors');
    final key = _resolve(userId);
    return List.unmodifiable([
      for (final MapEntry(key: follower, value: followed) in _graph.entries)
        if (followed.contains(key)) ?_userById(follower),
    ]);
  }

  @override
  Future<List<PublicUser>> fetchFollowing(String userId) async {
    await _simulateRequest('Cal iniciar sessió per veure els seguits');
    final key = _resolve(userId);
    return List.unmodifiable([
      for (final id in _graph[key] ?? const <String>{}) ?_userById(id),
    ]);
  }

  @override
  Future<String> fetchOwnUserId() async {
    await _simulateRequest('Cal iniciar sessió per veure els seguidors');
    return _me;
  }

  @override
  Future<List<Event>> fetchUserFavorites(String userId) async {
    await _simulateRequest(
      'Cal iniciar sessió per veure perfils d\'altres usuaris',
    );
    final key = _resolve(userId);
    return List.unmodifiable(_favorites[key] ?? const <Event>[]);
  }

  PublicUser? _userById(String id) {
    for (final user in _users.values) {
      if (user.id == id) {
        return user.copyWith(isFollowing: _myFollowing.contains(id));
      }
    }
    return null;
  }

  /// Graph key for [userId]: a known user or the own account
  /// ([ownProfileId]). Any other id is a 404.
  String _resolve(String userId) {
    if (userId == ownProfileId || userId == _me) return _me;
    if (_users.values.any((u) => u.id == userId)) return userId;
    throw const UsersApiException('Aquest usuari no existeix', statusCode: 404);
  }

  void _requireUser(String userId) {
    if (!_users.values.any((u) => u.id == userId)) {
      throw const UsersApiException(
        'Aquest usuari no existeix',
        statusCode: 404,
      );
    }
  }

  Future<void> _simulateRequest(String unauthorizedMessage) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final session = this.session;
    if (session == null) return;
    final token = await session.readToken();
    if (token == null || token.isEmpty) {
      throw UsersApiException(unauthorizedMessage, statusCode: 401);
    }
  }
}

int _compareUsernames(PublicUser a, PublicUser b) =>
    a.username.toLowerCase().compareTo(b.username.toLowerCase());

/// Mocked community users, including the own account ([ownProfileId]).
const samplePublicUsers = [
  PublicUser(id: ownProfileId, username: 'jo'),
  PublicUser(id: 'mock-user-1', username: 'laia_museus', sharedEventsCount: 4),
  PublicUser(id: 'mock-user-2', username: 'pau.fires', sharedEventsCount: 1),
  PublicUser(id: 'mock-user-3', username: 'marta_concerts'),
];

/// Mocked follows (follower → followed).
const sampleFollows = <String, Set<String>>{
  ownProfileId: {'mock-user-1'},
  'mock-user-1': {ownProfileId, 'mock-user-2'},
  'mock-user-2': {'mock-user-1'},
  'mock-user-3': {ownProfileId, 'mock-user-1'},
};

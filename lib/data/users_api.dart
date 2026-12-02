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

/// Perfil públic d'un altre usuari (H.U #60). Només conté dades públiques:
/// mai l'email ni cap altre camp privat.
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

  /// Actes als quals heu assistit tots dos.
  final int sharedEventsCount;

  /// L'usuari autenticat ja el segueix (H.U #61).
  final bool isFollowing;

  PublicUser copyWith({bool? isFollowing}) => PublicUser(
    id: id,
    username: username,
    avatarUrl: avatarUrl,
    sharedEventsCount: sharedEventsCount,
    isFollowing: isFollowing ?? this.isFollowing,
  );

  /// Llegeix el DTO públic. Ignora qualsevol altre camp que pogués arribar.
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

/// Mida mínima del text de la cerca d'usuaris (H.U #353).
const userSearchMinLength = 2;

/// Mida màxima: la d'un username.
const userSearchMaxLength = 30;

/// Resultats per pàgina que demana l'app (el backend en limita 50).
const userSearchPageSize = 20;

/// Mateixos caràcters que admet un username al backend: lletres, números,
/// punts, guions i guions baixos.
final _userSearchShape = RegExp(
  '^[\\p{L}\\p{N}_.-]{$userSearchMinLength,$userSearchMaxLength}\$',
  unicode: true,
);

/// Si [query] (ja sense espais al voltant) pot coincidir amb algun username.
/// Una cerca amb altres caràcters el backend la rebutja (400) i no pot trobar
/// ningú, així que l'app ni la fa.
bool isSearchableUserQuery(String query) => _userSearchShape.hasMatch(query);

/// Pàgina de resultats de `GET /users/search` (tasca #358).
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

  /// Perfils públics trobats: només id, username i avatar (RNF-12).
  final List<PublicUser> items;
  final int page;
  final int limit;

  /// Total d'usuaris que coincideixen amb la cerca (de totes les pàgines).
  final int total;

  /// Queden resultats per carregar en pàgines següents.
  bool get hasMore => items.isNotEmpty && page * limit < total;
}

/// Perfils públics dels usuaris de la comunitat.
///
/// Endpoints del backend (OpenAPI); vegeu [HttpUsersApi]:
/// - `GET /users/{username}` →
///   `{ "id", "username", "avatarUrl", "sharedEventsCount", "isFollowing" }`
///   (sense email)
/// - `POST /users/{id}/follow` i `DELETE /users/{id}/follow` (H.U #61,
///   tasca #181): seguir és idempotent i no es pot seguir un mateix
/// - `GET /users/{id}/followers` i `GET /users/{id}/following` (H.U #62,
///   tasca #183) → `{ "items": [{ id, username, avatarUrl? }], total }`
///   (`avatarUrl` pendent del backend; mentre no hi sigui, surt la inicial)
/// - `GET /users/{id}/favorites` → `{ "items": [Event] }` (pendent del
///   backend): preferits d'un altre usuari, sense l'estat de les alertes
/// - `GET /users/search?q=&page=&limit=` (H.U #353, tasca #355) →
///   `{ "items": [{ id, username, avatarUrl }], page, limit, total }`
/// - 404 si l'usuari no existeix; 401 sense JWT vàlid
abstract interface class UsersApi {
  Future<PublicUser> fetchPublicProfile(String username);

  /// Cerca usuaris pel nom d'usuari (coincidència parcial, sense distingir
  /// majúscules). L'usuari autenticat no surt mai als resultats.
  Future<UserSearchPage> searchUsers(
    String query, {
    int page = 1,
    int limit = userSearchPageSize,
  });

  /// Comença a seguir l'usuari [userId]. Si ja el segueix, no fa res.
  Future<void> follow(String userId);

  /// Deixa de seguir l'usuari [userId]. Si no el seguia, no fa res.
  Future<void> unfollow(String userId);

  /// Usuaris que segueixen [userId].
  Future<List<PublicUser>> fetchFollowers(String userId);

  /// Usuaris als quals segueix [userId].
  Future<List<PublicUser>> fetchFollowing(String userId);

  /// Id real del compte autenticat, per no obrir el perfil propi des de les
  /// llistes d'un altre usuari.
  Future<String> fetchOwnUserId();

  /// Preferits de l'usuari [userId], del més recent al més antic.
  Future<List<Event>> fetchUserFavorites(String userId);
}

/// Identificador explícit del compte propi per a les llistes de seguidors i
/// seguits (revisió de la PR #32). El perfil propi el fa servir en lloc de
/// l'id real perquè no depengui de com el backend identifica l'usuari: la
/// implementació HTTP el traduirà a `/users/me/followers` i
/// `/users/me/following`, o a l'id del token.
const ownProfileId = 'me';

/// Instància que fa servir l'app: el backend real.
UsersApi createUsersApi({AuthSessionStore? session}) =>
    HttpUsersApi(session: session);

/// Implementació amb dades simulades, per als tests.
///
/// Guarda un graf de seguiments unidireccional (seguidor → seguits). L'usuari
/// autenticat és [currentUserId] o, si no se'n dona cap, [ownProfileId]. Les
/// llistes només accepten ids d'usuaris coneguts o [ownProfileId]: qualsevol
/// altre id és un 404.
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

  /// Id de l'usuari autenticat, per rebutjar que se segueixi a si mateix.
  final String? currentUserId;

  /// Si és null no es comprova la sessió.
  final AuthSessionStore? session;

  /// Retard artificial per simular la xarxa (zero als tests).
  final Duration latency;

  final Map<String, PublicUser> _users;

  /// Id de l'usuari → els seus preferits.
  final Map<String, List<Event>> _favorites;

  /// Seguidor → ids dels usuaris que segueix.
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

  /// Clau del graf per a [userId]: un usuari conegut o el compte propi
  /// ([ownProfileId]). Qualsevol altre id és un 404.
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

/// Usuaris simulats de la comunitat, inclòs el propi compte ([ownProfileId]).
const samplePublicUsers = [
  PublicUser(id: ownProfileId, username: 'jo'),
  PublicUser(id: 'mock-user-1', username: 'laia_museus', sharedEventsCount: 4),
  PublicUser(id: 'mock-user-2', username: 'pau.fires', sharedEventsCount: 1),
  PublicUser(id: 'mock-user-3', username: 'marta_concerts'),
];

/// Seguiments simulats (seguidor → seguits).
const sampleFollows = <String, Set<String>>{
  ownProfileId: {'mock-user-1'},
  'mock-user-1': {ownProfileId, 'mock-user-2'},
  'mock-user-2': {'mock-user-1'},
  'mock-user-3': {ownProfileId, 'mock-user-1'},
};

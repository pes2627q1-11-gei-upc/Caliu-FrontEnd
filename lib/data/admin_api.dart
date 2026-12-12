import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_session.dart';

/// Mida de pàgina dels llistats del panell (el backend n'admet fins a 50).
const adminPageSize = 20;

/// Error d'un endpoint d'administració.
///
/// [statusCode] és null si no s'ha arribat a tenir resposta (xarxa, temps
/// d'espera) o si la resposta no té el format esperat. [code] és el codi
/// d'error del backend (p. ex. `USER_ALREADY_BLOCKED`).
class AdminApiException implements Exception {
  const AdminApiException({this.statusCode, this.code});

  final int? statusCode;
  final String? code;

  /// La sessió ja no és vàlida (401) o el compte ha deixat de ser
  /// administrador (403): cal tornar a comprovar l'accés al panell.
  bool get accessLost => statusCode == 401 || statusCode == 403;

  @override
  String toString() => 'AdminApiException($statusCode, $code)';
}

/// Una pàgina d'un llistat del panell (`{ items, page, limit, total }`).
class AdminPage<T> {
  const AdminPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int limit;
  final int total;

  /// Si queden elements per carregar després d'aquesta pàgina.
  bool get hasMore => page * limit < total;
}

enum AdminUserStatus { active, blocked }

/// Usuari al llistat del panell (`GET /admin/users`, tasca #332 del backend).
class AdminUser {
  const AdminUser({
    required this.id,
    required this.email,
    this.username,
    this.isAdmin = false,
    this.status = AdminUserStatus.active,
    this.blockReason,
    this.blockedAt,
    this.createdAt,
  });

  final String id;
  final String email;

  /// Null si el compte encara no ha triat nom d'usuari.
  final String? username;
  final bool isAdmin;
  final AdminUserStatus status;
  final String? blockReason;
  final DateTime? blockedAt;
  final DateTime? createdAt;

  bool get isBlocked => status == AdminUserStatus.blocked;

  /// Com s'anomena l'usuari al panell: `@username` o, si no en té, el correu.
  String get displayName => username == null ? email : '@$username';

  AdminUser blocked({required String reason, DateTime? at}) => AdminUser(
    id: id,
    email: email,
    username: username,
    isAdmin: isAdmin,
    status: AdminUserStatus.blocked,
    blockReason: reason,
    blockedAt: at ?? DateTime.now(),
    createdAt: createdAt,
  );

  AdminUser unblocked() => AdminUser(
    id: id,
    email: email,
    username: username,
    isAdmin: isAdmin,
    createdAt: createdAt,
  );

  /// Null si falta l'id o el correu: aquest usuari no es pot mostrar.
  static AdminUser? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['id'];
    final email = json['email'];
    if (id is! String || id.isEmpty || email is! String) return null;
    final username = json['username'];
    final block = json['block'];
    final blocked =
        json['status'] == 'blocked' || block is Map<String, dynamic>;
    return AdminUser(
      id: id,
      email: email,
      username: username is String && username.isNotEmpty ? username : null,
      isAdmin: json['role'] == 'admin',
      status: blocked ? AdminUserStatus.blocked : AdminUserStatus.active,
      blockReason: block is Map<String, dynamic> && block['reason'] is String
          ? block['reason'] as String
          : null,
      blockedAt: block is Map<String, dynamic>
          ? parseAdminDate(block['at'])
          : null,
      createdAt: parseAdminDate(json['createdAt']),
    );
  }
}

enum ModerationActionType { block, unblock, warning }

/// Qui ha fet una acció de moderació o a qui. [username] és null si el compte
/// ja no existeix (l'historial es conserva igualment).
class ModerationPerson {
  const ModerationPerson({required this.id, this.username});

  final String id;
  final String? username;

  static ModerationPerson? fromJson(Object? json) {
    if (json is! Map<String, dynamic> || json['id'] is! String) return null;
    final username = json['username'];
    return ModerationPerson(
      id: json['id'] as String,
      username: username is String && username.isNotEmpty ? username : null,
    );
  }
}

/// Entrada del registre de moderació (`GET /admin/moderation-actions`,
/// tasques #324 i #333 del backend). En un avís, [reason] és el text enviat.
class ModerationAction {
  const ModerationAction({
    required this.id,
    required this.type,
    required this.reason,
    required this.at,
    required this.admin,
    required this.user,
  });

  final String id;
  final ModerationActionType type;
  final String reason;
  final DateTime at;
  final ModerationPerson admin;
  final ModerationPerson user;

  /// Null si l'entrada no té el format esperat o és d'un tipus desconegut.
  static ModerationAction? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['id'];
    final type = ModerationActionType.values
        .where((value) => value.name == json['action'])
        .firstOrNull;
    final reason = json['reason'];
    final at = parseAdminDate(json['at']);
    final admin = ModerationPerson.fromJson(json['admin']);
    final user = ModerationPerson.fromJson(json['user']);
    if (id is! String ||
        type == null ||
        reason is! String ||
        at == null ||
        admin == null ||
        user == null) {
      return null;
    }
    return ModerationAction(
      id: id,
      type: type,
      reason: reason,
      at: at,
      admin: admin,
      user: user,
    );
  }
}

/// Resultat de l'última sincronització amb l'Agenda Cultural (backend #280).
/// Els comptadors poden ser null si el backend encara no els desa.
class AdminSyncState {
  const AdminSyncState({
    this.status,
    this.at,
    this.attempts,
    this.nextRetryAt,
    this.error,
    this.read,
    this.inserted,
    this.updated,
    this.errors,
    this.durationMs,
  });

  /// `success`, `retry_scheduled`, `failed` o `gave_up`.
  final String? status;

  /// Quan es va fer l'últim intent.
  final DateTime? at;
  final int? attempts;

  /// Quan es tornarà a provar (només amb `retry_scheduled`).
  final DateTime? nextRetryAt;
  final String? error;
  final int? read;
  final int? inserted;
  final int? updated;
  final int? errors;
  final int? durationMs;

  bool get succeeded => status == 'success';

  static AdminSyncState? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final summary = json['summary'];
    final counts = summary is Map<String, dynamic> ? summary : const {};
    int? count(Object? value) => value is num ? value.toInt() : null;
    final status = json['status'];
    final error = json['error'];
    return AdminSyncState(
      status: status is String ? status : null,
      at: parseAdminDate(json['at']),
      attempts: count(json['attempts']),
      nextRetryAt: parseAdminDate(json['nextRetryAt']),
      error: error is String && error.isNotEmpty ? error : null,
      read: count(counts['read']),
      inserted: count(counts['inserted']),
      updated: count(counts['updated']),
      errors: count(counts['errors']),
      durationMs: count(counts['durationMs']),
    );
  }
}

/// Dades bàsiques del resum del panell (`GET /admin/stats`, backend #334).
class AdminStats {
  const AdminStats({
    required this.users,
    required this.admins,
    required this.blockedUsers,
    required this.catalogEvents,
    required this.archivedEvents,
    this.lastSync,
    this.generatedAt,
  });

  final int users;
  final int admins;
  final int blockedUsers;

  /// Esdeveniments que l'app mostra (no arxivats).
  final int catalogEvents;
  final int archivedEvents;

  /// Null si la sincronització no s'ha executat mai.
  final AdminSyncState? lastSync;
  final DateTime? generatedAt;

  static AdminStats fromJson(Map<String, dynamic> json) {
    final users = json['users'];
    final events = json['events'];
    if (users is! Map<String, dynamic> || events is! Map<String, dynamic>) {
      throw const AdminApiException();
    }
    int count(Map<String, dynamic> map, String key) {
      final value = map[key];
      if (value is! num) throw const AdminApiException();
      return value.toInt();
    }

    return AdminStats(
      users: count(users, 'total'),
      admins: count(users, 'admins'),
      blockedUsers: count(users, 'blocked'),
      catalogEvents: count(events, 'catalog'),
      archivedEvents: count(events, 'archived'),
      lastSync: AdminSyncState.fromJson(json['lastSync']),
      generatedAt: parseAdminDate(json['generatedAt']),
    );
  }
}

/// Data ISO del backend en hora local; null si no n'és una.
DateTime? parseAdminDate(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// Endpoints del panell d'administració (H.U #237). Tots exigeixen sessió
/// d'un compte d'administrador: sense, responen 401 o 403.
abstract interface class AdminApi {
  /// Usuaris dels més nous als més antics, amb cerca parcial per nom o correu
  /// i filtre per estat (`GET /admin/users`).
  Future<AdminPage<AdminUser>> fetchUsers({
    String? query,
    AdminUserStatus? status,
    int page = 1,
    int limit = adminPageSize,
  });

  /// `POST /admin/users/{id}/block` amb el motiu (obligatori, fins a 500).
  Future<void> blockUser(String userId, {required String reason});

  /// `POST /admin/users/{id}/unblock` amb el motiu (obligatori, fins a 500).
  Future<void> unblockUser(String userId, {required String reason});

  /// `POST /users/{id}/warnings`: avís que l'usuari veurà en obrir l'app.
  Future<void> sendWarning(String userId, {required String text});

  /// Resum del sistema: usuaris, catàleg i última sincronització
  /// (`GET /admin/stats`).
  Future<AdminStats> fetchStats();

  /// Registre de moderació, del més recent al més antic, opcionalment d'un
  /// sol usuari i d'un tipus d'acció (`GET /admin/moderation-actions`).
  Future<AdminPage<ModerationAction>> fetchModerationActions({
    String? userId,
    ModerationActionType? type,
    int page = 1,
    int limit = adminPageSize,
  });
}

/// Instància que fa servir l'app: els endpoints reals del backend.
AdminApi createAdminApi({AuthSessionStore? session}) =>
    HttpAdminApi(session: session);

/// Longitud màxima del motiu d'un bloqueig o desbloqueig (backend #322).
const adminReasonMaxLength = 500;

/// Longitud màxima del text d'un avís (backend #323).
const adminWarningMaxLength = 1000;

class HttpAdminApi implements AdminApi {
  HttpAdminApi({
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

  @override
  Future<AdminPage<AdminUser>> fetchUsers({
    String? query,
    AdminUserStatus? status,
    int page = 1,
    int limit = adminPageSize,
  }) async {
    final q = query?.trim() ?? '';
    final json = await getJson('/admin/users', {
      if (q.isNotEmpty) 'q': q,
      if (status != null) 'status': status.name,
      'page': '$page',
      'limit': '$limit',
    });
    return parsePage(json, AdminUser.fromJson, page: page, limit: limit);
  }

  @override
  Future<void> blockUser(String userId, {required String reason}) => _moderate(
    '/admin/users/${Uri.encodeComponent(userId)}/block',
    {'reason': reason.trim()},
  );

  @override
  Future<void> unblockUser(String userId, {required String reason}) =>
      _moderate('/admin/users/${Uri.encodeComponent(userId)}/unblock', {
        'reason': reason.trim(),
      });

  @override
  Future<void> sendWarning(String userId, {required String text}) async {
    final response = await send(
      'POST',
      '/users/${Uri.encodeComponent(userId)}/warnings',
      body: {'text': text.trim()},
    );
    // El backend respon 404 sense cos si l'usuari no existeix.
    if (response.statusCode == 404) {
      throw const AdminApiException(statusCode: 404, code: 'USER_NOT_FOUND');
    }
    requireStatus(response, 201);
  }

  @override
  Future<AdminStats> fetchStats() async =>
      AdminStats.fromJson(await getJson('/admin/stats', const {}));

  @override
  Future<AdminPage<ModerationAction>> fetchModerationActions({
    String? userId,
    ModerationActionType? type,
    int page = 1,
    int limit = adminPageSize,
  }) async {
    final json = await getJson('/admin/moderation-actions', {
      'userId': ?userId,
      if (type != null) 'action': type.name,
      'page': '$page',
      'limit': '$limit',
    });
    return parsePage(json, ModerationAction.fromJson, page: page, limit: limit);
  }

  Future<void> _moderate(String path, Map<String, String> body) async {
    final response = await send('POST', path, body: body);
    requireStatus(response, 200);
  }

  /// `GET` d'un endpoint d'administració que respon un objecte JSON.
  Future<Map<String, dynamic>> getJson(
    String path,
    Map<String, String> query,
  ) async {
    final uri = Uri(path: path, queryParameters: query.isEmpty ? null : query);
    final response = await send('GET', uri.toString());
    requireStatus(response, 200);
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      // Es tracta com qualsevol altre format inesperat.
    }
    throw const AdminApiException();
  }

  /// Petició autenticada amb el token desat. Sense token, es comporta com un
  /// 401 del backend.
  Future<http.Response> send(String method, String path, {Object? body}) async {
    final String? token;
    try {
      token = await _session.readToken();
    } on Exception {
      throw const AdminApiException(statusCode: 401);
    }
    if (token == null) throw const AdminApiException(statusCode: 401);
    final uri = Uri.parse('$_baseUrl$path');
    final headers = {
      'authorization': 'Bearer $token',
      if (body != null) 'content-type': 'application/json',
    };
    try {
      final request = method == 'GET'
          ? _client.get(uri, headers: headers)
          : _client.post(uri, headers: headers, body: jsonEncode(body));
      return await request.timeout(_timeout);
    } on Exception {
      throw const AdminApiException();
    }
  }

  void requireStatus(http.Response response, int expected) {
    if (response.statusCode == expected) return;
    String? code;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['code'] is String) {
        code = decoded['code'] as String;
      }
    } on FormatException {
      code = null;
    }
    throw AdminApiException(statusCode: response.statusCode, code: code);
  }
}

/// Converteix `{ items, page, limit, total }`; els elements que no tenen el
/// format esperat es descarten.
AdminPage<T> parsePage<T>(
  Map<String, dynamic> json,
  T? Function(Object? item) parse, {
  required int page,
  required int limit,
}) {
  final items = json['items'];
  final total = json['total'];
  if (items is! List || total is! num) throw const AdminApiException();
  final pageValue = json['page'];
  final limitValue = json['limit'];
  return AdminPage(
    items: List.unmodifiable(items.map(parse).whereType<T>()),
    page: pageValue is num ? pageValue.toInt() : page,
    limit: limitValue is num ? limitValue.toInt() : limit,
    total: total.toInt(),
  );
}

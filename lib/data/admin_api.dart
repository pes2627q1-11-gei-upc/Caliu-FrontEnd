import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_session.dart';

/// Page size of the panel lists (the backend allows up to 50).
const adminPageSize = 20;

/// Error of an admin endpoint.
///
/// [statusCode] is null if no response was received (network,
/// timeout) or if the response does not have the expected format. [code] is the
/// backend error code (e.g. `USER_ALREADY_BLOCKED`).
class AdminApiException implements Exception {
  const AdminApiException({this.statusCode, this.code});

  final int? statusCode;
  final String? code;

  /// The session is no longer valid (401) or the account is no longer an
  /// administrator (403): access to the panel must be checked again.
  bool get accessLost => statusCode == 401 || statusCode == 403;

  @override
  String toString() => 'AdminApiException($statusCode, $code)';
}

/// A page of a panel list (`{ items, page, limit, total }`).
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

  /// Whether there are items left to load after this page.
  bool get hasMore => page * limit < total;
}

enum AdminUserStatus { active, blocked }

/// User in the panel list (`GET /admin/users`, backend task #332).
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

  /// Null if the account has not chosen a username yet.
  final String? username;
  final bool isAdmin;
  final AdminUserStatus status;
  final String? blockReason;
  final DateTime? blockedAt;
  final DateTime? createdAt;

  bool get isBlocked => status == AdminUserStatus.blocked;

  /// How the user is named in the panel: `@username` or, if none, the email.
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

  /// Null if the id or the email is missing: this user cannot be shown.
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

/// Who performed a moderation action or to whom. [username] is null if the
/// account no longer exists (the history is kept anyway).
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

/// Moderation log entry (`GET /admin/moderation-actions`,
/// backend tasks #324 and #333). In a warning, [reason] is the sent text.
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

  /// Null if the entry does not have the expected format or is of an unknown
  /// type.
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

/// Result of the last sync with the Agenda Cultural (backend #280).
/// The counters may be null if the backend does not store them yet.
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

  /// `success`, `retry_scheduled`, `failed` or `gave_up`.
  final String? status;

  /// When the last attempt was made.
  final DateTime? at;
  final int? attempts;

  /// When it will be retried (only with `retry_scheduled`).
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

/// Basic data of the panel summary (`GET /admin/stats`, backend #334).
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

  /// Events shown by the app (not archived).
  final int catalogEvents;
  final int archivedEvents;

  /// Null if the sync has never run.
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

/// ISO date from the backend in local time; null if it is not one.
DateTime? parseAdminDate(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// Admin panel endpoints (H.U #237). All require the session
/// of an administrator account: without it, they respond 401 or 403.
abstract interface class AdminApi {
  /// Users from newest to oldest, with partial search by name or email
  /// and status filter (`GET /admin/users`).
  Future<AdminPage<AdminUser>> fetchUsers({
    String? query,
    AdminUserStatus? status,
    int page = 1,
    int limit = adminPageSize,
  });

  /// `POST /admin/users/{id}/block` with the reason (required, up to 500).
  Future<void> blockUser(String userId, {required String reason});

  /// `POST /admin/users/{id}/unblock` with the reason (required, up to 500).
  Future<void> unblockUser(String userId, {required String reason});

  /// `POST /users/{id}/warnings`: warning the user will see when opening the
  /// app.
  Future<void> sendWarning(String userId, {required String text});

  /// System summary: users, catalog and last sync
  /// (`GET /admin/stats`).
  Future<AdminStats> fetchStats();

  /// Moderation log, from most recent to oldest, optionally of a
  /// single user and an action type (`GET /admin/moderation-actions`).
  Future<AdminPage<ModerationAction>> fetchModerationActions({
    String? userId,
    ModerationActionType? type,
    int page = 1,
    int limit = adminPageSize,
  });
}

/// Instance used by the app: the real backend endpoints.
AdminApi createAdminApi({AuthSessionStore? session}) =>
    HttpAdminApi(session: session);

/// Maximum length of a block or unblock reason (backend #322).
const adminReasonMaxLength = 500;

/// Maximum length of a warning text (backend #323).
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
    // The backend responds 404 without a body if the user does not exist.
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

  /// `GET` of an admin endpoint that responds with a JSON object.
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
      // Treated like any other unexpected format.
    }
    throw const AdminApiException();
  }

  /// Authenticated request with the saved token. Without a token, it behaves
  /// like a backend 401.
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

/// Converts `{ items, page, limit, total }`; items that do not have the
/// expected format are discarded.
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

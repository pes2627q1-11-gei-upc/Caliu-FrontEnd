import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/admin_api.dart';
import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Sessió en memòria per als tests del panell d'administració (H.U #237).
class AdminMemorySession implements AuthSessionStore {
  AdminMemorySession([this.token = 'jwt-admin']);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

/// Cos de `GET /users/me` amb el rol indicat.
Map<String, Object?> profileJson({String role = 'admin'}) => {
  'id': '6710f1c2a1b2c3d4e5f60799',
  'username': role == 'admin' ? 'anna_admin' : 'pau',
  'email': role == 'admin' ? 'anna@caliu.cat' : 'pau@caliu.cat',
  'preferences': <String>[],
  'role': role,
};

http.Response jsonResponse(Object? body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// [AuthApi] que respon `GET /users/me` amb [me] i `POST /auth/logout` amb 204.
AuthApi fakeAuthApi(http.Response Function() me, {List<String>? calls}) =>
    AuthApi(
      baseUrl: 'http://api.test',
      client: MockClient((request) async {
        calls?.add('${request.method} ${request.url.path}');
        if (request.url.path == '/auth/logout') return http.Response('', 204);
        return me();
      }),
    );

/// [AdminApi] en memòria: filtra [users] com el backend i registra les crides.
class FakeAdminApi implements AdminApi {
  FakeAdminApi({List<AdminUser>? users}) : users = [...?users];

  List<AdminUser> users;
  final calls = <String>[];

  /// Si no és null, bloquejar i desbloquejar esperen que es completi (per
  /// simular una resposta lenta).
  Completer<void>? hold;

  /// Error que llançarà la propera crida (i després s'esborra).
  AdminApiException? nextError;

  void _maybeFail() {
    final error = nextError;
    if (error == null) return;
    nextError = null;
    throw error;
  }

  @override
  Future<AdminPage<AdminUser>> fetchUsers({
    String? query,
    AdminUserStatus? status,
    int page = 1,
    int limit = adminPageSize,
  }) async {
    calls.add('users q=${query ?? ''} status=${status?.name} page=$page');
    _maybeFail();
    final q = (query ?? '').trim().toLowerCase();
    final matching = users
        .where(
          (u) =>
              q.isEmpty ||
              (u.username ?? '').toLowerCase().contains(q) ||
              u.email.toLowerCase().contains(q),
        )
        .where((u) => status == null || u.status == status)
        .toList();
    return AdminPage(
      items: matching.skip((page - 1) * limit).take(limit).toList(),
      page: page,
      limit: limit,
      total: matching.length,
    );
  }

  @override
  Future<void> blockUser(String userId, {required String reason}) async {
    calls.add('block $userId $reason');
    await hold?.future;
    _maybeFail();
    _update(userId, (u) => u.blocked(reason: reason));
  }

  @override
  Future<void> unblockUser(String userId, {required String reason}) async {
    calls.add('unblock $userId $reason');
    await hold?.future;
    _maybeFail();
    _update(userId, (u) => u.unblocked());
  }

  /// Aplica un canvi a l'usuari com ho faria el backend.
  void _update(String userId, AdminUser Function(AdminUser user) change) {
    users = [for (final u in users) u.id == userId ? change(u) : u];
  }

  @override
  Future<void> sendWarning(String userId, {required String text}) async {
    calls.add('warn $userId $text');
    _maybeFail();
  }
}

/// Usuari de prova per al llistat del panell.
AdminUser adminUser(
  String username, {
  bool blocked = false,
  bool isAdmin = false,
  String? reason,
}) => AdminUser(
  id: 'id-$username',
  username: username,
  email: '$username@caliu.cat',
  isAdmin: isAdmin,
  status: blocked ? AdminUserStatus.blocked : AdminUserStatus.active,
  blockReason: reason,
);

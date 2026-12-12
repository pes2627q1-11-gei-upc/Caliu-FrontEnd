import 'dart:convert';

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

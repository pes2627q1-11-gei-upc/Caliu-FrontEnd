import 'dart:convert';

import 'package:caliu/data/admin_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/admin_fakes.dart';

(HttpAdminApi, List<http.Request>) _api(
  http.Response Function(http.Request request) handler, {
  String? token = 'jwt-admin',
}) {
  final requests = <http.Request>[];
  final api = HttpAdminApi(
    baseUrl: 'http://api.test',
    session: AdminMemorySession(token),
    client: MockClient((request) async {
      requests.add(request);
      return handler(request);
    }),
  );
  return (api, requests);
}

Matcher _adminError({int? status, String? code}) => throwsA(
  isA<AdminApiException>()
      .having((e) => e.statusCode, 'statusCode', status)
      .having((e) => e.code, 'code', code),
);

void main() {
  group('GET /admin/users', () {
    test('envia la cerca, l’estat i la pàgina amb el token', () async {
      final (api, requests) = _api(
        (_) => jsonResponse({
          'items': [
            {
              'id': 'u1',
              'username': 'laia',
              'email': 'laia@caliu.cat',
              'role': 'user',
              'status': 'blocked',
              'block': {
                'reason': 'Spam',
                'at': '2026-12-10T10:00:00.000Z',
                'by': 'a1',
              },
              'createdAt': '2026-11-01T10:00:00.000Z',
            },
            {'id': 'u2', 'username': null, 'email': 'nou@caliu.cat'},
            {'username': 'sense-id'},
          ],
          'page': 2,
          'limit': 20,
          'total': 45,
        }),
      );

      final page = await api.fetchUsers(
        query: '  laia ',
        status: AdminUserStatus.blocked,
        page: 2,
      );

      final request = requests.single;
      expect(request.url.path, '/admin/users');
      expect(request.url.queryParameters, {
        'q': 'laia',
        'status': 'blocked',
        'page': '2',
        'limit': '20',
      });
      expect(request.headers['authorization'], 'Bearer jwt-admin');
      expect(page.items, hasLength(2));
      expect(page.hasMore, isTrue);
      final laia = page.items.first;
      expect(laia.isBlocked, isTrue);
      expect(laia.blockReason, 'Spam');
      expect(laia.blockedAt, DateTime.utc(2026, 12, 10, 10).toLocal());
      expect(laia.displayName, '@laia');
      expect(page.items.last.displayName, 'nou@caliu.cat');
      expect(page.items.last.isBlocked, isFalse);
    });

    test('sense cerca no envia q', () async {
      final (api, requests) = _api(
        (_) => jsonResponse({'items': [], 'page': 1, 'limit': 20, 'total': 0}),
      );
      final page = await api.fetchUsers(query: '   ');
      expect(requests.single.url.queryParameters.containsKey('q'), isFalse);
      expect(page.hasMore, isFalse);
    });

    test('401 i 403 indiquen que s’ha perdut l’accés', () async {
      for (final status in [401, 403]) {
        final (api, _) = _api(
          (_) => jsonResponse({
            'error': 'Cal ser administrador',
            'code': 'ADMIN_REQUIRED',
          }, status),
        );
        await expectLater(
          api.fetchUsers(),
          throwsA(
            isA<AdminApiException>().having(
              (e) => e.accessLost,
              'accessLost',
              isTrue,
            ),
          ),
        );
      }
    });

    test('sense token no fa cap petició', () async {
      final (api, requests) = _api((_) => jsonResponse({}), token: null);
      await expectLater(api.fetchUsers(), _adminError(status: 401));
      expect(requests, isEmpty);
    });

    test('un format inesperat és un error sense estat', () async {
      final (api, _) = _api((_) => http.Response('<html>', 200));
      await expectLater(api.fetchUsers(), _adminError());
      final (api2, _) = _api((_) => jsonResponse({'items': 'no'}));
      await expectLater(api2.fetchUsers(), _adminError());
    });

    test('un error de xarxa és un error sense estat', () async {
      final api = HttpAdminApi(
        baseUrl: 'http://api.test',
        session: AdminMemorySession(),
        client: MockClient((_) async => throw http.ClientException('off')),
      );
      await expectLater(api.fetchUsers(), _adminError());
    });
  });

  group('moderació', () {
    test('bloquejar i desbloquejar envien el motiu', () async {
      final (api, requests) = _api(
        (_) => jsonResponse({'id': 'u1', 'blocked': true}),
      );

      await api.blockUser('u1', reason: ' Spam ');
      await api.unblockUser('u1', reason: 'Error');

      expect(requests.map((r) => '${r.method} ${r.url.path}'), [
        'POST /admin/users/u1/block',
        'POST /admin/users/u1/unblock',
      ]);
      expect(jsonDecode(requests.first.body), {'reason': 'Spam'});
      expect(requests.first.headers['content-type'], contains('json'));
    });

    test('un 409 conserva el codi del backend', () async {
      final (api, _) = _api(
        (_) => jsonResponse({
          'error': 'L’usuari ja està bloquejat',
          'code': 'USER_ALREADY_BLOCKED',
        }, 409),
      );
      await expectLater(
        api.blockUser('u1', reason: 'Spam'),
        _adminError(status: 409, code: 'USER_ALREADY_BLOCKED'),
      );
    });

    test('enviar un avís fa servir POST /users/{id}/warnings', () async {
      final (api, requests) = _api((_) => jsonResponse({'id': 'w1'}, 201));

      await api.sendWarning('u1', text: ' Compte amb el xat ');

      expect(requests.single.url.path, '/users/u1/warnings');
      expect(jsonDecode(requests.single.body), {'text': 'Compte amb el xat'});
    });

    test('un avís a un usuari inexistent és USER_NOT_FOUND', () async {
      final (api, _) = _api((_) => http.Response('Not Found', 404));
      await expectLater(
        api.sendWarning('u1', text: 'Hola'),
        _adminError(status: 404, code: 'USER_NOT_FOUND'),
      );
    });
  });

  group('GET /admin/moderation-actions', () {
    test('filtra per usuari i tipus i llegeix les entrades', () async {
      final (api, requests) = _api(
        (_) => jsonResponse({
          'items': [
            {
              'id': 'm1',
              'action': 'block',
              'reason': 'Spam',
              'at': '2026-12-09T17:30:00.000Z',
              'admin': {'id': 'a1', 'username': 'anna'},
              'user': {'id': 'u1', 'username': null},
            },
            {
              'id': 'm2',
              'action': 'desconeguda',
              'reason': 'x',
              'at': '2026-12-09T17:30:00.000Z',
              'admin': {'id': 'a1'},
              'user': {'id': 'u1'},
            },
          ],
          'page': 1,
          'limit': 20,
          'total': 1,
        }),
      );

      final page = await api.fetchModerationActions(
        userId: 'u1',
        type: ModerationActionType.block,
      );

      expect(requests.single.url.path, '/admin/moderation-actions');
      expect(requests.single.url.queryParameters, {
        'userId': 'u1',
        'action': 'block',
        'page': '1',
        'limit': '20',
      });
      final action = page.items.single;
      expect(action.type, ModerationActionType.block);
      expect(action.admin.username, 'anna');
      expect(action.user.username, isNull);
      expect(action.at, DateTime.utc(2026, 12, 9, 17, 30).toLocal());
    });

    test('sense filtres només envia la paginació', () async {
      final (api, requests) = _api(
        (_) => jsonResponse({'items': [], 'page': 3, 'limit': 20, 'total': 41}),
      );
      final page = await api.fetchModerationActions(page: 3);
      expect(requests.single.url.queryParameters.keys, ['page', 'limit']);
      expect(page.hasMore, isFalse);
    });
  });

  group('GET /admin/stats', () {
    test('llegeix els recomptes i l’última sincronització', () async {
      final (api, requests) = _api(
        (_) => jsonResponse({
          'users': {'total': 120, 'admins': 2, 'blocked': 5},
          'events': {'catalog': 4300, 'archived': 80},
          'lastSync': {
            'status': 'retry_scheduled',
            'at': '2026-12-12T05:00:00.000Z',
            'day': '2026-12-12',
            'attempts': 2,
            'nextRetryAt': '2026-12-12T06:00:00.000Z',
            'error': 'Timeout',
            'summary': {
              'read': 4400,
              'inserted': 12,
              'updated': 30,
              'errors': null,
              'durationMs': 5000,
            },
          },
          'generatedAt': '2026-12-12T10:00:00.000Z',
        }),
      );

      final stats = await api.fetchStats();

      expect(requests.single.url.path, '/admin/stats');
      expect(requests.single.url.query, isEmpty);
      expect(stats.users, 120);
      expect(stats.admins, 2);
      expect(stats.blockedUsers, 5);
      expect(stats.catalogEvents, 4300);
      expect(stats.archivedEvents, 80);
      final sync = stats.lastSync!;
      expect(sync.status, 'retry_scheduled');
      expect(sync.succeeded, isFalse);
      expect(sync.attempts, 2);
      expect(sync.nextRetryAt, DateTime.utc(2026, 12, 12, 6).toLocal());
      expect(sync.error, 'Timeout');
      expect(sync.read, 4400);
      expect(sync.errors, isNull);
      expect(stats.generatedAt, isNotNull);
    });

    test('sense sincronitzacions, lastSync és null', () async {
      final (api, _) = _api(
        (_) => jsonResponse({
          'users': {'total': 1, 'admins': 1, 'blocked': 0},
          'events': {'catalog': 0, 'archived': 0},
          'lastSync': null,
        }),
      );
      final stats = await api.fetchStats();
      expect(stats.lastSync, isNull);
      expect(stats.generatedAt, isNull);
    });

    test('sense recomptes és un format inesperat', () async {
      final (api, _) = _api(
        (_) => jsonResponse({
          'users': {'total': 'molts'},
          'events': {},
        }),
      );
      await expectLater(api.fetchStats(), _adminError());
    });
  });

  test('l’usuari bloquejat i desbloquejat conserva les dades', () {
    final user = adminUser('laia');
    final blocked = user.blocked(reason: 'Spam');
    expect(blocked.isBlocked, isTrue);
    expect(blocked.blockReason, 'Spam');
    expect(blocked.email, user.email);
    expect(blocked.unblocked().isBlocked, isFalse);
    expect(blocked.unblocked().blockReason, isNull);
    expect(AdminUser.fromJson('no'), isNull);
  });
}

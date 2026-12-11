import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/user_data_sync.dart';
import 'package:caliu/data/users_api.dart';
import 'package:caliu/data/users_http_api.dart';
import 'package:caliu/data/warnings_api.dart';
import 'package:caliu/data/warnings_controller.dart';
import 'package:caliu/widgets/pending_warnings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

const _baseUrl = 'http://127.0.0.1:3000';

class _MemorySession implements AuthSessionStore {
  _MemorySession([this.token = 'jwt-prova']);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

(HttpUsersApi, List<http.Request>) _api(
  Future<http.Response> Function(http.Request request) handler, {
  AuthSessionStore? session,
}) {
  final requests = <http.Request>[];
  final api = HttpUsersApi(
    client: MockClient((request) {
      requests.add(request);
      return handler(request);
    }),
    baseUrl: _baseUrl,
    session: session ?? _MemorySession(),
  );
  return (api, requests);
}

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

Matcher _error(int? status) => throwsA(
  isA<UsersApiException>().having((e) => e.statusCode, 'statusCode', status),
);

/// API d'avisos en memòria per als tests del controlador i del diàleg.
class _FakeWarningsApi implements WarningsApi {
  _FakeWarningsApi(this.warnings);

  List<UserWarning> warnings;
  final List<String> read = [];
  Object? loadError;
  Object? readError;
  Completer<void>? loadGate;

  @override
  Future<List<UserWarning>> fetchPendingWarnings() async {
    final snapshot = List<UserWarning>.of(warnings);
    await loadGate?.future;
    final error = loadError;
    if (error != null) throw error;
    return snapshot;
  }

  @override
  Future<void> markWarningRead(String warningId) async {
    read.add(warningId);
    final error = readError;
    if (error != null) throw error;
    warnings = [
      for (final w in warnings)
        if (w.id != warningId) w,
    ];
  }
}

const _first = UserWarning(id: 'w1', text: 'Primer avís');
const _second = UserWarning(id: 'w2', text: 'Segon avís');

void main() {
  group('HttpUsersApi: avisos (tasca #326)', () {
    test(
      'GET /users/me/warnings amb el token, del més antic al més recent',
      () async {
        final (api, requests) = _api(
          (_) async => _json({
            'items': [
              {
                '_id': 'w2',
                'text': 'Segon',
                'createdAt': '2026-12-08T10:00:00.000Z',
              },
              {'_id': 'w1', 'text': 'Primer'},
            ],
          }),
        );

        final warnings = await api.fetchPendingWarnings();

        expect(requests.single.method, 'GET');
        expect(requests.single.url.toString(), '$_baseUrl/users/me/warnings');
        expect(requests.single.headers['authorization'], 'Bearer jwt-prova');
        expect(warnings.map((w) => w.id), ['w1', 'w2']);
        expect(warnings.first.createdAt, isNull);
        expect(
          warnings.last.createdAt,
          DateTime.utc(2026, 12, 8, 10).toLocal(),
        );
      },
    );

    test('descarta els avisos sense id o sense text', () async {
      final (api, _) = _api(
        (_) async => _json({
          'items': [
            {'_id': 'w1', 'text': ''},
            {'text': 'Sense id'},
            'no és un objecte',
            {'_id': 'w2', 'text': 'Bo'},
          ],
        }),
      );

      expect((await api.fetchPendingWarnings()).map((w) => w.id), ['w2']);
    });

    test('sense sessió no fa la petició i és un 401', () async {
      final (api, requests) = _api(
        (_) async => _json({'items': []}),
        session: _MemorySession(null),
      );

      await expectLater(api.fetchPendingWarnings(), _error(401));
      expect(requests, isEmpty);
    });

    test('401 i 500 del servidor són errors', () async {
      final (unauthorized, _) = _api((_) async => http.Response('', 401));
      await expectLater(unauthorized.fetchPendingWarnings(), _error(401));

      final (failing, _) = _api((_) async => http.Response('', 500));
      await expectLater(failing.fetchPendingWarnings(), _error(500));
    });

    test('una resposta sense items és un error de format', () async {
      final (api, _) = _api((_) async => _json({'avisos': []}));
      await expectLater(api.fetchPendingWarnings(), _error(null));
    });

    test('marcar llegit fa PUT /users/me/warnings/{id}/read', () async {
      final (api, requests) = _api((_) async => http.Response('', 204));

      await api.markWarningRead('w 1');

      expect(requests.single.method, 'PUT');
      expect(
        requests.single.url.toString(),
        '$_baseUrl/users/me/warnings/w%201/read',
      );
      expect(requests.single.headers['authorization'], 'Bearer jwt-prova');
    });

    test(
      'marcar llegit un avís que ja no hi és (404) no és un error',
      () async {
        final (api, _) = _api((_) async => http.Response('', 404));
        await api.markWarningRead('w1');
      },
    );

    test('marcar llegit: 401 i 500 són errors', () async {
      final (unauthorized, _) = _api((_) async => http.Response('', 401));
      await expectLater(unauthorized.markWarningRead('w1'), _error(401));

      final (failing, _) = _api((_) async => http.Response('', 500));
      await expectLater(failing.markWarningRead('w1'), _error(500));
    });

    test('sense xarxa és un error de xarxa', () async {
      final (api, _) = _api((_) async => throw http.ClientException('off'));
      await expectLater(api.fetchPendingWarnings(), _error(null));
    });
  });

  group('WarningsController', () {
    test('carrega els pendents i en marcar-ne un desapareix', () async {
      final api = _FakeWarningsApi([_first, _second]);
      final controller = WarningsController(api);

      await controller.load();
      expect(controller.pending.map((w) => w.id), ['w1', 'w2']);

      await controller.markRead('w1');
      expect(controller.pending.map((w) => w.id), ['w2']);
      expect(api.read, ['w1']);
    });

    test('si el PUT falla, no torna a sortir en aquesta sessió', () async {
      final api = _FakeWarningsApi([_first])
        ..readError = const UsersApiException('x');
      final controller = WarningsController(api);

      await controller.load();
      await controller.markRead('w1');
      await controller.load();

      expect(controller.pending, isEmpty);
    });

    test('un error en carregar no esborra res ni llança', () async {
      final api = _FakeWarningsApi([_first]);
      final controller = WarningsController(api);
      await controller.load();

      api.loadError = const UsersApiException('x', statusCode: 401);
      await controller.load();

      expect(controller.pending.map((w) => w.id), ['w1']);
    });

    test('UserDataSync els carrega en entrar i els oblida en sortir', () async {
      final controller = WarningsController(_FakeWarningsApi([_first]));
      final sync = UserDataSync(warnings: controller);

      await sync.load();
      expect(controller.pending.map((w) => w.id), ['w1']);

      sync.clear();
      expect(controller.pending, isEmpty);
    });

    test('clear() oblida els avisos i descarta la càrrega en curs', () async {
      final api = _FakeWarningsApi([_first])..loadGate = Completer<void>();
      final controller = WarningsController(api);

      final loading = controller.load();
      controller.clear();
      api.loadGate!.complete();
      await loading;

      expect(controller.pending, isEmpty);
    });
  });

  group('Diàleg d\'avisos pendents (tasca #327)', () {
    Future<WarningsController> pump(
      WidgetTester tester,
      _FakeWarningsApi api, {
      bool loadFirst = true,
    }) async {
      final controller = WarningsController(api);
      if (loadFirst) await controller.load();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: PendingWarnings(
            controller: controller,
            child: const Scaffold(body: Text('Inici')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return controller;
    }

    testWidgets('sense avisos no surt cap diàleg', (tester) async {
      await pump(tester, _FakeWarningsApi([]));

      expect(find.text('Inici'), findsOneWidget);
      expect(find.byKey(const Key('pending-warning')), findsNothing);
    });

    testWidgets('mostra els avisos d\'un en un i els marca com a llegits', (
      tester,
    ) async {
      final api = _FakeWarningsApi([
        UserWarning(
          id: 'w1',
          text: 'Primer avís',
          createdAt: DateTime(2026, 12, 8),
        ),
        _second,
      ]);
      final controller = await pump(tester, api);

      expect(find.text("Avís de l'equip de Caliu"), findsOneWidget);
      expect(find.text('Primer avís'), findsOneWidget);
      expect(find.text('1 de 2'), findsOneWidget);
      expect(find.textContaining('Enviat el'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pending-warning-accept')));
      await tester.pumpAndSettle();

      expect(find.text('Segon avís'), findsOneWidget);
      expect(find.text('2 de 2'), findsOneWidget);
      expect(find.textContaining('Enviat el'), findsNothing);
      expect(api.read, ['w1']);

      await tester.tap(find.text('Entesos'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pending-warning')), findsNothing);
      expect(api.read, ['w1', 'w2']);
      expect(controller.pending, isEmpty);
    });

    testWidgets('un sol avís no mostra el comptador', (tester) async {
      await pump(tester, _FakeWarningsApi([_first]));

      expect(find.text('Primer avís'), findsOneWidget);
      expect(find.text('1 de 1'), findsNothing);
    });

    testWidgets('no es tanca amb el botó enrere ni tocant fora', (
      tester,
    ) async {
      final api = _FakeWarningsApi([_first]);
      await pump(tester, api);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      await navigator.maybePop();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pending-warning')), findsOneWidget);
      expect(api.read, isEmpty);
    });

    testWidgets('surt quan els avisos arriben després (p. ex. en iniciar '
        'sessió)', (tester) async {
      final api = _FakeWarningsApi([_first]);
      final controller = await pump(tester, api, loadFirst: false);
      expect(find.byKey(const Key('pending-warning')), findsNothing);

      await controller.load();
      await tester.pumpAndSettle();

      expect(find.text('Primer avís'), findsOneWidget);
    });
  });
}

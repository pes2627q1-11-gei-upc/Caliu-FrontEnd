import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/share_links_api.dart';
import 'package:caliu/deep_links.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_localizations_ca.dart';
import 'package:caliu/main.dart';
import 'package:caliu/shared_plan_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _code = 'Ab3_d-Ef9Z';
final _now = DateTime.utc(2026, 12, 12, 12);

class _NoSession implements AuthSessionStore {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> saveToken(String value) async {}

  @override
  Future<void> clear() async {}
}

Map<String, dynamic> _event(String id, String title, {bool past = false}) => {
  'id': id,
  'title': title,
  'startDate': past ? '2026-11-01T18:00:00.000Z' : '2026-12-20T18:00:00.000Z',
  'endDate': past ? '2026-11-01T20:00:00.000Z' : '2026-12-20T20:00:00.000Z',
  'municipality': 'Girona',
  'imageUrl': 'https://img.test/$id.jpg',
  'status': past ? 'past' : 'upcoming',
};

http.Response _plan(List<Map<String, dynamic>> events) => http.Response(
  jsonEncode({
    'code': _code,
    'createdAt': '2026-12-07T10:00:00.000Z',
    'events': events,
  }),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

ShareLinksApi _api(MockClientHandler handler) => ShareLinksApi(
  client: MockClient(handler),
  baseUrl: 'https://api.test',
  session: _NoSession(),
  languageCode: () => 'es',
);

Future<ShareLinkFailure> _failure(Future<Object?> future) async {
  try {
    await future;
  } on ShareLinkException catch (e) {
    return e.failure;
  }
  fail('Havia de llançar ShareLinkException');
}

Widget _fakeDetail(Event event) => Scaffold(body: Text('fitxa ${event.id}'));

Future<void> _pumpScreen(WidgetTester tester, ShareLinksApi api) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ca'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SharedPlanScreen(
        code: _code,
        api: api,
        eventScreen: _fakeDetail,
        now: _now,
      ),
    ),
  );
}

void main() {
  final strings = AppLocalizationsCa();

  group('ShareLinksApi.fetch (tasca #346)', () {
    test('consulta l’enllaç sense sessió i en l’idioma de l’app', () async {
      late http.Request sent;
      final api = _api((request) async {
        sent = request;
        return _plan([
          _event('e1', 'Concert'),
          {'id': 'e2', 'status': 'missing'},
          _event('e3', 'Fira', past: true),
        ]);
      });

      final plan = await api.fetch(_code);

      expect(sent.method, 'GET');
      expect(
        sent.url.toString(),
        'https://api.test/share-links/$_code?lang=es',
      );
      expect(sent.headers.containsKey('authorization'), isFalse);
      expect(plan.code, _code);
      expect(plan.events.map((e) => e.id), ['e1', 'e3']);
      expect(plan.events.first.imageUrl, 'https://img.test/e1.jpg');
      expect(plan.missing, 1);
    });

    test('un codi mal format no arriba al servidor', () async {
      var calls = 0;
      final api = _api((request) async {
        calls++;
        return _plan([]);
      });

      expect(await _failure(api.fetch('curt')), ShareLinkFailure.linkNotFound);
      expect(calls, 0);
    });

    test('tradueix cada resposta d’error', () async {
      Future<ShareLinkFailure> failureFor(http.Response response) =>
          _failure(_api((_) async => response).fetch(_code));

      expect(
        await failureFor(http.Response('{"code":"SHARE_LINK_NOT_FOUND"}', 404)),
        ShareLinkFailure.linkNotFound,
      );
      expect(
        await failureFor(http.Response('<html>', 502)),
        ShareLinkFailure.unknown,
      );
      expect(
        await failureFor(http.Response('{"events":"no"}', 200)),
        ShareLinkFailure.invalidResponse,
      );
      expect(
        await _failure(
          _api((_) async => throw http.ClientException('offline')).fetch(_code),
        ),
        ShareLinkFailure.network,
      );
    });

    test('té missatge propi', () {
      expect(
        shareLinkErrorMessage(ShareLinkFailure.linkNotFound, strings),
        strings.sharedPlanNotFound,
      );
    });
  });

  group('Ruta dels enllaços /s/{code}', () {
    test('reconeix la ruta o la URL sencera', () {
      expect(shareCodeFromRoute('/s/$_code'), _code);
      expect(
        shareCodeFromRoute('https://caliu-api.onrender.com/s/$_code'),
        _code,
      );
      expect(shareCodeFromRoute('/s/$_code?utm=x'), _code);
    });

    test('ignora la resta de rutes', () {
      for (final route in [
        null,
        '/',
        '/s',
        '/s/curt',
        '/x/$_code',
        '/s/$_code/x',
      ]) {
        expect(shareCodeFromRoute(route), isNull, reason: '$route');
      }
    });

    test('genera la pantalla del pla només per als enllaços', () {
      final route = deepLinkRoute(const RouteSettings(name: '/s/$_code'));
      expect(route, isA<MaterialPageRoute<void>>());
      expect(deepLinkRoute(const RouteSettings(name: '/altre')), isNull);
    });
  });

  group('L’app obre els enllaços', () {
    testWidgets('si l’enllaç obre l’app, comença pel pla', (tester) async {
      tester.binding.platformDispatcher.defaultRouteNameTestValue = '/s/$_code';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );

      await tester.pumpWidget(const MyApp(home: Text('inici')));
      await tester.pump();

      final screen = tester.widget<SharedPlanScreen>(
        find.byType(SharedPlanScreen),
      );
      expect(screen.code, _code);
      // Enrere torna a l’inici de l’app.
      expect(find.text('inici', skipOffstage: false), findsOneWidget);
    });

    testWidgets('amb l’app oberta, l’enllaç obre el pla al damunt', (
      tester,
    ) async {
      await tester.pumpWidget(const MyApp(home: Text('inici')));

      await tester.binding.handlePushRoute('/s/$_code');
      await tester.pump();
      await tester.pump();

      expect(find.byType(SharedPlanScreen), findsOneWidget);
    });
  });

  group('SharedPlanScreen', () {
    testWidgets('un sol esdeveniment obre directament la fitxa', (
      tester,
    ) async {
      await _pumpScreen(
        tester,
        _api((_) async => _plan([_event('e1', 'Concert')])),
      );
      await tester.pumpAndSettle();

      expect(find.text('fitxa e1'), findsOneWidget);
      expect(find.byType(SharedPlanScreen), findsNothing);
    });

    testWidgets('diversos: la llista, amb els finalitzats al final', (
      tester,
    ) async {
      await _pumpScreen(
        tester,
        _api(
          (_) async => _plan([
            _event('e3', 'Fira', past: true),
            {'id': 'e2', 'status': 'missing'},
            _event('e1', 'Concert'),
          ]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(strings.sharedPlanTitle), findsOneWidget);
      expect(find.text(strings.sharedPlanCount(2)), findsOneWidget);
      expect(find.text(strings.sharedPlanMissing(1)), findsOneWidget);
      final concert = tester.getTopLeft(find.text('Concert'));
      final fira = tester.getTopLeft(find.text('Fira'));
      expect(concert.dy, lessThan(fira.dy));

      await tester.tap(find.text('Fira'));
      await tester.pumpAndSettle();
      expect(find.text('fitxa e3'), findsOneWidget);
    });

    testWidgets('si cap esdeveniment existeix, ho diu', (tester) async {
      await _pumpScreen(
        tester,
        _api(
          (_) async => _plan([
            {'id': 'e2', 'status': 'missing'},
          ]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(strings.sharedPlanEmpty), findsOneWidget);
    });

    testWidgets('enllaç inexistent', (tester) async {
      await _pumpScreen(tester, _api((_) async => http.Response('{}', 404)));
      await tester.pumpAndSettle();

      expect(find.text(strings.sharedPlanNotFound), findsOneWidget);
      expect(find.text(strings.sharedPlanNotFoundBody), findsOneWidget);
    });

    testWidgets('sense connexió mostra la càrrega i permet tornar-hi', (
      tester,
    ) async {
      var calls = 0;
      final firstReply = Completer<http.Response>();
      await _pumpScreen(
        tester,
        _api((_) {
          calls++;
          if (calls == 1) return firstReply.future;
          return Future.value(
            _plan([_event('e1', 'Concert'), _event('e4', 'Teatre')]),
          );
        }),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      firstReply.completeError(http.ClientException('offline'));
      await tester.pumpAndSettle();
      expect(find.text(strings.sharedPlanError), findsOneWidget);

      await tester.tap(find.text(strings.favoritesRetry));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('Teatre'), findsOneWidget);
    });
  });
}

import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/check_in_api.dart';
import 'package:caliu/data/map_location.dart';
import 'package:caliu/data/user_data_sync.dart';
import 'package:caliu/widgets/check_in_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/check_in_fakes.dart';
import 'support/localized_test_app.dart';

// #434: once the check-in is done, the button shows it («Check-in fet», filled
// and with a tick), like «Hi aniré» when marked. The state is queried with
// `GET /events/{id}/check-in` when opening the detail and when the session
// changes.

const _button = ValueKey('check-in-button');

MapLocationService _location() => MapLocationService(
  isServiceEnabled: () async => true,
  checkPermission: () async => LocationPermission.whileInUse,
);

void main() {
  late List<http.Request> requests;
  late http.Response Function() respondPost;
  late Future<http.Response> Function() respondStatus;
  late CheckInSession session;
  late ValueNotifier<int> sessionVersion;

  http.Response status(bool checkedIn) => http.Response(
    jsonEncode({
      'eventId': 'event-1',
      'checkedIn': checkedIn,
      'checkedInAt': checkedIn ? '2026-12-15T18:05:00.000Z' : null,
    }),
    200,
  );

  List<String> methods() => requests.map((r) => r.method).toList();

  CheckInApi api() => CheckInApi(
    client: MockClient((request) async {
      requests.add(request);
      return request.method == 'GET' ? respondStatus() : respondPost();
    }),
    session: session,
  );

  Widget button({Locale? locale, bool? loadStatus = true}) => LocalizedTestApp(
    locale: locale ?? const Locale('ca'),
    home: Scaffold(
      body: CheckInButton(
        key: ValueKey(locale),
        eventId: 'event-1',
        api: api(),
        loadStatus: loadStatus,
        sessionChanges: sessionVersion,
        locationService: _location(),
        currentPosition: () async => checkInPosition(),
      ),
    ),
  );

  Future<void> pump(WidgetTester tester, {bool? loadStatus = true}) async {
    await tester.pumpWidget(button(loadStatus: loadStatus));
    await tester.pumpAndSettle();
  }

  bool done() =>
      find.byType(FilledButton).evaluate().isNotEmpty &&
      find.text('Check-in fet').evaluate().isNotEmpty;

  setUp(() {
    // The «Usar la meva ubicació» preference is read from SharedPreferences.
    SharedPreferences.setMockInitialValues({});
    requests = [];
    session = CheckInSession();
    sessionVersion = ValueNotifier(0);
    respondPost = () => http.Response(jsonEncode(checkInResponse()), 201);
    respondStatus = () async => status(false);
  });

  group('CheckInApi.fetchStatus', () {
    test('consulta GET /events/{id}/check-in amb el token', () async {
      respondStatus = () async => status(true);
      final result = await api().fetchStatus('event-1');
      expect(result.checkedIn, isTrue);
      expect(result.checkedInAt, DateTime.utc(2026, 12, 15, 18, 5));
      expect(requests.single.method, 'GET');
      expect(requests.single.url.path, '/events/event-1/check-in');
      expect(requests.single.headers['authorization'], 'Bearer jwt-test');
    });

    test('sense check-in, checkedInAt és null', () async {
      final result = await api().fetchStatus('event-1');
      expect(result.checkedIn, isFalse);
      expect(result.checkedInAt, isNull);
    });

    test('tradueix els errors', () async {
      for (final (response, failure) in [
        (http.Response('', 401), CheckInFailure.unauthorized),
        (http.Response('{"error":"x"}', 404), CheckInFailure.notFound),
        (http.Response('', 500), CheckInFailure.unknown),
        (http.Response('no és json', 200), CheckInFailure.invalidResponse),
        (
          http.Response('{"checkedIn":"sí"}', 200),
          CheckInFailure.invalidResponse,
        ),
      ]) {
        respondStatus = () async => response;
        await expectLater(
          api().fetchStatus('event-1'),
          throwsA(
            isA<CheckInException>().having(
              (e) => e.failure,
              'failure',
              failure,
            ),
          ),
        );
      }
      respondStatus = () async => throw http.ClientException('offline');
      await expectLater(
        api().fetchStatus('event-1'),
        throwsA(
          isA<CheckInException>().having(
            (e) => e.failure,
            'failure',
            CheckInFailure.network,
          ),
        ),
      );
    });

    test('sense sessió no fa cap petició', () async {
      session = CheckInSession(null);
      await expectLater(
        api().fetchStatus('event-1'),
        throwsA(isA<CheckInException>()),
      );
      expect(requests, isEmpty);
    });
  });

  testWidgets('si ja hi havia fet check-in, la fitxa ho mostra en obrir-se', (
    tester,
  ) async {
    respondStatus = () async => status(true);
    await pump(tester);

    expect(methods(), ['GET']);
    expect(done(), isTrue);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    // Tapping it again only reminds: no GPS or any other request.
    await tester.tap(find.byKey(_button));
    await tester.pump();
    expect(
      find.text('La teva assistència ja estava confirmada.'),
      findsOneWidget,
    );
    expect(methods(), ['GET']);
  });

  testWidgets('si no hi ha fet check-in, el botó és el de sempre', (
    tester,
  ) async {
    await pump(tester);

    expect(done(), isFalse);
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.text('Fer check-in'), findsOneWidget);
  });

  testWidgets('fet el check-in, passa a «Check-in fet»', (tester) async {
    await pump(tester);
    expect(done(), isFalse);

    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();

    expect(methods(), ['GET', 'POST']);
    expect(find.text('Assistència confirmada!'), findsOneWidget);
    expect(done(), isTrue);
  });

  testWidgets('si el servidor diu que ja estava fet, també ho mostra', (
    tester,
  ) async {
    respondPost = () =>
        http.Response(jsonEncode(checkInResponse(alreadyCheckedIn: true)), 200);
    await pump(tester);

    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();

    expect(done(), isTrue);
  });

  testWidgets('si el check-in falla, el botó no canvia', (tester) async {
    respondPost = () => http.Response(
      jsonEncode({'error': 'Massa lluny', 'code': 'CHECK_IN_TOO_FAR'}),
      422,
    );
    await pump(tester);

    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();

    expect(done(), isFalse);
    expect(find.byType(OutlinedButton), findsOneWidget);
  });

  testWidgets('sense sessió no es consulta l’estat', (tester) async {
    session = CheckInSession(null);
    await pump(tester);

    expect(requests, isEmpty);
    expect(done(), isFalse);
  });

  testWidgets('si la consulta falla (p. ex. 404), el botó funciona igual', (
    tester,
  ) async {
    respondStatus = () async => http.Response('{"error":"x"}', 404);
    await pump(tester);

    expect(done(), isFalse);
    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();
    expect(done(), isTrue);
  });

  testWidgets('sense demanar-ho (tests amb API falsa), no es consulta', (
    tester,
  ) async {
    await pump(tester, loadStatus: null);
    expect(requests, isEmpty);
  });

  testWidgets('iniciar sessió amb la fitxa oberta torna a consultar l’estat', (
    tester,
  ) async {
    session = CheckInSession(null);
    await pump(tester);
    expect(requests, isEmpty);

    // Login from the same detail (e.g. when tapping «Hi aniré»): the account
    // had already checked in.
    session.token = 'jwt-test';
    respondStatus = () async => status(true);
    sessionVersion.value++;
    await tester.pumpAndSettle();

    expect(methods(), ['GET']);
    expect(done(), isTrue);
  });

  testWidgets('tancar sessió torna a «Fer check-in» sense cap petició', (
    tester,
  ) async {
    respondStatus = () async => status(true);
    await pump(tester);
    expect(done(), isTrue);

    session.token = null;
    sessionVersion.value++;
    await tester.pumpAndSettle();

    expect(done(), isFalse);
    expect(methods(), ['GET']);
  });

  testWidgets('una resposta que arriba tard no pinta l’estat del compte '
      'anterior', (tester) async {
    final slow = Completer<http.Response>();
    respondStatus = () => slow.future;
    await pump(tester);

    // While it arrives, the session is closed.
    session.token = null;
    sessionVersion.value++;
    await tester.pumpAndSettle();
    slow.complete(status(true));
    await tester.pumpAndSettle();

    expect(done(), isFalse);
  });

  testWidgets('també en castellà i en anglès', (tester) async {
    respondStatus = () async => status(true);
    for (final (locale, label) in [
      (const Locale('es'), 'Check-in hecho'),
      (const Locale('en'), 'Checked in'),
    ]) {
      await tester.pumpWidget(button(locale: locale));
      await tester.pumpAndSettle();
      expect(find.text(label), findsOneWidget);
    }
  });

  test('UserDataSync avisa en iniciar i en tancar sessió', () async {
    final sync = UserDataSync();
    var changes = 0;
    sync.sessionVersion.addListener(() => changes++);

    await sync.load(); // opening the app is not a session change
    expect(changes, 0);
    await sync.reload(); // login or sign-up
    expect(changes, 1);
    sync.clear(); // logout
    expect(changes, 2);
  });
}

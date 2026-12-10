import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:caliu/activity_list.dart';
import 'package:caliu/attended_list.dart';
import 'package:caliu/calendar_screen.dart';
import 'package:caliu/data/activity_http_api.dart';
import 'package:caliu/data/calendar_api.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/data/favorites_http_api.dart';
import 'package:caliu/data/locale_controller.dart';
import 'package:caliu/data/recommendations_api.dart';
import 'package:caliu/favorites_list.dart';
import 'package:caliu/recommendations_screen.dart';
import 'package:caliu/widgets/home_recommendations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/calendar_mocks.dart';
import 'support/localized_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final locales = LocaleController.shared;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await locales.setLocale(const Locale('ca'));
  });
  tearDown(() async => locales.setLocale(null));

  const endpoints = [
    '/recommendations',
    '/users/me/calendar',
    '/users/me/favorites',
    '/users/me/activity',
    '/users/me/attended',
  ];
  for (final endpoint in endpoints) {
    for (final code in ['ca', 'es', 'en']) {
      testWidgets('$endpoint envia lang=$code', (tester) async {
        await locales.setLocale(Locale(code));
        await _checkApi(endpoint, code);
      });
    }
    testWidgets('$endpoint resol el mode sistema amb el criteri de la #378', (
      tester,
    ) async {
      await locales.setLocale(null);
      final deviceCode = PlatformDispatcher.instance.locale.languageCode;
      final expected = const {'ca', 'es', 'en'}.contains(deviceCode)
          ? deviceCode
          : 'ca';
      await _checkApi(endpoint, expected);
    });
  }

  for (final view in [
    'preferits',
    'inici',
    'recomanacions',
    'calendari',
    'activitat',
    'historial',
  ]) {
    testWidgets('$view torna a demanar i mostrar dades en canviar idioma', (
      tester,
    ) async {
      final requests = <Uri>[];
      final client = MockClient((request) async {
        requests.add(request.url);
        return _response(request);
      });
      addTearDown(client.close);
      final session = CalendarTestSession();
      final favorites = FavoritesController(
        HttpFavoritesApi(
          FavoritesHttpClient(
            client: client,
            session: session,
            baseUrl: 'http://api.test',
          ),
        ),
      );
      addTearDown(favorites.dispose);
      final recommendations = RecommendationsApi(
        client: client,
        baseUrl: 'http://api.test',
      );
      final calendar = CalendarApi(
        client: client,
        session: session,
        baseUrl: 'http://api.test',
      );
      final now = DateTime.utc(2026, 12, 4, 12);
      final Widget screen = switch (view) {
        'preferits' => Scaffold(
          body: FavoritesList(favorites: favorites, now: now),
        ),
        'inici' => Scaffold(
          body: HomeRecommendations(
            api: recommendations,
            session: session,
            favorites: favorites,
            locate: () async => null,
            onSeeAll: () {},
            now: now,
          ),
        ),
        'recomanacions' => RecommendationsScreen(
          api: recommendations,
          session: session,
          favorites: favorites,
          locate: () async => null,
        ),
        'activitat' ||
        'historial' => Scaffold(body: _attendanceScreen(view, client, now)),
        _ => CalendarScreen(api: calendar, now: now),
      };
      await tester.pumpWidget(LocalizedTestApp(home: screen));
      await tester.pumpAndSettle();
      expect(requests, hasLength(1));
      expect(requests.single.queryParameters['lang'], 'ca');
      expect(find.text('Activitat ca'), findsOneWidget);

      await locales.setLocale(const Locale('en'));
      await tester.pumpAndSettle();
      expect(requests, hasLength(2));
      expect(requests.last.queryParameters['lang'], 'en');
      expect(find.text('Activitat en'), findsOneWidget);
      expect(find.text('Activitat ca'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await locales.setLocale(const Locale('es'));
      await tester.pumpAndSettle();
      expect(
        requests,
        hasLength(2),
        reason: 'dispose ha de retirar el listener',
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final view in ['activitat', 'historial']) {
    for (final staleError in [false, true]) {
      testWidgets('$view ignora la resposta antiga (error=$staleError)', (
        tester,
      ) async {
        final old = Completer<http.Response>();
        final requests = <Uri>[];
        final client = MockClient((request) async {
          requests.add(request.url);
          if (request.url.queryParameters['lang'] == 'ca') return old.future;
          return _response(request);
        });
        addTearDown(client.close);
        await tester.pumpWidget(
          LocalizedTestApp(
            home: Scaffold(
              body: _attendanceScreen(
                view,
                client,
                DateTime.utc(2026, 12, 4, 12),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(requests, hasLength(1));
        await locales.setLocale(const Locale('en'));
        await tester.pumpAndSettle();
        expect(requests, hasLength(2));
        expect(find.text('Activitat en'), findsOneWidget);
        old.complete(
          staleError
              ? http.Response('', 503)
              : _response(http.Request('GET', requests.first)),
        );
        await tester.pumpAndSettle();
        expect(find.text('Activitat en'), findsOneWidget);
        expect(find.text('Activitat ca'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }
}

Future<void> _checkApi(String endpoint, String expected) async {
  late http.Request seen;
  final client = MockClient((request) async {
    seen = request;
    return _response(request);
  });
  try {
    final session = CalendarTestSession();
    switch (endpoint) {
      case '/recommendations':
        await RecommendationsApi(
          client: client,
          baseUrl: 'http://api.test',
        ).fetchRecommendations(
          token: 'test-token',
          lat: 41.38,
          lng: 2.17,
          page: 2,
          limit: 10,
        );
      case '/users/me/calendar':
        await CalendarApi(
          client: client,
          session: session,
          baseUrl: 'http://api.test',
        ).fetchEvents(from: DateTime(2026, 12), to: DateTime(2027, 1));
      case '/users/me/activity':
        await HttpActivityApi(
          AttendanceHttpClient(
            client: client,
            session: session,
            baseUrl: 'http://api.test',
          ),
        ).fetchActivity();
      case '/users/me/attended':
        await HttpAttendedApi(
          AttendanceHttpClient(
            client: client,
            session: session,
            baseUrl: 'http://api.test',
          ),
        ).fetchAttended();
      case '/users/me/favorites':
        await FavoritesHttpClient(
          client: client,
          session: session,
          baseUrl: 'http://api.test',
        ).fetchFavorites();
    }
  } finally {
    client.close();
  }
  expect(seen.method, 'GET');
  expect(seen.url.path, endpoint);
  expect(seen.url.queryParameters['lang'], expected);
  expect(seen.headers['authorization'], 'Bearer test-token');
  if (endpoint == '/users/me/calendar') {
    expect(seen.url.queryParameters['from'], '2026-12-01');
    expect(seen.url.queryParameters['to'], '2027-01-01');
  }
  if (endpoint == '/recommendations') {
    expect(seen.url.queryParameters['lat'], '41.3800');
    expect(seen.url.queryParameters['lng'], '2.1700');
    expect(seen.url.queryParameters['page'], '2');
    expect(seen.url.queryParameters['limit'], '10');
  }
}

Widget _attendanceScreen(String view, http.Client client, DateTime now) {
  final attendance = AttendanceHttpClient(
    client: client,
    session: CalendarTestSession(),
    baseUrl: 'http://api.test',
  );
  return view == 'activitat'
      ? ActivityList(api: HttpActivityApi(attendance), now: now)
      : AttendedList(api: HttpAttendedApi(attendance), now: now);
}

http.Response _response(http.Request request) {
  final event = {
    'id': 'event',
    '_id': 'event',
    'title': 'Activitat ${request.url.queryParameters['lang']}',
    'startDate': '2026-12-04T18:00:00Z',
    'endDate': '2026-12-04T20:00:00Z',
  };
  return http.Response(
    jsonEncode({
      'items': [
        request.url.path == '/users/me/activity'
            ? {
                'id': 'attendance',
                'event': event,
                'attendedAt': '2026-12-04T19:00:00Z',
              }
            : event,
      ],
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

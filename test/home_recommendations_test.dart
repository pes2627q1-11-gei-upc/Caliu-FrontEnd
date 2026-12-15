import 'support/localized_test_app.dart';

import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/data/recommendations_api.dart';
import 'package:caliu/search_screen.dart';
import 'package:caliu/theme/caliu_colors.dart';
import 'package:caliu/widgets/home_recommendations.dart';
import 'package:caliu/widgets/recommendation_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/favorites_mocks.dart';

class _Session implements AuthSessionStore {
  _Session([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

Map<String, Object?> _event(String id, String title) => {
  'id': id,
  'title': title,
  'venue': 'Can Casacuberta',
  'municipality': 'Badalona',
  'categories': ['Música'],
  'startDate': '2026-12-04T17:30:00.000Z',
};

List<Map<String, Object?>> _events(int count) => [
  for (var i = 1; i <= count; i++) _event('evt-$i', 'Activitat $i'),
];

http.Response _page(List<Map<String, Object?>> items) => http.Response(
  jsonEncode({'items': items, 'page': 1, 'limit': 40, 'total': items.length}),
  200,
);

RecommendationsApi _api(Future<http.Response> Function(http.Request) handler) =>
    RecommendationsApi(client: MockClient(handler), baseUrl: 'http://api.test');

Future<FavoritesController> _favorites([List<Event> seed = const []]) async {
  final controller = FavoritesController(
    MockFavoritesApi(seed: seed, latency: Duration.zero),
  );
  await controller.load();
  return controller;
}

Future<void> _pumpHome(
  WidgetTester tester, {
  required RecommendationsApi api,
  required FavoritesController favorites,
  AuthSessionStore? session,
  VoidCallback? onSeeAll,
  bool isActive = true,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: Scaffold(
        body: ListView(
          children: [
            HomeRecommendations(
              api: api,
              session: session ?? _Session('tok'),
              favorites: favorites,
              locate: () async => null,
              refreshDelay: Duration.zero,
              isActive: isActive,
              onSeeAll: onSeeAll ?? () {},
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder get _carousel => find.descendant(
  of: find.byKey(HomeRecommendations.listKey),
  matching: find.byType(Scrollable),
);

void main() {
  group('HomeRecommendations', () {
    testWidgets('mostra 6 recomanacions i acaba amb «Veure totes»', (
      tester,
    ) async {
      late http.Request seen;
      var seeAll = 0;
      await _pumpHome(
        tester,
        api: _api((request) async {
          seen = request;
          return _page(_events(10));
        }),
        favorites: await _favorites(),
        onSeeAll: () => seeAll++,
      );

      expect(seen.headers['Authorization'], 'Bearer tok');
      expect(find.text('Recomanacions'), findsOneWidget);
      expect(find.text('Activitat 1'), findsOneWidget);
      expect(find.byType(RecommendationCard), findsWidgets);

      await tester.scrollUntilVisible(
        find.byKey(HomeRecommendations.seeAllCardKey),
        300,
        scrollable: _carousel,
      );
      expect(
        find.byKey(const ValueKey('home-recommendation-evt-6')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('home-recommendation-evt-7')),
        findsNothing,
      );

      await tester.tap(find.byKey(HomeRecommendations.seeAllCardKey));
      await tester.tap(find.byKey(HomeRecommendations.seeAllKey));
      expect(seeAll, 2);
    });

    testWidgets('sense recomanacions la secció no apareix', (tester) async {
      await _pumpHome(
        tester,
        api: _api((_) async => _page([])),
        favorites: await _favorites(),
      );

      expect(find.text('Recomanacions'), findsNothing);
      expect(find.byKey(HomeRecommendations.listKey), findsNothing);
    });

    testWidgets('sense sessió no demana res ni mostra la secció', (
      tester,
    ) async {
      var calls = 0;
      await _pumpHome(
        tester,
        api: _api((_) async {
          calls++;
          return _page(_events(3));
        }),
        favorites: await _favorites(),
        session: _Session(),
      );

      expect(calls, 0);
      expect(find.text('Recomanacions'), findsNothing);
    });

    testWidgets('si falla la petició la secció no apareix', (tester) async {
      await _pumpHome(
        tester,
        api: _api((_) async => http.Response('{}', 500)),
        favorites: await _favorites(),
      );

      expect(find.text('Recomanacions'), findsNothing);
    });

    testWidgets('no mostra els preferits i s\'amaga si eren els únics', (
      tester,
    ) async {
      final favorite = Event.fromJson(_event('evt-1', 'Activitat 1'));
      await _pumpHome(
        tester,
        api: _api((_) async => _page(_events(2))),
        favorites: await _favorites([favorite]),
      );
      expect(find.text('Activitat 1'), findsNothing);
      expect(find.text('Activitat 2'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('home-recommendation-evt-2')),
          matching: find.byTooltip('Afegir a preferits'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Recomanacions'), findsNothing);
    });
  });

  group('HomeRecommendations amb canvi de sessió', () {
    String bearer(http.Request request) =>
        request.headers['Authorization'] ?? '';

    testWidgets('A → B amb error de càrrega no mostra les recomanacions d\'A', (
      tester,
    ) async {
      final session = _Session('A');
      final api = _api((request) async {
        if (bearer(request) == 'Bearer A') {
          return _page([_event('a-1', 'Recomanació d\'A')]);
        }
        return http.Response('{}', 500);
      });
      final favorites = await _favorites();
      await _pumpHome(tester, api: api, favorites: favorites, session: session);
      expect(find.text('Recomanació d\'A'), findsOneWidget);

      // Leaves Home, signs out with A and signs in with B.
      await _pumpHome(
        tester,
        api: api,
        favorites: favorites,
        session: session,
        isActive: false,
      );
      session.token = 'B';
      await _pumpHome(tester, api: api, favorites: favorites, session: session);

      expect(find.text('Recomanació d\'A'), findsNothing);
      expect(find.text('Recomanacions'), findsNothing);
    });

    testWidgets('descarta la resposta pendent si la sessió ha canviat', (
      tester,
    ) async {
      final session = _Session('A');
      final pendingA = Completer<http.Response>();
      final api = _api((request) {
        if (bearer(request) == 'Bearer A') return pendingA.future;
        return Future.value(_page([_event('b-1', 'Recomanació de B')]));
      });
      await _pumpHome(
        tester,
        api: api,
        favorites: await _favorites(),
        session: session,
      );

      // While A's request is in progress, the session switches to B.
      session.token = 'B';
      pendingA.complete(_page([_event('a-1', 'Recomanació d\'A')]));
      await tester.pumpAndSettle();

      expect(find.text('Recomanació d\'A'), findsNothing);
    });

    testWidgets('amb una nova càrrega de B, la resposta tardana d\'A no la '
        'trepitja', (tester) async {
      final session = _Session('A');
      final pendingA = Completer<http.Response>();
      final api = _api((request) {
        if (bearer(request) == 'Bearer A') return pendingA.future;
        return Future.value(_page([_event('b-1', 'Recomanació de B')]));
      });
      final favorites = await _favorites();
      await _pumpHome(tester, api: api, favorites: favorites, session: session);

      await _pumpHome(
        tester,
        api: api,
        favorites: favorites,
        session: session,
        isActive: false,
      );
      session.token = 'B';
      await _pumpHome(tester, api: api, favorites: favorites, session: session);
      expect(find.text('Recomanació de B'), findsOneWidget);

      pendingA.complete(_page([_event('a-1', 'Recomanació d\'A')]));
      await tester.pumpAndSettle();
      expect(find.text('Recomanació d\'A'), findsNothing);
      expect(find.text('Recomanació de B'), findsOneWidget);
    });

    testWidgets('si els preferits no canvien, no es torna a demanar', (
      tester,
    ) async {
      var calls = 0;
      final favorites = await _favorites();
      await _pumpHome(
        tester,
        api: _api((_) async {
          calls++;
          return _page(_events(3));
        }),
        favorites: favorites,
      );
      expect(calls, 1);

      // Reloading the same favorites notifies, but there are no changes.
      await favorites.load();
      await tester.pumpAndSettle();
      expect(calls, 1);
    });
  });

  group('RecommendationCard', () {
    test('línia de detalls: quan · on · distància', () {
      final event = Event.fromJson({
        ..._event('evt-1', 'Vinils al capvespre'),
        'distanceMeters': 3200,
      });
      final line = RecommendationCard.detailsLine(
        event,
        DateTime(2026, 11, 25),
      );
      expect(line, contains('Can Casacuberta, Badalona'));
      expect(line, endsWith('3,2 km'));
    });
  });

  group('SearchScreen amb capçalera d\'Inici', () {
    EventsApi eventsApi({void Function(http.Request)? onRequest}) => EventsApi(
      client: MockClient((request) async {
        onRequest?.call(request);
        if (request.url.path.endsWith('/categories')) {
          return http.Response(jsonEncode({'categories': <String>[]}), 200);
        }
        return http.Response(
          jsonEncode({
            'items': [_event('r-1', 'Resultat')],
            'total': 1,
            'page': 1,
            'limit': 40,
          }),
          200,
        );
      }),
    );

    for (final entry in {
      'ca': ['Cerca esdeveniments, llocs', 'Obrir el perfil'],
      'es': ['Busca eventos, lugares', 'Abrir el perfil'],
      'en': ['Search events, places', 'Open profile'],
    }.entries) {
      testWidgets('capçalera d\'Inici accessible en ${entry.key}', (
        tester,
      ) async {
        // Simulates a phone with a status bar: the background covers it and the
        // content stays inside the safe area provided by AppBar.
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 24);
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        try {
          var profileOpened = false;
          await tester.pumpWidget(
            LocalizedTestApp(
              locale: Locale(entry.key),
              home: SearchScreen(
                api: eventsApi(),
                onOpenProfile: () => profileOpened = true,
                homeHeader: const Text('CAPÇALERA'),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Caliu'), findsOneWidget);
          expect(
            find.image(const AssetImage('assets/logo-mark.png')),
            findsOneWidget,
          );
          expect(find.byType(SearchBar), findsOneWidget);
          expect(find.text(entry.value[0]), findsOneWidget);
          final profile = find.byTooltip(entry.value[1]);
          expect(profile, findsOneWidget);
          expect(
            tester.getSemantics(profile),
            matchesSemantics(
              tooltip: entry.value[1],
              isButton: true,
              hasEnabledState: true,
              isEnabled: true,
              isFocusable: true,
              hasTapAction: true,
              hasFocusAction: true,
            ),
          );
          expect(tester.getSize(profile), const Size(48, 48));
          expect(tester.getTopLeft(find.text('Caliu')).dy, greaterThan(24));
          expect(tester.getTopLeft(find.byType(AppBar)).dy, 0);
          final appBar = tester.widget<AppBar>(find.byType(AppBar));
          expect(appBar.backgroundColor, CaliuColors.maroonDeep);
          expect(
            appBar.systemOverlayStyle?.statusBarIconBrightness,
            Brightness.light,
          );
          expect(
            appBar.systemOverlayStyle?.statusBarBrightness,
            Brightness.dark,
          );
          expect(tester.takeException(), isNull);

          await tester.tap(profile);
          expect(profileOpened, isTrue);
        } finally {
          semantics.dispose();
        }
      });
    }

    testWidgets('s\'amaga en cercar i torna en esborrar la cerca', (
      tester,
    ) async {
      final queries = <String?>[];
      await tester.pumpWidget(
        LocalizedTestApp(
          home: SearchScreen(
            api: eventsApi(
              onRequest: (request) {
                if (!request.url.path.endsWith('/categories')) {
                  queries.add(request.url.queryParameters['q']);
                }
              },
            ),
            homeHeader: const Text('CAPÇALERA'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('CAPÇALERA'), findsOneWidget);
      expect(find.text('Resultat'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'teatre');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('CAPÇALERA'), findsNothing);
      expect(find.text('Resultat'), findsOneWidget);
      expect(queries.last, 'teatre');

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();
      expect(find.text('CAPÇALERA'), findsOneWidget);
      expect(queries.last, isNull);
    });

    testWidgets('un filtre de data també l\'amaga', (tester) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: SearchScreen(
            api: eventsApi(),
            homeHeader: const Text('CAPÇALERA'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ChoiceChip).first);
      await tester.pumpAndSettle();
      expect(find.text('CAPÇALERA'), findsNothing);
    });

    testWidgets('sense capçalera (cerca des del mapa) no hi ha res extra', (
      tester,
    ) async {
      await tester.pumpWidget(
        LocalizedTestApp(home: SearchScreen(api: eventsApi())),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('search-home-body')), findsNothing);
      expect(find.text('Caliu'), findsNothing);
      expect(find.byKey(const ValueKey('home-profile-button')), findsNothing);
      expect(find.text('Cerca esdeveniments, llocs…'), findsOneWidget);
      expect(find.text('Resultat'), findsOneWidget);
    });
  });
}

import 'support/localized_message.dart';
import 'support/localized_test_app.dart';

import 'dart:convert';

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/favorites_api.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/data/users_api.dart';
import 'package:caliu/data/users_http_api.dart';
import 'package:caliu/profile_screen.dart';
import 'package:caliu/public_profile_screen.dart';
import 'package:caliu/user_search_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _me = PublicUser(id: 'me', username: 'jo');
const _anna = PublicUser(id: 'u1', username: 'anna_teatre');
const _mariAnna = PublicUser(id: 'u2', username: 'MariAnna');
const _pere = PublicUser(id: 'u3', username: 'pere.anna');
const _pau = PublicUser(id: 'u4', username: 'pau.fires');

const _debounce = Duration(milliseconds: 400);

MockUsersApi _mock({AuthSessionStore? session}) => MockUsersApi(
  seed: const [_me, _anna, _mariAnna, _pere, _pau],
  follows: const {},
  latency: Duration.zero,
  currentUserId: 'me',
  session: session,
);

Iterable<String> _names(UserSearchPage page) =>
    page.items.map((u) => u.username);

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

/// Envolta [MockUsersApi] per comptar les cerques i fer-ne fallar alguna.
class _RecordingApi implements UsersApi {
  _RecordingApi([MockUsersApi? inner]) : _inner = inner ?? _mock();

  final MockUsersApi _inner;

  /// Text i pàgina de cada cerca feta.
  final List<(String, int)> searches = [];

  /// Error que llançarà la propera cerca.
  UsersApiException? failNext;

  /// Pàgina que fallarà (una vegada).
  int? failOnPage;

  @override
  Future<UserSearchPage> searchUsers(
    String query, {
    int page = 1,
    int limit = userSearchPageSize,
  }) async {
    searches.add((query, page));
    final error = failNext;
    if (error != null) {
      failNext = null;
      throw error;
    }
    if (failOnPage == page) {
      failOnPage = null;
      throw const UsersApiException('i18n.publicNetworkError');
    }
    return _inner.searchUsers(query, page: page, limit: limit);
  }

  @override
  Future<PublicUser> fetchPublicProfile(String username) =>
      _inner.fetchPublicProfile(username);

  @override
  Future<void> follow(String userId) => _inner.follow(userId);

  @override
  Future<void> unfollow(String userId) => _inner.unfollow(userId);

  @override
  Future<List<PublicUser>> fetchFollowers(String userId) =>
      _inner.fetchFollowers(userId);

  @override
  Future<List<PublicUser>> fetchFollowing(String userId) =>
      _inner.fetchFollowing(userId);

  @override
  Future<String> fetchOwnUserId() => _inner.fetchOwnUserId();

  @override
  Future<List<Event>> fetchUserFavorites(String userId) =>
      _inner.fetchUserFavorites(userId);
}

Future<void> _pumpTab(
  WidgetTester tester,
  UsersApi api, {
  bool signedIn = true,
  VoidCallback? onSignIn,
  int pageSize = userSearchPageSize,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: Scaffold(
        body: UserSearchTab(
          api: api,
          signedIn: signedIn,
          onSignIn: onSignIn,
          debounce: _debounce,
          pageSize: pageSize,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _field = find.byKey(const Key('user-search-field'));

/// Escriu [text] i espera el retard i la resposta.
Future<void> _search(WidgetTester tester, String text) async {
  await tester.enterText(_field, text);
  await tester.pump(_debounce);
  await tester.pumpAndSettle();
}

void main() {
  group('isSearchableUserQuery', () {
    test('accepta de 2 a 30 caràcters vàlids en un username', () {
      expect(isSearchableUserQuery('an'), isTrue);
      expect(isSearchableUserQuery('pere.anna'), isTrue);
      expect(isSearchableUserQuery('Núria_42'), isTrue);
      expect(isSearchableUserQuery('a'), isFalse);
      expect(isSearchableUserQuery('an na'), isFalse);
      expect(isSearchableUserQuery('anna!'), isFalse);
      expect(isSearchableUserQuery('a' * 31), isFalse);
    });
  });

  group('MockUsersApi.searchUsers', () {
    test('coincidència parcial, sense majúscules i en ordre', () async {
      final page = await _mock().searchUsers('ANNA');
      expect(_names(page), ['anna_teatre', 'MariAnna', 'pere.anna']);
      expect(page.total, 3);
      expect(page.hasMore, isFalse);
    });

    test('no inclou mai l\'usuari que cerca', () async {
      final page = await _mock().searchUsers('jo');
      expect(page.items, isEmpty);
    });

    test('pagina els resultats', () async {
      final api = _mock();
      final first = await api.searchUsers('anna', limit: 2);
      expect(_names(first), ['anna_teatre', 'MariAnna']);
      expect(first.hasMore, isTrue);
      final second = await api.searchUsers('anna', page: 2, limit: 2);
      expect(_names(second), ['pere.anna']);
      expect(second.hasMore, isFalse);
    });

    test('sense sessió rebutja la cerca', () async {
      final api = _mock(session: _MemorySession(null));
      await expectLater(
        api.searchUsers('anna'),
        throwsA(
          isA<UsersApiException>().having((e) => e.statusCode, 'status', 401),
        ),
      );
    });
  });

  group('HttpUsersApi.searchUsers', () {
    const baseUrl = 'http://127.0.0.1:3000';

    (HttpUsersApi, List<http.Request>) api(
      http.Response Function(http.Request request) handler, {
      AuthSessionStore? session,
    }) {
      final requests = <http.Request>[];
      final client = HttpUsersApi(
        client: MockClient((request) async {
          requests.add(request);
          return handler(request);
        }),
        baseUrl: baseUrl,
        session: session ?? _MemorySession(),
      );
      return (client, requests);
    }

    test('crida GET /users/search amb el JWT i llegeix la pàgina', () async {
      final (client, requests) = api(
        (_) => http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'u2',
                'username': 'MariAnna',
                'avatarUrl': '/users/u2/avatar/3f2a',
              },
              {'id': 'u3', 'username': 'pere.anna', 'avatarUrl': null},
            ],
            'page': 2,
            'limit': 2,
            'total': 5,
          }),
          200,
        ),
      );

      final page = await client.searchUsers(' anna ', page: 2, limit: 2);

      final request = requests.single;
      expect(request.method, 'GET');
      expect(request.url.path, '/users/search');
      expect(request.url.queryParameters, {
        'q': 'anna',
        'page': '2',
        'limit': '2',
      });
      expect(request.headers['authorization'], 'Bearer jwt-prova');
      expect(_names(page), ['MariAnna', 'pere.anna']);
      expect(page.items.first.avatarUrl, '$baseUrl/users/u2/avatar/3f2a');
      expect(page.items.last.avatarUrl, isNull);
      expect(page.total, 5);
      expect(page.hasMore, isTrue);
    });

    test('un text invàlid (400) és una cerca sense resultats', () async {
      final (client, _) = api((_) => http.Response('{"error":"q"}', 400));
      final page = await client.searchUsers('anna');
      expect(page.items, isEmpty);
      expect(page.total, 0);
    });

    test('401: cal iniciar sessió', () async {
      final (client, _) = api((_) => http.Response('{}', 401));
      await expectLater(
        client.searchUsers('anna'),
        throwsA(
          isA<UsersApiException>()
              .having((e) => e.statusCode, 'status', 401)
              .having(
                (e) => displayedMessage(e.message),
                'message',
                'Cal iniciar sessió per cercar usuaris',
              ),
        ),
      );
    });

    test('sense token no fa cap petició', () async {
      final (client, requests) = api(
        (_) => http.Response('{}', 200),
        session: _MemorySession(null),
      );
      await expectLater(
        client.searchUsers('anna'),
        throwsA(
          isA<UsersApiException>().having((e) => e.statusCode, 'status', 401),
        ),
      );
      expect(requests, isEmpty);
    });

    test('error del servidor i format inesperat', () async {
      final (failing, _) = api((_) => http.Response('{}', 500));
      await expectLater(
        failing.searchUsers('anna'),
        throwsA(
          isA<UsersApiException>().having((e) => e.statusCode, 'status', 500),
        ),
      );
      final (malformed, _) = api((_) => http.Response('{"items":3}', 200));
      await expectLater(
        malformed.searchUsers('anna'),
        throwsA(
          isA<UsersApiException>().having(
            (e) => displayedMessage(e.message),
            'message',
            'La resposta de la cerca no té el format esperat.',
          ),
        ),
      );
    });
  });

  group('UserSearchTab', () {
    testWidgets('estat inicial sense cap cerca', (tester) async {
      final api = _RecordingApi();
      await _pumpTab(tester, api);

      expect(find.text('Troba altres usuaris'), findsOneWidget);
      expect(api.searches, isEmpty);
    });

    testWidgets('espera que es deixi d\'escriure abans de cercar', (
      tester,
    ) async {
      final api = _RecordingApi();
      await _pumpTab(tester, api);

      await tester.enterText(_field, 'a');
      await tester.pump(_debounce);
      expect(find.text('Escriu almenys 2 caràcters'), findsOneWidget);
      expect(api.searches, isEmpty);

      for (final text in ['an', 'ann', 'anna']) {
        await tester.enterText(_field, text);
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(api.searches, isEmpty);

      await tester.pump(_debounce);
      await tester.pumpAndSettle();
      expect(api.searches, [('anna', 1)]);
      expect(find.text('anna_teatre'), findsOneWidget);
      expect(find.text('MariAnna'), findsOneWidget);
      expect(find.text('pere.anna'), findsOneWidget);
      expect(find.text('pau.fires'), findsNothing);
      expect(find.text('jo'), findsNothing);
    });

    testWidgets('Enter cerca sense esperar', (tester) async {
      final api = _RecordingApi();
      await _pumpTab(tester, api);

      await tester.enterText(_field, 'pau');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(api.searches, [('pau', 1)]);
      expect(find.text('pau.fires'), findsOneWidget);

      // Ja no queda cap cerca pendent del retard.
      await tester.pump(_debounce);
      expect(api.searches, hasLength(1));
    });

    testWidgets('sense coincidències mostra l\'estat buit', (tester) async {
      await _pumpTab(tester, _RecordingApi());
      await _search(tester, 'zzz');
      expect(find.text('No s\'ha trobat cap usuari'), findsOneWidget);
    });

    testWidgets('caràcters que cap username té: buit sense petició', (
      tester,
    ) async {
      final api = _RecordingApi();
      await _pumpTab(tester, api);
      await _search(tester, 'an na');
      expect(find.text('No s\'ha trobat cap usuari'), findsOneWidget);
      expect(api.searches, isEmpty);
    });

    testWidgets('error de xarxa amb opció de tornar a provar', (tester) async {
      final api = _RecordingApi()
        ..failNext = const UsersApiException('i18n.publicNetworkError');
      await _pumpTab(tester, api);

      await _search(tester, 'anna');
      expect(find.text('No s\'ha pogut fer la cerca'), findsOneWidget);
      expect(
        find.text(displayedMessage('i18n.publicNetworkError')!),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('user-search-retry')));
      await tester.pumpAndSettle();
      expect(find.text('MariAnna'), findsOneWidget);
      expect(api.searches, [('anna', 1), ('anna', 1)]);
    });

    testWidgets('sessió caducada (401): convida a iniciar sessió', (
      tester,
    ) async {
      var signIns = 0;
      final api = _RecordingApi(_mock(session: _MemorySession(null)));
      await _pumpTab(tester, api, onSignIn: () => signIns++);

      await _search(tester, 'anna');
      expect(
        find.text('Cal iniciar sessió per cercar usuaris'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('user-search-sign-in')));
      expect(signIns, 1);
    });

    testWidgets('401 del servidor real: es veu el text, no el codi', (
      tester,
    ) async {
      final api = HttpUsersApi(
        client: MockClient((_) async => http.Response('{}', 401)),
        baseUrl: 'http://127.0.0.1:3000',
        session: _MemorySession(),
      );
      await _pumpTab(tester, api, onSignIn: () {});

      await _search(tester, 'anna');
      expect(
        find.text('Cal iniciar sessió per cercar usuaris'),
        findsOneWidget,
      );
      expect(find.textContaining('i18n.'), findsNothing);
      expect(find.byKey(const Key('user-search-sign-in')), findsOneWidget);
    });

    testWidgets('sense sessió no mostra el cercador', (tester) async {
      var signIns = 0;
      await _pumpTab(
        tester,
        _RecordingApi(),
        signedIn: false,
        onSignIn: () => signIns++,
      );

      expect(_field, findsNothing);
      expect(find.text('Inicia sessió per cercar usuaris'), findsOneWidget);
      await tester.tap(find.byKey(const Key('user-search-sign-in')));
      expect(signIns, 1);
    });

    testWidgets('carrega la pàgina següent en arribar al final', (
      tester,
    ) async {
      final api = _RecordingApi();
      await _pumpTab(tester, api, pageSize: 2);

      await _search(tester, 'anna');
      expect(api.searches, [('anna', 1), ('anna', 2)]);
      expect(find.byType(ListTile), findsNWidgets(3));
    });

    testWidgets('si falla la pàgina següent, es pot tornar a provar', (
      tester,
    ) async {
      final api = _RecordingApi()..failOnPage = 2;
      await _pumpTab(tester, api, pageSize: 2);

      await _search(tester, 'anna');
      expect(find.byType(ListTile), findsNWidgets(2));
      expect(
        find.text('No s\'han pogut carregar més resultats'),
        findsOneWidget,
      );

      await tester.tap(find.text('Tornar a provar'));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNWidgets(3));
      expect(find.text('pere.anna'), findsOneWidget);
    });

    testWidgets('esborrar la cerca torna a l\'estat inicial', (tester) async {
      await _pumpTab(tester, _RecordingApi());
      await _search(tester, 'anna');
      expect(find.text('MariAnna'), findsOneWidget);

      await tester.tap(find.byKey(const Key('user-search-clear')));
      await tester.pumpAndSettle();
      expect(find.text('MariAnna'), findsNothing);
      expect(find.text('Troba altres usuaris'), findsOneWidget);
    });

    testWidgets('tocar un resultat obre el perfil públic per seguir-lo', (
      tester,
    ) async {
      final api = _RecordingApi();
      await _pumpTab(tester, api);
      await _search(tester, 'anna');

      await tester.tap(find.text('MariAnna'));
      await tester.pumpAndSettle();

      expect(find.byType(PublicProfileScreen), findsOneWidget);
      expect(find.text('@MariAnna'), findsWidgets);

      await tester.tap(find.byKey(const Key('follow-button')));
      await tester.pumpAndSettle();
      final profile = await api.fetchPublicProfile('MariAnna');
      expect(profile.isFollowing, isTrue);
    });
  });

  testWidgets('el perfil té la pestanya Social amb el cercador', (
    tester,
  ) async {
    final authApi = AuthApi(
      client: MockClient((request) async {
        if (request.url.path == '/users/me') {
          return http.Response(
            '{"id":"me","username":"jo","email":"jo@example.cat",'
            '"preferences":[]}',
            200,
          );
        }
        throw StateError('Crida inesperada: ${request.url}');
      }),
      baseUrl: 'http://localhost:3000',
    );
    final eventsApi = EventsApi(
      client: MockClient(
        (_) async => http.Response('{"status":"ok","service":"test"}', 200),
      ),
      baseUrl: 'http://localhost:3000',
    );

    await tester.pumpWidget(
      LocalizedTestApp(
        home: ProfileScreen(
          authApi: authApi,
          authSession: _MemorySession(),
          eventsApi: eventsApi,
          favorites: FavoritesController(
            MockFavoritesApi(seed: const [], latency: Duration.zero),
          ),
          usersApi: _mock(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-social-tab')));
    await tester.pumpAndSettle();
    expect(find.byType(UserSearchTab), findsOneWidget);

    await tester.enterText(_field, 'pere');
    await tester.pump(_debounce);
    await tester.pumpAndSettle();
    expect(find.text('pere.anna'), findsOneWidget);
  });
}

import 'support/localized_test_app.dart';

import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/users_api.dart';
import 'package:caliu/data/users_http_api.dart';
import 'package:caliu/follow_lists_screen.dart';
import 'package:caliu/public_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _me = PublicUser(id: 'me', username: 'jo');
const _laia = PublicUser(id: 'u1', username: 'laia_museus');
const _pau = PublicUser(id: 'u2', username: 'pau.fires');
const _marta = PublicUser(id: 'u3', username: 'marta_concerts');

/// jo → laia; laia → jo, pau; pau → laia. Ningú segueix marta.
MockUsersApi _mock() => MockUsersApi(
  seed: const [_me, _laia, _pau, _marta],
  follows: const {
    'me': {'u1'},
    'u1': {'me', 'u2'},
    'u2': {'u1'},
  },
  latency: Duration.zero,
  currentUserId: 'me',
);

class _MemorySession implements AuthSessionStore {
  @override
  Future<String?> readToken() async => 'jwt-prova';

  @override
  Future<void> saveToken(String value) async {}

  @override
  Future<void> clear() async {}
}

/// Els recomptes de seguidors es calculen abans d'esperar [gate]: simula una
/// resposta lenta que arriba amb dades d'abans de seguir.
class _SlowCountsApi implements UsersApi {
  _SlowCountsApi(this._inner);

  final MockUsersApi _inner;
  Completer<void>? gate;

  @override
  Future<List<PublicUser>> fetchFollowers(String userId) async {
    final snapshot = await _inner.fetchFollowers(userId);
    final wait = gate;
    if (wait != null) {
      gate = null;
      await wait.future;
    }
    return snapshot;
  }

  @override
  Future<List<PublicUser>> fetchFollowing(String userId) =>
      _inner.fetchFollowing(userId);

  @override
  Future<PublicUser> fetchPublicProfile(String username) =>
      _inner.fetchPublicProfile(username);

  @override
  Future<void> follow(String userId) => _inner.follow(userId);

  @override
  Future<void> unfollow(String userId) => _inner.unfollow(userId);

  @override
  Future<UserSearchPage> searchUsers(
    String query, {
    int page = 1,
    int limit = userSearchPageSize,
  }) => _inner.searchUsers(query, page: page, limit: limit);

  @override
  Future<String> fetchOwnUserId() => _inner.fetchOwnUserId();

  @override
  Future<List<Event>> fetchUserFavorites(String userId) =>
      _inner.fetchUserFavorites(userId);
}

Finder _followersCount(String count) => find.descendant(
  of: find.byKey(const Key('followers-count')),
  matching: find.text(count),
);

void main() {
  group('HttpUsersApi', () {
    const baseUrl = 'http://127.0.0.1:3000';

    (HttpUsersApi, List<http.Request>) api(
      http.Response Function(http.Request request) handler,
    ) {
      final requests = <http.Request>[];
      final client = HttpUsersApi(
        client: MockClient((request) async {
          requests.add(request);
          return handler(request);
        }),
        baseUrl: baseUrl,
        session: _MemorySession(),
      );
      return (client, requests);
    }

    test('les llistes de seguidors llegeixen l\'avatar si n\'hi ha', () async {
      final (client, _) = api(
        (_) => http.Response(
          jsonEncode({
            'items': [
              {'id': 'u1', 'username': 'laia', 'avatarUrl': '/users/u1/a/1'},
              {'id': 'u2', 'username': 'pau'},
            ],
            'total': 2,
          }),
          200,
        ),
      );

      final users = await client.fetchFollowers('u9');
      expect(users.first.avatarUrl, '$baseUrl/users/u1/a/1');
      expect(users.last.avatarUrl, isNull);
    });

    test('preferits d\'un usuari: GET /users/{id}/favorites', () async {
      final (client, requests) = api(
        (_) => http.Response(
          jsonEncode({
            'items': [
              {'id': 'e1', 'title': 'Concert al Parc'},
            ],
          }),
          200,
        ),
      );

      final favorites = await client.fetchUserFavorites('u1');
      expect(requests.single.url.path, '/users/u1/favorites');
      expect(requests.single.headers['authorization'], 'Bearer jwt-prova');
      expect(favorites.single.title, 'Concert al Parc');
    });

    test('preferits d\'un usuari inexistent: 404', () async {
      final (client, _) = api((_) => http.Response('{}', 404));
      await expectLater(
        client.fetchUserFavorites('u1'),
        throwsA(
          isA<UsersApiException>().having((e) => e.isNotFound, 'nf', isTrue),
        ),
      );
    });

    test('l\'id propi surt de GET /users/me', () async {
      final (client, requests) = api(
        (_) => http.Response('{"id":"id-real","username":"jo"}', 200),
      );
      expect(await client.fetchOwnUserId(), 'id-real');
      expect(requests.single.url.path, '/users/me');
    });
  });

  testWidgets('a les llistes d\'un altre, el compte propi no s\'obre', (
    tester,
  ) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: FollowListsScreen(
          userId: 'u1',
          title: '@laia_museus',
          api: _mock(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final myRow = find.ancestor(
      of: find.text('jo'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(of: myRow, matching: find.text('Tu')),
      findsOneWidget,
    );
    expect(tester.widget<ListTile>(myRow).onTap, isNull);

    await tester.tap(find.text('jo'));
    await tester.pumpAndSettle();
    expect(find.byType(PublicProfileScreen), findsNothing);

    await tester.tap(find.text('pau.fires'));
    await tester.pumpAndSettle();
    expect(find.byType(PublicProfileScreen), findsOneWidget);
  });

  testWidgets('seguir actualitza el recompte encara que arribi tard', (
    tester,
  ) async {
    final gate = Completer<void>();
    final api = _SlowCountsApi(_mock())..gate = gate;
    await tester.pumpWidget(
      LocalizedTestApp(
        home: PublicProfileScreen(username: 'marta_concerts', api: api),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Segueix abans que arribin els recomptes (demanats amb 0 seguidors).
    await tester.tap(find.byKey(const Key('follow-button')));
    await tester.pumpAndSettle();
    expect(_followersCount('1'), findsOneWidget);

    // La resposta antiga arriba ara: no ha de tornar el recompte a 0.
    gate.complete();
    await tester.pumpAndSettle();
    expect(_followersCount('1'), findsOneWidget);
    expect(_followersCount('0'), findsNothing);

    // Deixar de seguir també es reflecteix sense sortir del perfil.
    await tester.tap(find.byKey(const Key('follow-button')));
    await tester.pumpAndSettle();
    expect(_followersCount('0'), findsOneWidget);
  });
}

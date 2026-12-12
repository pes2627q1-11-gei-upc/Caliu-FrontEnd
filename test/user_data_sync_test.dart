import 'dart:async';
import 'dart:typed_data';

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/avatar_api.dart';
import 'package:caliu/data/avatar_controller.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/data/user_data_sync.dart';
import 'package:caliu/login_screen.dart';
import 'package:caliu/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';
import 'support/favorites_mocks.dart';

const _concert = Event(id: 'evt-1', title: 'Concert al Parc');

class _MemorySession implements AuthSessionStore {
  _MemorySession([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

/// Compta les peticions de preferits per veure si es repeteixen.
class _CountingFavoritesApi extends MockFavoritesApi {
  _CountingFavoritesApi({super.session, super.seed})
    : super(latency: Duration.zero);

  int fetches = 0;

  @override
  Future<List<Event>> fetchFavorites() {
    fetches++;
    return super.fetchFavorites();
  }
}

/// Preferits que només responen quan es deixa anar [release], i retornen els
/// del compte amb què s'ha fet la petició (el token d'aquell moment).
class _GatedFavoritesApi extends MockFavoritesApi {
  _GatedFavoritesApi(this._session, this._byToken)
    : super(latency: Duration.zero);

  final _MemorySession _session;
  final Map<String?, List<Event>> _byToken;
  final List<Completer<void>> _gates = [];

  int get pending => _gates.where((g) => !g.isCompleted).length;

  /// Deixa respondre la petició número [index] (en ordre d'arribada).
  void release(int index) => _gates[index].complete();

  @override
  Future<List<Event>> fetchFavorites() async {
    final token = _session.token;
    final gate = Completer<void>();
    _gates.add(gate);
    await gate.future;
    return _byToken[token] ?? const [];
  }
}

/// Foto que només respon quan es deixa anar [gate].
class _GatedAvatarApi extends MockAvatarApi {
  _GatedAvatarApi() : super(latency: Duration.zero);

  final gate = Completer<void>();

  @override
  Future<Uint8List?> fetchAvatar() async {
    await gate.future;
    return Uint8List.fromList([9]);
  }
}

class _Setup {
  _Setup({String? token}) : session = _MemorySession(token) {
    favoritesApi = _CountingFavoritesApi(session: session, seed: [_concert]);
    favorites = FavoritesController(favoritesApi, session: session);
    avatar = AvatarController(
      MockAvatarApi(
        session: session,
        initial: Uint8List.fromList([1, 2, 3]),
        latency: Duration.zero,
      ),
    );
    sync = UserDataSync(favorites: favorites, avatar: avatar);
  }

  final _MemorySession session;
  late final _CountingFavoritesApi favoritesApi;
  late final FavoritesController favorites;
  late final AvatarController avatar;
  late final UserDataSync sync;
}

String _authJson() =>
    '{"user":{"id":"u1","username":"Nuria_42","email":"nuria@example.cat",'
    '"preferences":[]},"token":"nou-token","tokenType":"Bearer",'
    '"expiresIn":3600}';

AuthApi _authApi() => AuthApi(
  client: MockClient((request) async {
    if (request.url.path == '/auth/login') {
      return http.Response(_authJson(), 200);
    }
    if (request.url.path == '/auth/register') {
      return http.Response(_authJson(), 201);
    }
    if (request.url.path == '/auth/terms') {
      return http.Response(
        '{"version":"1.0","url":"https://example.cat/termes.html"}',
        200,
      );
    }
    throw StateError('Crida inesperada: ${request.url}');
  }),
  baseUrl: 'http://localhost:3000',
);

/// Obre [screen] des d'un botó, com fan les pantalles de l'app.
Widget _opener(Widget screen) => LocalizedTestApp(
  home: Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () =>
              Navigator.of(context)
                  .push<bool>(MaterialPageRoute<bool>(builder: (_) => screen)),
          child: const Text('Obre'),
        ),
      ),
    ),
  ),
);

void main() {
  group('UserDataSync (tasca #291)', () {
    test(
      'carrega preferits i foto del servidor i els oblida en sortir',
      () async {
        final setup = _Setup(token: 'token');

        await setup.sync.load();

        expect(setup.favorites.isLoaded, isTrue);
        expect(setup.favorites.favorites.map((e) => e.id), ['evt-1']);
        expect(setup.avatar.bytes, isNotNull);

        setup.sync.clear();

        expect(setup.favorites.favorites, isEmpty);
        expect(setup.favorites.isLoaded, isFalse);
        expect(setup.avatar.bytes, isNull);
      },
    );

    test('les càrregues simultànies comparteixen la petició', () async {
      final setup = _Setup(token: 'token');

      await Future.wait([setup.sync.load(), setup.sync.load()]);
      expect(setup.favoritesApi.fetches, 1);

      // Acabada la càrrega, una de nova torna a demanar-ho al servidor.
      await setup.sync.load();
      expect(setup.favoritesApi.fetches, 2);
    });

    test('of() sense controladors propis retorna la instància de l\'app', () {
      expect(UserDataSync.of(), same(UserDataSync.shared));
      expect(
        UserDataSync.of(favorites: FavoritesController.shared),
        same(UserDataSync.shared),
      );
      final own = FavoritesController(MockFavoritesApi(latency: Duration.zero));
      expect(UserDataSync.of(favorites: own), isNot(same(UserDataSync.shared)));
      // Amb controladors injectats (tests) no es toca Firebase.
      expect(UserDataSync.of(favorites: own).push, isNull);
    });

    test(
      'clear() amb una càrrega en curs: la resposta ja no escriu res',
      () async {
        final session = _MemorySession('token-a');
        final favoritesApi = _GatedFavoritesApi(session, {
          'token-a': [_concert],
        });
        final avatarApi = _GatedAvatarApi();
        final favorites = FavoritesController(favoritesApi, session: session);
        final avatar = AvatarController(avatarApi);
        final sync = UserDataSync(favorites: favorites, avatar: avatar);

        final loading = sync.load();
        await Future<void>.delayed(Duration.zero);
        expect(favorites.isLoading, isTrue);

        // Es tanca la sessió abans que responguin.
        session.token = null;
        sync.clear();
        favoritesApi.release(0);
        avatarApi.gate.complete();
        await loading;

        expect(favorites.favorites, isEmpty);
        expect(favorites.isLoaded, isFalse);
        expect(favorites.isLoading, isFalse);
        expect(avatar.bytes, isNull);
      },
    );

    test('reload() no aprofita una càrrega llançada sense sessió', () async {
      final session = _MemorySession();
      final favoritesApi = _GatedFavoritesApi(session, {
        'token-b': [_concert],
      });
      final favorites = FavoritesController(favoritesApi, session: session);
      final sync = UserDataSync(favorites: favorites);

      // Càrrega d'arrencada, sense sessió, encara en curs.
      final startup = sync.load();
      await Future<void>.delayed(Duration.zero);

      // Login: ja hi ha token i es torna a demanar.
      session.token = 'token-b';
      final login = sync.reload();
      await Future<void>.delayed(Duration.zero);
      expect(favoritesApi.pending, 2);

      // La petició nova acaba primer i l'antiga (buida) després.
      favoritesApi.release(1);
      await login;
      favoritesApi.release(0);
      await startup;

      expect(favorites.favorites.map((e) => e.id), ['evt-1']);
      expect(favorites.isLoaded, isTrue);
      expect(favorites.isLoading, isFalse);
    });

    test(
      'reloadFavorites carrega un controlador que no és el de l\'app',
      () async {
        final setup = _Setup(token: 'token');

        await UserDataSync.reloadFavorites(setup.favorites);

        expect(setup.favoritesApi.fetches, 1);
        expect(setup.favorites.isFavorite('evt-1'), isTrue);
      },
    );
  });

  group('Carregar les dades en iniciar sessió (tasca #291)', () {
    testWidgets('el login carrega els preferits i la foto del compte nou', (
      tester,
    ) async {
      final setup = _Setup();
      await tester.pumpWidget(
        _opener(
          LoginScreen(
            authApi: _authApi(),
            authSession: setup.session,
            userData: setup.sync,
          ),
        ),
      );
      await tester.tap(find.text('Obre'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'nuria@example.cat',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'Exemple42');
      await tester.tap(find.widgetWithText(FilledButton, 'Inicia sessió'));
      await tester.pumpAndSettle();

      expect(setup.session.token, 'nou-token');
      expect(setup.favorites.isFavorite('evt-1'), isTrue);
      expect(setup.avatar.bytes, isNotNull);
    });

    testWidgets('el registre també carrega les dades del compte', (
      tester,
    ) async {
      final setup = _Setup();
      await tester.pumpWidget(
        _opener(
          RegisterScreen(
            authApi: _authApi(),
            authSession: setup.session,
            userData: setup.sync,
          ),
        ),
      );
      await tester.tap(find.text('Obre'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Nuria_42');
      await tester.enterText(fields.at(1), 'nuria@example.cat');
      await tester.enterText(fields.at(2), 'Exemple42');
      await tester.enterText(fields.at(3), 'Exemple42');
      // Termes obligatoris (tasca #297).
      final terms = find.byKey(const ValueKey('register-terms'));
      await tester.ensureVisible(terms);
      await tester.tap(terms);
      final submit = find.byType(FilledButton);
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(setup.session.token, 'nou-token');
      expect(setup.favorites.isLoaded, isTrue);
      expect(setup.favoritesApi.fetches, 1);
    });

    testWidgets('si el login falla no es carrega res', (tester) async {
      final setup = _Setup();
      final failingApi = AuthApi(
        client: MockClient(
          (_) async =>
              http.Response('{"error":"Credencials incorrectes"}', 401),
        ),
        baseUrl: 'http://localhost:3000',
      );
      await tester.pumpWidget(
        _opener(
          LoginScreen(
            authApi: failingApi,
            authSession: setup.session,
            userData: setup.sync,
          ),
        ),
      );
      await tester.tap(find.text('Obre'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'nuria@example.cat',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'Dolenta42');
      await tester.tap(find.widgetWithText(FilledButton, 'Inicia sessió'));
      await tester.pumpAndSettle();

      expect(setup.session.token, isNull);
      expect(setup.favoritesApi.fetches, 0);
    });
  });
}

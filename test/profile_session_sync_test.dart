import 'support/localized_test_app.dart';

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/avatar_api.dart';
import 'package:caliu/data/avatar_controller.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/favorites_mocks.dart';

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

/// Simulates the MainScreen `IndexedStack`: the profile is not rebuilt from
/// scratch, only `isActive` changes when leaving and returning to the tab.
class _Tabs extends StatefulWidget {
  const _Tabs({required this.session});

  final _MemorySession session;

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  bool _profileActive = true;
  late final _authApi = AuthApi(
    client: MockClient((request) async {
      if (request.url.path == '/users/me') {
        return http.Response(
          '{"id":"u1","username":"Nuria_42","email":"nuria@example.cat",'
          '"preferences":[]}',
          200,
        );
      }
      throw StateError('Crida inesperada: ${request.url}');
    }),
    baseUrl: 'http://localhost:3000',
  );
  late final _eventsApi = EventsApi(
    client: MockClient(
      (_) async => http.Response('{"status":"ok","service":"test"}', 200),
    ),
    baseUrl: 'http://localhost:3000',
  );
  final _favorites = FavoritesController(
    MockFavoritesApi(seed: const [], latency: Duration.zero),
  );
  final _avatar = AvatarController(MockAvatarApi(latency: Duration.zero));

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: () => setState(() => _profileActive = !_profileActive),
          child: const Text('Canvia pestanya'),
        ),
        Expanded(
          child: ProfileScreen(
            isActive: _profileActive,
            authApi: _authApi,
            authSession: widget.session,
            eventsApi: _eventsApi,
            favorites: _favorites,
            avatar: _avatar,
          ),
        ),
      ],
    );
  }
}

Future<void> _switchTab(WidgetTester tester) async {
  await tester.tap(find.text('Canvia pestanya'));
  await tester.pumpAndSettle();
}

void main() {
  group('Issue #360: sessió iniciada des d\'una altra pestanya', () {
    testWidgets('en tornar al perfil es veu el compte, sense tornar a entrar', (
      tester,
    ) async {
      final session = _MemorySession();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(body: _Tabs(session: session)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Inicia sessió'), findsOneWidget);

      // Leaves the profile and signs in from the Chat or «Per a tu».
      await _switchTab(tester);
      await session.saveToken('token-xat');
      await _switchTab(tester);

      expect(find.text('Nuria_42'), findsOneWidget);
      expect(find.text('Inicia sessió'), findsNothing);
    });

    testWidgets('si la sessió s\'ha tancat fora, el perfil torna al login', (
      tester,
    ) async {
      final session = _MemorySession('token-a');
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(body: _Tabs(session: session)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nuria_42'), findsOneWidget);

      await _switchTab(tester);
      await session.clear();
      await _switchTab(tester);

      expect(find.text('Nuria_42'), findsNothing);
      expect(find.text('Inicia sessió'), findsOneWidget);
    });
  });

  testWidgets('en tornar al perfil s\'obre la pestanya Compte', (tester) async {
    final session = _MemorySession('token-a');
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(body: _Tabs(session: session)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guardats'));
    await tester.pumpAndSettle();
    expect(find.text('Nuria_42'), findsNothing);

    // Leaves Profile with the bottom bar and returns to it.
    await _switchTab(tester);
    await _switchTab(tester);

    expect(find.text('Nuria_42'), findsOneWidget);
  });
}

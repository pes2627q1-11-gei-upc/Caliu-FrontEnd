import 'package:caliu/data/auth_api.dart';
import 'package:caliu/chat_screen.dart';
import 'package:caliu/data/chat_controller.dart';
import 'package:caliu/recommendations_screen.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/favorites_list.dart';
import 'package:caliu/data/favorites_controller.dart';

import 'dart:convert';

import 'package:caliu/data/events_api.dart';
import 'package:caliu/search_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/widgets/event_preview_card.dart';
import 'package:caliu/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';
import 'support/favorites_mocks.dart';

class _TestSession implements AuthSessionStore {
  String? token;
  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> saveToken(String value) async => token = value;
  @override
  Future<void> clear() async => token = null;
}

void main() {
  for (final language in ['en', 'es']) {
    testWidgets('bloc 2: login i validacions en $language', (tester) async {
      await tester.pumpWidget(
        LocalizedTestApp(locale: Locale(language), home: const LoginScreen()),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          language == 'es' ? 'Te damos la bienvenida de nuevo' : 'Welcome back',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          language == 'es' ? 'Nombre de usuario o correo' : 'Username or email',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(
        find.text(
          language == 'es'
              ? 'El nombre de usuario o correo es obligatorio.'
              : 'Enter your username or email.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          language == 'es'
              ? 'La contraseña es obligatoria.'
              : 'Enter your password.',
        ),
        findsOneWidget,
      );
    });
    testWidgets('bloc 3: previsualització d’esdeveniment en $language', (
      tester,
    ) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          home: Scaffold(
            body: EventPreviewCard(
              event: Event(
                id: 'e1',
                title: 'Sample event',
                startDate: DateTime(2026, 12, 1, 18),
              ),
              now: DateTime(2026, 12, 1),
              onOpen: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(language == 'es' ? 'Hoy · 18:00 h' : 'Today · 6:00 PM'),
        findsOneWidget,
      );
      expect(
        find.byTooltip(language == 'es' ? 'Ver detalles' : 'View details'),
        findsOneWidget,
      );
    });
    testWidgets('bloc 4: cerca i filtres en $language', (tester) async {
      final client = MockClient(
        (request) async => http.Response(
          jsonEncode(
            request.url.path.endsWith('/categories')
                ? {'categories': <String>[]}
                : request.url.path.endsWith('/locations')
                ? {'locations': <Object>[]}
                : {'items': <Object>[], 'total': 0, 'page': 1, 'limit': 40},
          ),
          200,
        ),
      );
      addTearDown(client.close);
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          home: SearchScreen(api: EventsApi(client: client)),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          language == 'es'
              ? 'No hay eventos con estos criterios'
              : 'No events match these criteria',
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.byTooltip(language == 'es' ? 'Filtros' : 'Filters'),
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(
        find.text(language == 'es' ? 'Aplicar filtros' : 'Apply filters'),
        findsOneWidget,
      );
      expect(
        find.text(language == 'es' ? '0 eventos' : '0 events'),
        findsOneWidget,
      );
      expect(
        find.text(language == 'es' ? 'Restablecer todo' : 'Reset all'),
        findsOneWidget,
      );
    });
    testWidgets('bloc 5: guardats sense contingut en $language', (
      tester,
    ) async {
      final favorites = FavoritesController(
        MockFavoritesApi(seed: const [], latency: Duration.zero),
      );
      addTearDown(favorites.dispose);
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          home: Scaffold(body: FavoritesList(favorites: favorites)),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          language == 'es'
              ? 'Todavía no tienes favoritos'
              : 'You have no saved events yet',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          language == 'es'
              ? 'Toca el corazón de un evento para guardarlo aquí y encontrarlo fácilmente.'
              : 'Tap the heart on an event to save it here and find it easily.',
        ),
        findsOneWidget,
      );
    });
    testWidgets('bloc 6: recomanacions sense sessió en $language', (
      tester,
    ) async {
      final favorites = FavoritesController(
        MockFavoritesApi(seed: const [], latency: Duration.zero),
      );
      addTearDown(favorites.dispose);
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          home: RecommendationsScreen(
            session: _TestSession(),
            favorites: favorites,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(language == 'es' ? 'Para ti' : 'For you'),
        findsOneWidget,
      );
      expect(
        find.text(
          language == 'es'
              ? 'Inicia sesión para ver recomendaciones para ti'
              : 'Sign in to see recommendations for you',
        ),
        findsOneWidget,
      );
      expect(
        find.text(language == 'es' ? 'Iniciar sesión' : 'Sign in'),
        findsOneWidget,
      );
    });
    testWidgets('bloc 7: xat sense sessió en $language', (tester) async {
      final controller = ChatController(session: _TestSession());
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          home: ChatScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(language == 'es' ? 'Asistente de Caliu' : 'Caliu assistant'),
        findsOneWidget,
      );
      expect(
        find.text(
          language == 'es'
              ? 'Inicia sesión para hablar con el asistente'
              : 'Sign in to chat with the assistant',
        ),
        findsOneWidget,
      );
      expect(
        find.text(language == 'es' ? 'Iniciar sesión' : 'Sign in'),
        findsOneWidget,
      );
    });
  }
  testWidgets(
    'bloc 8: error localitzat en anglès i canvi d’idioma amb error visible',
    (tester) async {
      var requests = 0;
      final client = MockClient((_) async {
        requests++;
        throw http.ClientException('test connection');
      });
      addTearDown(client.close);
      final screen = LoginScreen(
        authApi: AuthApi(client: client),
        authSession: _TestSession(),
      );
      await tester.pumpWidget(
        LocalizedTestApp(locale: const Locale('en'), home: screen),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'person@example.test',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Could not connect to the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(
        LocalizedTestApp(locale: const Locale('es'), home: screen),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          'No se ha podido conectar con el servidor. Comprueba la conexión e inténtalo de nuevo.',
        ),
        findsOneWidget,
      );
      expect(requests, 1);
    },
  );
}

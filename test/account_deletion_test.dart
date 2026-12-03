import 'dart:async';

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/avatar_api.dart';
import 'package:caliu/data/avatar_controller.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/favorites_api.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

const _baseUrl = 'http://localhost:3000';

class _MemorySession implements AuthSessionStore {
  _MemorySession(this.token);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

AuthApi _authApi(Future<http.Response> Function(http.Request) handler) =>
    AuthApi(client: MockClient(handler), baseUrl: _baseUrl);

void main() {
  group('AuthApi.deleteAccount', () {
    for (final status in [204, 200]) {
      test('envia DELETE /users/me amb el token i accepta $status', () async {
        http.Request? sent;
        await _authApi((request) async {
          sent = request;
          return http.Response('', status);
        }).deleteAccount('jwt-token');

        expect(sent?.method, 'DELETE');
        expect(sent?.url.path, '/users/me');
        expect(sent?.headers['authorization'], 'Bearer jwt-token');
      });
    }

    test('una sessió no vàlida arriba amb el codi 401', () async {
      await expectLater(
        _authApi((_) async => http.Response('', 401))
            .deleteAccount('jwt-token'),
        throwsA(
          isA<AuthApiException>()
              .having((error) => error.statusCode, 'statusCode', 401)
              .having(
                (error) => error.message,
                'message',
                'i18n.authSessionInvalid',
              ),
        ),
      );
    });

    for (final status in [404, 503]) {
      test('un error $status dona el missatge d\'eliminar el compte', () async {
        await expectLater(
          _authApi((_) async => http.Response('', status))
              .deleteAccount('jwt-token'),
          throwsA(
            isA<AuthApiException>().having(
              (error) => error.message,
              'message',
              'i18n.authDeleteAccountError',
            ),
          ),
        );
      });
    }

    test('sense xarxa dona l\'error de xarxa', () async {
      await expectLater(
        _authApi((_) async => throw http.ClientException('sense xarxa'))
            .deleteAccount('jwt-token'),
        throwsA(
          isA<AuthApiException>().having(
            (error) => error.message,
            'message',
            'i18n.authNetworkError',
          ),
        ),
      );
    });
  });

  group('Eliminar el compte des del perfil (tasques #308 i #309)', () {
    late _MemorySession session;
    late List<http.Request> deletes;
    late int deletedCallbacks;
    late FavoritesController favorites;

    Future<void> pumpProfile(
      WidgetTester tester, {
      int deleteStatus = 204,
      String locale = 'ca',
      Future<void>? deleteGate,
    }) async {
      session = _MemorySession('token-a');
      deletes = [];
      deletedCallbacks = 0;
      favorites = FavoritesController(
        MockFavoritesApi(
          seed: const [Event(id: 'event-1', title: 'Concert')],
          latency: Duration.zero,
        ),
      );
      await favorites.load();
      final authApi = _authApi((request) async {
        if (request.url.path == '/users/me' && request.method == 'GET') {
          return http.Response(
            '{"id":"a","username":"compte_a","email":"a@example.cat",'
            '"preferences":[]}',
            200,
          );
        }
        if (request.url.path == '/users/me' && request.method == 'DELETE') {
          deletes.add(request);
          await deleteGate;
          return http.Response('', deleteStatus);
        }
        throw StateError('Crida inesperada: ${request.method} ${request.url}');
      });
      final eventsApi = EventsApi(
        client: MockClient(
          (_) async => http.Response('{"status":"ok","service":"test"}', 200),
        ),
        baseUrl: _baseUrl,
      );
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(locale),
          home: ProfileScreen(
            authApi: authApi,
            authSession: session,
            eventsApi: eventsApi,
            favorites: favorites,
            avatar: AvatarController(MockAvatarApi(latency: Duration.zero)),
            onAccountDeleted: () => deletedCallbacks++,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> openDeletion(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(const Key('delete-account')));
      await tester.tap(find.byKey(const Key('delete-account')));
      await tester.pumpAndSettle();
    }

    Future<void> confirmBoth(WidgetTester tester) async {
      await openDeletion(tester);
      expect(find.text('Vols eliminar el compte?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('delete-account-continue')));
      await tester.pumpAndSettle();
      expect(find.text('N’estàs segur?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('delete-account-confirm')));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'amb les dues confirmacions elimina el compte i torna a Inici',
      (tester) async {
        await pumpProfile(tester);
        expect(favorites.isFavorite('event-1'), isTrue);

        await confirmBoth(tester);

        expect(deletes, hasLength(1));
        expect(deletes.single.headers['authorization'], 'Bearer token-a');
        expect(session.token, isNull);
        expect(favorites.isFavorite('event-1'), isFalse);
        expect(deletedCallbacks, 1);
        expect(find.text('S’ha eliminat el compte'), findsOneWidget);
        expect(find.text('compte_a'), findsNothing);
        expect(find.text('Inicia sessió'), findsOneWidget);
      },
    );

    testWidgets('cancel·lar la primera confirmació no elimina res', (
      tester,
    ) async {
      await pumpProfile(tester);
      await openDeletion(tester);
      await tester.tap(find.text('Cancel·la'));
      await tester.pumpAndSettle();

      expect(find.text('N’estàs segur?'), findsNothing);
      expect(deletes, isEmpty);
      expect(session.token, 'token-a');
      expect(deletedCallbacks, 0);
    });

    testWidgets('cancel·lar la segona confirmació no elimina res', (
      tester,
    ) async {
      await pumpProfile(tester);
      await openDeletion(tester);
      await tester.tap(find.byKey(const Key('delete-account-continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel·la'));
      await tester.pumpAndSettle();

      expect(deletes, isEmpty);
      expect(session.token, 'token-a');
      expect(find.text('compte_a'), findsOneWidget);
    });

    testWidgets('si el servidor falla, avisa i manté la sessió', (
      tester,
    ) async {
      await pumpProfile(tester, deleteStatus: 500);
      await confirmBoth(tester);

      expect(deletes, hasLength(1));
      expect(session.token, 'token-a');
      expect(deletedCallbacks, 0);
      expect(find.text('compte_a'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      final button = tester.widget<TextButton>(
        find.byKey(const Key('delete-account')),
      );
      expect(button.onPressed, isNotNull);
    });

    testWidgets('si el compte no es pot eliminar, mostra l\'error traduït', (
      tester,
    ) async {
      await pumpProfile(tester, deleteStatus: 404, locale: 'en');
      await tester.ensureVisible(find.byKey(const Key('delete-account')));
      expect(find.text('Delete account'), findsOneWidget);
      await tester.tap(find.byKey(const Key('delete-account')));
      await tester.pumpAndSettle();
      expect(find.text('Delete your account?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('delete-account-continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete permanently'));
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(
          SnackBar,
          'Could not delete the account. Please try again.',
        ),
        findsOneWidget,
      );
      expect(session.token, 'token-a');
    });

    testWidgets('amb la sessió caducada la tanca sense tornar a Inici', (
      tester,
    ) async {
      await pumpProfile(tester, deleteStatus: 401);
      await confirmBoth(tester);

      expect(session.token, isNull);
      expect(deletedCallbacks, 0);
      expect(find.text('compte_a'), findsNothing);
      expect(find.text('S’ha eliminat el compte'), findsNothing);
    });

    testWidgets('mentre s\'elimina no es pot tornar a prémer', (tester) async {
      final gate = Completer<void>();
      await pumpProfile(tester, deleteGate: gate.future);
      await openDeletion(tester);
      await tester.tap(find.byKey(const Key('delete-account-continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-account-confirm')));
      await tester.pump();

      expect(find.text('Eliminant el compte…'), findsOneWidget);
      final button = tester.widget<TextButton>(
        find.byKey(const Key('delete-account')),
      );
      expect(button.onPressed, isNull);
      expect(deletes, hasLength(1));

      gate.complete();
      await tester.pumpAndSettle();
      expect(session.token, isNull);
      expect(deletedCallbacks, 1);
    });
  });
}

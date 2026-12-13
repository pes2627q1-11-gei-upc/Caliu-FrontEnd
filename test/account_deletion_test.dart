import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/google_identity.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/avatar_api.dart';
import 'package:caliu/data/avatar_controller.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/favorites_mocks.dart';
import 'support/localized_test_app.dart';

const _baseUrl = 'http://localhost:3000';

class _Google implements GoogleIdentity {
  int attempts = 0;
  @override
  Future<String?> signIn() async {
    attempts++;
    if (attempts == 1) return null;
    if (attempts == 2) throw const GoogleIdentityException();
    return 'token-$attempts';
  }

  @override
  Future<void> signOut() async {}
}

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
    test(
      'Google deletion uses the current session and a separate ID token',
      () async {
        await _authApi((request) async {
          expect(request.method, 'DELETE');
          expect(request.url.path, '/users/me');
          expect(request.headers['authorization'], 'Bearer jwt-token');
          expect(jsonDecode(request.body), {'idToken': 'fresh-token'});
          return http.Response('', 204);
        }).deleteAccount('jwt-token', idToken: 'fresh-token');
      },
    );

    test('Google reauthentication failure is not a password error', () async {
      await expectLater(
        _authApi((_) async => http.Response('', 403))
            .deleteAccount('jwt-token', idToken: 'wrong-token'),
        throwsA(
          isA<AuthApiException>().having(
            (e) => e.message,
            'message',
            'i18n.googleTokenRejected',
          ),
        ),
      );
    });

    for (final status in [204, 200]) {
      test('envia DELETE /users/me amb el token i accepta $status', () async {
        http.Request? sent;
        await _authApi((request) async {
          sent = request;
          return http.Response('', status);
        }).deleteAccount('jwt-token', password: 'secret123');

        expect(sent?.method, 'DELETE');
        expect(sent?.url.path, '/users/me');
        expect(sent?.headers['authorization'], 'Bearer jwt-token');
        expect(sent?.headers['content-type'], startsWith('application/json'));
        expect(jsonDecode(sent!.body), {'password': 'secret123'});
      });
    }

    test('una contrasenya incorrecta (403) dona el seu missatge', () async {
      await expectLater(
        _authApi(
          (_) async => http.Response(
            '{"error":"Cal tornar a confirmar la identitat"}',
            403,
          ),
        ).deleteAccount('jwt-token', password: 'secret123'),
        throwsA(
          isA<AuthApiException>()
              .having((error) => error.statusCode, 'statusCode', 403)
              .having(
                (error) => error.message,
                'message',
                'i18n.authDeleteAccountWrongPassword',
              ),
        ),
      );
    });

    test('massa intents (429) ho diu', () async {
      await expectLater(
        _authApi((_) async => http.Response('', 429))
            .deleteAccount('jwt-token', password: 'secret123'),
        throwsA(
          isA<AuthApiException>().having(
            (error) => error.message,
            'message',
            'i18n.authTooManyAttempts',
          ),
        ),
      );
    });

    test('una sessió no vàlida arriba amb el codi 401', () async {
      await expectLater(
        _authApi((_) async => http.Response('', 401))
            .deleteAccount('jwt-token', password: 'secret123'),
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
              .deleteAccount('jwt-token', password: 'secret123'),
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
            .deleteAccount('jwt-token', password: 'secret123'),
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
      List<int> deleteStatuses = const [204],
      String locale = 'ca',
      Future<void>? deleteGate,
      GoogleIdentity? googleIdentity,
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
          final status =
              deleteStatuses[deletes.length - 1 < deleteStatuses.length
                  ? deletes.length - 1
                  : deleteStatuses.length - 1];
          return http.Response('', status);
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
            googleIdentity: googleIdentity,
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

    Future<void> openPasswordStep(WidgetTester tester) async {
      await openDeletion(tester);
      expect(find.text('Vols eliminar el compte?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('delete-account-continue')));
      await tester.pumpAndSettle();
      expect(find.text('N’estàs segur?'), findsOneWidget);
    }

    Future<void> submitPassword(
      WidgetTester tester, [
      String password = 'secret123',
    ]) async {
      await tester.enterText(
        find.byKey(const Key('delete-account-password')),
        password,
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('delete-account-confirm')));
      await tester.pumpAndSettle();
    }

    Future<void> confirmBoth(WidgetTester tester) async {
      await openPasswordStep(tester);
      await submitPassword(tester);
    }

    testWidgets('Google deletion requires explicit confirmation after retry', (
      tester,
    ) async {
      await pumpProfile(
        tester,
        googleIdentity: _Google(),
        deleteStatuses: [403, 204],
      );
      await openPasswordStep(tester);
      final google = find.byKey(const ValueKey('google-sign-in'));
      final confirm = find.byKey(const Key('delete-account-confirm'));
      for (var attempt = 1; attempt <= 4; attempt++) {
        await tester.tap(google);
        await tester.pumpAndSettle();
        expect(deletes, hasLength(attempt == 4 ? 1 : 0));
        if (attempt <= 2) {
          expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
          continue;
        }
        expect(google, findsNothing);
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        expect(jsonDecode(deletes.last.body), {'idToken': 'token-$attempt'});
        if (attempt == 3) {
          expect(deletedCallbacks, 0);
          expect(session.token, 'token-a');
        }
      }
      expect(deletedCallbacks, 1);
      expect(session.token, isNull);
    });

    testWidgets(
      'amb les dues confirmacions elimina el compte i torna a Inici',
      (tester) async {
        await pumpProfile(tester);
        expect(favorites.isFavorite('event-1'), isTrue);

        await confirmBoth(tester);

        expect(deletes, hasLength(1));
        expect(deletes.single.headers['authorization'], 'Bearer token-a');
        expect(jsonDecode(deletes.single.body), {'password': 'secret123'});
        expect(session.token, isNull);
        expect(favorites.isFavorite('event-1'), isFalse);
        expect(deletedCallbacks, 1);
        expect(find.text('S’ha eliminat el compte'), findsOneWidget);
        expect(find.text('compte_a'), findsNothing);
        // El perfil conserva el desplaçament fins al botó d'eliminar: el
        // d'iniciar sessió queda a dalt de tot de la llista.
        await tester.scrollUntilVisible(
          find.text('Inicia sessió'),
          -300,
          scrollable: find
              .ancestor(
                of: find.text('Estat del servidor'),
                matching: find.byType(Scrollable),
              )
              .first,
        );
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

    testWidgets('sense contrasenya no es pot confirmar', (tester) async {
      await pumpProfile(tester);
      await openPasswordStep(tester);

      final confirm = tester.widget<FilledButton>(
        find.byKey(const Key('delete-account-confirm')),
      );
      expect(confirm.onPressed, isNull);
      expect(deletes, isEmpty);
    });

    testWidgets(
      'amb la contrasenya incorrecta avisa i deixa tornar-ho a provar',
      (tester) async {
        await pumpProfile(tester, deleteStatuses: const [403, 204]);
        await openPasswordStep(tester);
        await submitPassword(tester, 'dolenta');

        expect(find.text('La contrasenya no és correcta.'), findsOneWidget);
        expect(find.text('N’estàs segur?'), findsOneWidget);
        expect(session.token, 'token-a');
        expect(deletedCallbacks, 0);

        await submitPassword(tester, 'secret123');

        expect(deletes, hasLength(2));
        expect(jsonDecode(deletes.last.body), {'password': 'secret123'});
        expect(session.token, isNull);
        expect(deletedCallbacks, 1);
      },
    );

    testWidgets('si el servidor falla, avisa i manté la sessió', (
      tester,
    ) async {
      await pumpProfile(tester, deleteStatuses: const [500]);
      await confirmBoth(tester);

      expect(deletes, hasLength(1));
      expect(session.token, 'token-a');
      expect(deletedCallbacks, 0);
      expect(
        find.text(
          'El servidor ha tingut un problema. Torna-ho a provar més tard.',
        ),
        findsOneWidget,
      );
      expect(find.text('N’estàs segur?'), findsOneWidget);

      await tester.tap(find.text('Cancel·la'));
      await tester.pumpAndSettle();
      expect(find.text('compte_a'), findsOneWidget);
      final button = tester.widget<TextButton>(
        find.byKey(const Key('delete-account')),
      );
      expect(button.onPressed, isNotNull);
    });

    testWidgets('si el compte no es pot eliminar, mostra l\'error traduït', (
      tester,
    ) async {
      await pumpProfile(tester, deleteStatuses: const [404], locale: 'en');
      await tester.ensureVisible(find.byKey(const Key('delete-account')));
      expect(find.text('Delete account'), findsOneWidget);
      await tester.tap(find.byKey(const Key('delete-account')));
      await tester.pumpAndSettle();
      expect(find.text('Delete your account?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('delete-account-continue')));
      await tester.pumpAndSettle();
      expect(find.text('Password'), findsOneWidget);
      await submitPassword(tester);

      expect(
        find.text('Could not delete the account. Please try again.'),
        findsOneWidget,
      );
      expect(session.token, 'token-a');
    });

    testWidgets('amb la sessió caducada la tanca sense tornar a Inici', (
      tester,
    ) async {
      await pumpProfile(tester, deleteStatuses: const [401]);
      await confirmBoth(tester);

      expect(session.token, isNull);
      expect(deletedCallbacks, 0);
      expect(find.text('compte_a'), findsNothing);
      expect(find.text('S’ha eliminat el compte'), findsNothing);
    });

    testWidgets('mentre s\'elimina no es pot tornar a prémer', (tester) async {
      final gate = Completer<void>();
      await pumpProfile(tester, deleteGate: gate.future);
      await openPasswordStep(tester);
      await tester.enterText(
        find.byKey(const Key('delete-account-password')),
        'secret123',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('delete-account-confirm')));
      await tester.pump();

      expect(find.text('Eliminant el compte…'), findsOneWidget);
      final confirm = tester.widget<FilledButton>(
        find.byKey(const Key('delete-account-confirm')),
      );
      expect(confirm.onPressed, isNull);
      expect(find.widgetWithText(TextButton, 'Cancel·la'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Cancel·la'))
            .onPressed,
        isNull,
      );
      expect(deletes, hasLength(1));

      gate.complete();
      await tester.pumpAndSettle();
      expect(session.token, isNull);
      expect(deletedCallbacks, 1);
    });
  });
}

import 'dart:convert';

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/google_identity.dart';
import 'package:caliu/data/user_data_sync.dart';
import 'package:caliu/google_username_screen.dart';
import 'package:caliu/widgets/google_sign_in_flow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

const _baseUrl = 'http://127.0.0.1:3000';

class _MemorySession implements AuthSessionStore {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

class _FakeGoogle implements GoogleIdentity {
  _FakeGoogle({this.token = 'google-id-token', this.error});

  final String? token;
  final Exception? error;
  int signOuts = 0;

  @override
  Future<String?> signIn() async {
    final error = this.error;
    if (error != null) throw error;
    return token;
  }

  @override
  Future<void> signOut() async => signOuts++;
}

Map<String, Object> _session(String token) => {
  'user': {
    'id': 'u1',
    'username': 'laia',
    'email': 'laia@example.org',
    'preferences': <String>[],
  },
  'token': token,
  'tokenType': 'Bearer',
  'expiresIn': 3600,
};

http.Response _json(Object body, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Mocked backend: `GET /auth/terms` with [termsVersion] and, for each
/// `POST /auth/google`, the next response from [google].
class _Backend {
  _Backend(this.google);

  final List<http.Response> google;
  String termsVersion = 'v1';
  final posts = <Map<String, dynamic>>[];

  AuthApi get api => AuthApi(
    baseUrl: _baseUrl,
    client: MockClient((request) async {
      if (request.url.path == '/auth/terms') {
        return _json({
          'version': termsVersion,
          'url': 'https://example.org/termes',
        }, 200);
      }
      expect(request.url.path, '/auth/google');
      posts.add(jsonDecode(request.body) as Map<String, dynamic>);
      return google.removeAt(0);
    }),
  );
}

final _registrationRequired = _json({
  'code': googleRegistrationRequiredCode,
  'error': 'Tria un nom d’usuari i accepta els termes',
}, 409);

final _linkPasswordRequired = _json({
  'error': 'Cal confirmar la contrasenya del compte per vincular-lo',
}, 403);

Matcher _authError({String? message, int? status, String? code}) => throwsA(
  isA<AuthApiException>()
      .having((e) => e.message, 'message', message ?? anything)
      .having((e) => e.statusCode, 'statusCode', status)
      .having((e) => e.code, 'code', code),
);

/// Screen with a button that launches the flow and stores its result.
class _Harness {
  bool? result;
  Object? error;

  Future<void> pump(
    WidgetTester tester, {
    required GoogleIdentity google,
    required AuthApi api,
    required AuthSessionStore session,
  }) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                try {
                  result = await signInWithGoogle(
                    context,
                    google: google,
                    authApi: api,
                    authSession: session,
                    userData: UserDataSync(),
                    openUrl: (_) async => true,
                  );
                } on Object catch (e) {
                  error = e;
                }
              },
              child: const Text('Continua amb Google'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Continua amb Google'));
    await tester.pumpAndSettle();
  }
}

void main() {
  group('AuthApi.loginWithGoogle', () {
    test('compte existent: només envia el token i retorna la sessió', () async {
      final backend = _Backend([_json(_session('jwt-1'), 200)]);

      final result = await backend.api.loginWithGoogle(idToken: 'tok');

      expect(backend.posts.single, {'idToken': 'tok'});
      expect(result.token, 'jwt-1');
      expect(result.user.username, 'laia');
    });

    test(
      'compte nou: envia el nom, la versió dels termes i accepta el 201',
      () async {
        final backend = _Backend([_json(_session('jwt-2'), 201)]);

        final result = await backend.api.loginWithGoogle(
          idToken: 'tok',
          username: '  laia ',
          acceptedTermsVersion: 'v1',
        );

        expect(backend.posts.single, {
          'idToken': 'tok',
          'username': 'laia',
          'acceptedTermsVersion': 'v1',
        });
        expect(result.token, 'jwt-2');
      },
    );

    test('vincular: envia la contrasenya', () async {
      final backend = _Backend([_json(_session('jwt-3'), 200)]);

      await backend.api.loginWithGoogle(idToken: 'tok', password: 'secret12');

      expect(backend.posts.single, {'idToken': 'tok', 'password': 'secret12'});
    });

    test('409 GOOGLE_REGISTRATION_REQUIRED', () async {
      final backend = _Backend([_registrationRequired]);
      await expectLater(
        backend.api.loginWithGoogle(idToken: 'tok'),
        _authError(status: 409, code: googleRegistrationRequiredCode),
      );
    });

    test('409 sense codi (nom ocupat): el missatge del servidor', () async {
      final backend = _Backend([
        _json({'error': 'El username ja està ocupat'}, 409),
      ]);
      await expectLater(
        backend.api.loginWithGoogle(
          idToken: 'tok',
          username: 'laia',
          acceptedTermsVersion: 'v1',
        ),
        _authError(message: 'El username ja està ocupat', status: 409),
      );
    });

    test('400 TERMS_VERSION_MISMATCH', () async {
      final backend = _Backend([
        _json({'code': termsVersionMismatchCode, 'error': 'x'}, 400),
      ]);
      await expectLater(
        backend.api.loginWithGoogle(idToken: 'tok'),
        _authError(
          message: 'i18n.registerTermsOutdated',
          status: 400,
          code: termsVersionMismatchCode,
        ),
      );
    });

    test('403: cal la contrasenya per vincular', () async {
      final backend = _Backend([_linkPasswordRequired]);
      await expectLater(
        backend.api.loginWithGoogle(idToken: 'tok'),
        _authError(
          message: 'i18n.googleLinkWrongPassword',
          status: 403,
          code: googleLinkPasswordCode,
        ),
      );
    });

    test('401, 503 i 503 sense termes', () async {
      final backend = _Backend([
        _json({'error': 'x'}, 401),
        _json({'error': 'x'}, 503),
        _json({'code': 'TERMS_NOT_CONFIGURED', 'error': 'x'}, 503),
      ]);
      await expectLater(
        backend.api.loginWithGoogle(idToken: 'tok'),
        _authError(message: 'i18n.googleTokenRejected', status: 401),
      );
      await expectLater(
        backend.api.loginWithGoogle(idToken: 'tok'),
        _authError(message: 'i18n.googleUnavailable', status: 503),
      );
      await expectLater(
        backend.api.loginWithGoogle(idToken: 'tok'),
        _authError(
          message: 'i18n.registerTermsUnavailable',
          status: 503,
          code: 'TERMS_NOT_CONFIGURED',
        ),
      );
    });
  });

  group('signInWithGoogle: errors i cancel·lació (tasca #317)', () {
    testWidgets('tancar el selector de Google no fa cap petició ni error', (
      tester,
    ) async {
      final backend = _Backend([]);
      final google = _FakeGoogle(token: null);
      final harness = _Harness();

      await harness.pump(
        tester,
        google: google,
        api: backend.api,
        session: _MemorySession(),
      );

      expect(harness.result, isFalse);
      expect(harness.error, isNull);
      expect(backend.posts, isEmpty);
      expect(google.signOuts, 1);
    });

    testWidgets('si Google falla, és un error per mostrar', (tester) async {
      final google = _FakeGoogle(error: const GoogleIdentityException());
      final harness = _Harness();

      await harness.pump(
        tester,
        google: google,
        api: _Backend([]).api,
        session: _MemorySession(),
      );

      expect(
        harness.error,
        isA<AuthApiException>().having(
          (e) => e.message,
          'message',
          'i18n.googleSignInFailed',
        ),
      );
      expect(google.signOuts, 1);
    });

    testWidgets('un error inesperat de Google també', (tester) async {
      final harness = _Harness();

      await harness.pump(
        tester,
        google: _FakeGoogle(error: Exception('PlatformException')),
        api: _Backend([]).api,
        session: _MemorySession(),
      );

      expect(
        harness.error,
        isA<AuthApiException>().having(
          (e) => e.message,
          'message',
          'i18n.googleSignInFailed',
        ),
      );
    });

    testWidgets('compte existent: desa la sessió', (tester) async {
      final session = _MemorySession();
      final google = _FakeGoogle();
      final harness = _Harness();

      await harness.pump(
        tester,
        google: google,
        api: _Backend([_json(_session('jwt-1'), 200)]).api,
        session: session,
      );

      expect(harness.result, isTrue);
      expect(session.token, 'jwt-1');
      expect(google.signOuts, 0);
    });

    testWidgets('un token rebutjat es llança i oblida el compte de Google', (
      tester,
    ) async {
      final google = _FakeGoogle();
      final session = _MemorySession();
      final harness = _Harness();

      await harness.pump(
        tester,
        google: google,
        api: _Backend([
          _json({'error': 'x'}, 401),
        ]).api,
        session: session,
      );

      expect(
        harness.error,
        isA<AuthApiException>().having(
          (e) => e.message,
          'message',
          'i18n.googleTokenRejected',
        ),
      );
      expect(session.token, isNull);
      expect(google.signOuts, 1);
    });

    testWidgets('compte amb el mateix correu: demana la contrasenya i el '
        'vincula', (tester) async {
      final backend = _Backend([
        _linkPasswordRequired,
        _linkPasswordRequired,
        _json(_session('jwt-4'), 200),
      ]);
      final session = _MemorySession();
      final harness = _Harness();

      await harness.pump(
        tester,
        google: _FakeGoogle(),
        api: backend.api,
        session: session,
      );

      expect(find.text('Ja tens un compte amb aquest correu'), findsOneWidget);
      // The first 403 is not an error: only the password is needed.
      expect(find.text('La contrasenya no és correcta.'), findsNothing);

      // Without a password, it is not sent.
      await tester.tap(find.byKey(const ValueKey('google-link-submit')));
      await tester.pumpAndSettle();
      expect(backend.posts, hasLength(1));

      await tester.enterText(
        find.byKey(const ValueKey('google-link-password')),
        'dolenta',
      );
      await tester.tap(find.byKey(const ValueKey('google-link-submit')));
      await tester.pumpAndSettle();
      expect(find.text('La contrasenya no és correcta.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('google-link-password')),
        'secret12',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(backend.posts.map((p) => p['password']), [
        null,
        'dolenta',
        'secret12',
      ]);
      expect(harness.result, isTrue);
      expect(session.token, 'jwt-4');
    });

    testWidgets('cancel·lar la contrasenya no entra', (tester) async {
      final google = _FakeGoogle();
      final harness = _Harness();

      await harness.pump(
        tester,
        google: google,
        api: _Backend([_linkPasswordRequired]).api,
        session: _MemorySession(),
      );
      await tester.tap(find.byKey(const ValueKey('google-link-cancel')));
      await tester.pumpAndSettle();

      expect(harness.result, isFalse);
      expect(harness.error, isNull);
      expect(google.signOuts, 1);
    });
  });

  group('GoogleUsernameScreen: primer accés (tasca #316)', () {
    testWidgets('tria el nom, accepta els termes i crea el compte', (
      tester,
    ) async {
      final backend = _Backend([
        _registrationRequired,
        _json(_session('jwt-5'), 201),
      ]);
      final session = _MemorySession();
      final harness = _Harness();

      await harness.pump(
        tester,
        google: _FakeGoogle(),
        api: backend.api,
        session: session,
      );

      expect(find.text("Tria el teu nom d'usuari"), findsOneWidget);

      // Without a name or terms nothing is sent.
      await tester.tap(find.byKey(const ValueKey('google-username-submit')));
      await tester.pumpAndSettle();
      expect(backend.posts, hasLength(1));

      await tester.enterText(
        find.byKey(const ValueKey('google-username')),
        'laia_cultura',
      );
      await tester.tap(find.byKey(const ValueKey('google-username-submit')));
      await tester.pumpAndSettle();
      expect(backend.posts, hasLength(1));

      await tester.tap(find.byKey(const ValueKey('register-terms')));
      await tester.tap(find.byKey(const ValueKey('google-username-submit')));
      await tester.pumpAndSettle();

      expect(backend.posts.last, {
        'idToken': 'google-id-token',
        'username': 'laia_cultura',
        'acceptedTermsVersion': 'v1',
      });
      expect(harness.result, isTrue);
      expect(session.token, 'jwt-5');
      expect(find.text("Tria el teu nom d'usuari"), findsNothing);
    });

    testWidgets('tornar enrere és una cancel·lació', (tester) async {
      final google = _FakeGoogle();
      final harness = _Harness();

      await harness.pump(
        tester,
        google: google,
        api: _Backend([_registrationRequired]).api,
        session: _MemorySession(),
      );
      // System or AppBar back button.
      tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
      await tester.pumpAndSettle();

      expect(harness.result, isFalse);
      expect(harness.error, isNull);
      expect(google.signOuts, 1);
    });

    testWidgets('nom ocupat: es mostra i es pot tornar a provar', (
      tester,
    ) async {
      final backend = _Backend([
        _registrationRequired,
        _json({'error': 'El username ja està ocupat'}, 409),
        _json(_session('jwt-6'), 201),
      ]);
      final harness = _Harness();

      await harness.pump(
        tester,
        google: _FakeGoogle(),
        api: backend.api,
        session: _MemorySession(),
      );
      await tester.enterText(
        find.byKey(const ValueKey('google-username')),
        'laia',
      );
      await tester.tap(find.byKey(const ValueKey('register-terms')));
      await tester.tap(find.byKey(const ValueKey('google-username-submit')));
      await tester.pumpAndSettle();

      expect(find.text('El username ja està ocupat'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('google-username')),
        'laia2',
      );
      await tester.tap(find.byKey(const ValueKey('google-username-submit')));
      await tester.pumpAndSettle();

      expect(backend.posts.last['username'], 'laia2');
      expect(harness.result, isTrue);
    });

    testWidgets('termes nous: cal tornar-los a acceptar', (tester) async {
      final backend = _Backend([
        _json({'code': termsVersionMismatchCode, 'error': 'x'}, 400),
        _json(_session('jwt-7'), 201),
      ]);
      final session = _MemorySession();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: GoogleUsernameScreen(
            idToken: 'tok',
            authApi: backend.api,
            authSession: session,
            userData: UserDataSync(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('google-username')),
        'laia',
      );
      await tester.tap(find.byKey(const ValueKey('register-terms')));
      backend.termsVersion = 'v2';
      await tester.tap(find.byKey(const ValueKey('google-username-submit')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('google-username-error')),
        findsOneWidget,
      );
      final checkbox = tester.widget<Checkbox>(
        find.byKey(const ValueKey('register-terms')),
      );
      expect(checkbox.value, isFalse);

      await tester.tap(find.byKey(const ValueKey('register-terms')));
      await tester.tap(find.byKey(const ValueKey('google-username-submit')));
      await tester.pumpAndSettle();

      expect(backend.posts.last['acceptedTermsVersion'], 'v2');
      expect(session.token, 'jwt-7');
    });

    testWidgets('si els termes no es carreguen, es pot tornar a provar', (
      tester,
    ) async {
      var fail = true;
      final api = AuthApi(
        baseUrl: _baseUrl,
        client: MockClient((request) async {
          if (fail) return http.Response('', 503);
          return _json({
            'version': 'v1',
            'url': 'https://example.org/termes',
          }, 200);
        }),
      );
      await tester.pumpWidget(
        LocalizedTestApp(
          home: GoogleUsernameScreen(idToken: 'tok', authApi: api),
        ),
      );
      await tester.pumpAndSettle();
      final checkbox = find.byKey(const ValueKey('register-terms'));
      expect(tester.widget<Checkbox>(checkbox).onChanged, isNull);

      fail = false;
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();

      expect(tester.widget<Checkbox>(checkbox).onChanged, isNotNull);
    });
  });
}

import 'dart:convert';

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/google_identity.dart';
import 'package:caliu/data/user_data_sync.dart';
import 'package:caliu/login_screen.dart';
import 'package:caliu/widgets/google_sign_in_flow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

const _baseUrl = 'http://127.0.0.1:3000';

/// Resposta del backend (#322) per a un compte bloquejat.
http.Response _blocked() => http.Response.bytes(
  utf8.encode(
    jsonEncode({
      'error': 'El compte està bloquejat',
      'code': 'ACCOUNT_BLOCKED',
    }),
  ),
  403,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

AuthApi _api(http.Response Function() respond) =>
    AuthApi(baseUrl: _baseUrl, client: MockClient((_) async => respond()));

Matcher _blockedError() => throwsA(
  isA<AuthApiException>()
      .having((e) => e.message, 'message', 'i18n.authAccountBlocked')
      .having((e) => e.statusCode, 'statusCode', 403)
      .having((e) => e.code, 'code', accountBlockedCode),
);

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
  int signOuts = 0;

  @override
  Future<String?> signIn() async => 'google-id-token';

  @override
  Future<void> signOut() async => signOuts++;
}

void main() {
  group('AuthApi: compte bloquejat (tasca #325)', () {
    test('el login amb contrasenya el distingeix', () async {
      await expectLater(
        _api(_blocked)
            .login(identifier: 'laia@example.org', password: 'secret12'),
        _blockedError(),
      );
    });

    test('un altre 403 del login continua sent un error genèric', () async {
      final api = _api(
        () => http.Response(jsonEncode({'error': 'Prohibit'}), 403),
      );
      await expectLater(
        api.login(identifier: 'laia@example.org', password: 'secret12'),
        throwsA(
          isA<AuthApiException>()
              .having((e) => e.code, 'code', isNull)
              .having((e) => e.statusCode, 'statusCode', 403),
        ),
      );
    });

    test('amb Google no es confon amb el 403 de vincular el compte', () async {
      await expectLater(
        _api(_blocked).loginWithGoogle(idToken: 'tok'),
        _blockedError(),
      );
    });
  });

  testWidgets('la pantalla de login mostra el compte bloquejat', (
    tester,
  ) async {
    final session = _MemorySession();
    await tester.pumpWidget(
      LocalizedTestApp(
        home: LoginScreen(
          authApi: _api(_blocked),
          authSession: session,
          userData: UserDataSync(),
          showForgotPassword: false,
        ),
      ),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'laia@example.org');
    await tester.enterText(fields.at(1), 'secret12');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login-account-blocked')), findsOneWidget);
    expect(find.textContaining('El teu compte està bloquejat'), findsOneWidget);
    expect(find.byIcon(Icons.block), findsOneWidget);
    expect(session.token, isNull);
    // La contrasenya no s'ha de tornar a provar.
    expect(
      tester.widget<TextFormField>(fields.at(1)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('amb Google: error de compte bloquejat, sense demanar '
      'contrasenya', (tester) async {
    final google = _FakeGoogle();
    Object? error;
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                try {
                  await signInWithGoogle(
                    context,
                    google: google,
                    authApi: _api(_blocked),
                    authSession: _MemorySession(),
                    userData: UserDataSync(),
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

    expect(find.byKey(const ValueKey('google-link')), findsNothing);
    expect(
      error,
      isA<AuthApiException>().having((e) => e.code, 'code', accountBlockedCode),
    );
    expect(google.signOuts, 1);
  });
}

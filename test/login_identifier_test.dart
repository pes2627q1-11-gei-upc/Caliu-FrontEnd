import 'dart:convert';

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/forgot_password_screen.dart';
import 'package:caliu/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

class _MemorySession implements AuthSessionStore {
  @override
  Future<String?> readToken() async => null;
  @override
  Future<void> saveToken(String token) async {}
  @override
  Future<void> clear() async {}
}

const _password = 'Exemple42';
const _authBody =
    '{"user":{"id":"u1","username":"Nuria_42",'
    '"email":"nuria@example.cat","preferences":[]},"token":"test-token",'
    '"tokenType":"Bearer","expiresIn":3600}';

void main() {
  for (final (input, field, value) in [
    ('  Nuria@example.cat  ', 'email', 'Nuria@example.cat'),
    ('  Nuria_42  ', 'identifier', 'Nuria_42'),
    ('nuria_42', 'identifier', 'nuria_42'),
    ('NURIA_42', 'identifier', 'NURIA_42'),
  ]) {
    test('AuthApi envia $input només com a $field', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/auth/login');
        expect(jsonDecode(request.body), {field: value, 'password': _password});
        return http.Response(_authBody, 200);
      });
      addTearDown(client.close);
      final result = await AuthApi(client: client)
          .login(identifier: input, password: _password);
      expect(result.token, 'test-token');
    });

    testWidgets('login envia $input com a $field', (tester) async {
      var requests = 0;
      final client = MockClient((request) async {
        requests++;
        expect(jsonDecode(request.body), {field: value, 'password': _password});
        // Avoids loading account data: the success flow is already covered in
        // widget_test.
        return http.Response('{}', 401);
      });
      addTearDown(client.close);
      await tester.pumpWidget(
        LocalizedTestApp(
          home: LoginScreen(
            authApi: AuthApi(client: client),
            authSession: _MemorySession(),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, input);
      await tester.enterText(find.byType(TextFormField).last, _password);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(requests, 1);
      expect(find.text('Credencials incorrectes'), findsOneWidget);
    });
  }

  for (final (input, message) in [
    ('   ', 'El nom d’usuari o correu és obligatori.'),
    ('nuria@', 'Introdueix un correu electrònic vàlid.'),
    ('nuria@example', 'Introdueix un correu electrònic vàlid.'),
  ]) {
    testWidgets('login rebutja localment "$input"', (tester) async {
      var requests = 0;
      final client = MockClient((_) async {
        requests++;
        return http.Response('{}', 401);
      });
      addTearDown(client.close);
      await tester.pumpWidget(
        LocalizedTestApp(
          home: LoginScreen(
            authApi: AuthApi(client: client),
            authSession: _MemorySession(),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, input);
      await tester.enterText(find.byType(TextFormField).last, _password);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(requests, 0);
    });
  }

  for (final status in [400, 401, 429]) {
    test('AuthApi conserva status $status i el missatge de login', () async {
      final client = MockClient(
        (_) async => http.Response('{"error":"Detall del servidor"}', status),
      );
      addTearDown(client.close);
      await expectLater(
        AuthApi(client: client)
            .login(identifier: 'nom invàlid!', password: _password),
        throwsA(
          isA<AuthApiException>()
              .having((error) => error.statusCode, 'status', status)
              .having(
                (error) => error.message,
                'message',
                status == 429
                    ? 'i18n.authTooManyAttempts'
                    : 'i18n.authIncorrectCredentials',
              ),
        ),
      );
    });

    for (final (language, credentials, rateLimit) in [
      (
        'ca',
        'Credencials incorrectes',
        'S’han fet massa intents. Espera una estona i torna-ho a provar.',
      ),
      (
        'es',
        'Credenciales incorrectas',
        'Se han realizado demasiados intentos. Espera un poco e inténtalo de nuevo.',
      ),
      (
        'en',
        'Incorrect credentials',
        'Too many attempts. Wait a little and try again.',
      ),
    ]) {
      testWidgets('login mostra $status en $language', (tester) async {
        final client = MockClient(
          (_) async => http.Response('{"error":"Detall del servidor"}', status),
        );
        addTearDown(client.close);
        await tester.pumpWidget(
          LocalizedTestApp(
            locale: Locale(language),
            home: LoginScreen(
              authApi: AuthApi(client: client),
              authSession: _MemorySession(),
            ),
          ),
        );
        await tester.enterText(
          find.byType(TextFormField).first,
          'nom invàlid!',
        );
        await tester.enterText(find.byType(TextFormField).last, _password);
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
        expect(
          find.text(status == 429 ? rateLimit : credentials),
          findsOneWidget,
        );
        expect(find.text('Detall del servidor'), findsNothing);
      });
    }
  }

  testWidgets('camp d’identitat amb teclat de text i icona neutra', (
    tester,
  ) async {
    await tester.pumpWidget(const LocalizedTestApp(home: LoginScreen()));
    final field = tester.widget<TextField>(find.byType(TextField).first);
    expect(field.keyboardType, TextInputType.text);
    expect(find.text('Nom d’usuari o correu'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
  });

  for (final (input, expected) in [
    ('  Nuria_42  ', ''),
    ('  nuria@example.cat  ', 'nuria@example.cat'),
  ]) {
    testWidgets('recuperació només rep correu des de $input', (tester) async {
      await tester.pumpWidget(
        const LocalizedTestApp(home: LoginScreen(showForgotPassword: true)),
      );
      await tester.enterText(find.byType(TextFormField).first, input);
      await tester.tap(find.text('He oblidat la contrasenya'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ForgotPasswordScreen>(find.byType(ForgotPasswordScreen))
            .initialEmail,
        expected,
      );
    });
  }
}

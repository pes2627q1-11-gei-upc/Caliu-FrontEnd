import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/register_screen.dart';
import 'package:caliu/widgets/terms_acceptance_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

/// Missatge d'error de la casella, en català (idioma dels tests).
const _termsRequired =
    'Has d’acceptar els termes d’ús i la política de privacitat per crear el compte.';

class _MemorySession implements AuthSessionStore {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

const _authJson =
    '{"user":{"id":"u1","username":"Nuria_42","email":"nuria@example.cat",'
    '"preferences":[]},"token":"test-token","tokenType":"Bearer",'
    '"expiresIn":3600}';

class _Setup {
  final session = _MemorySession();
  final requests = <http.Request>[];
  late final api = AuthApi(
    client: MockClient((request) async {
      requests.add(request);
      return http.Response(_authJson, 201);
    }),
    baseUrl: 'http://localhost:3000',
  );
}

Future<void> _fillForm(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'Nuria_42');
  await tester.enterText(fields.at(1), 'nuria@example.cat');
  await tester.enterText(fields.at(2), 'Exemple42');
  await tester.enterText(fields.at(3), 'Exemple42');
}

Future<void> _submit(WidgetTester tester) async {
  final button = find.widgetWithText(FilledButton, 'Crear compte');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  group('Termes obligatoris al registre (tasca #297)', () {
    testWidgets('sense acceptar els termes no es crea el compte', (
      tester,
    ) async {
      final setup = _Setup();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: RegisterScreen(authApi: setup.api, authSession: setup.session),
        ),
      );

      await _fillForm(tester);
      await _submit(tester);

      expect(find.text(_termsRequired), findsOneWidget);
      expect(setup.requests, isEmpty);
      expect(setup.session.token, isNull);
    });

    testWidgets('la casella comença desmarcada', (tester) async {
      final setup = _Setup();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: RegisterScreen(authApi: setup.api, authSession: setup.session),
        ),
      );

      final checkbox = tester.widget<Checkbox>(
        find.byKey(const ValueKey('register-terms')),
      );
      expect(checkbox.value, isFalse);
    });

    testWidgets('acceptant-los (tocant el text) es crea el compte', (
      tester,
    ) async {
      final setup = _Setup();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: RegisterScreen(authApi: setup.api, authSession: setup.session),
        ),
      );

      await _fillForm(tester);
      await _submit(tester);
      expect(find.text(_termsRequired), findsOneWidget);

      // Tocar el text també marca la casella, i l'error desapareix en enviar.
      final terms = find.textContaining('He llegit i accepto');
      await tester.ensureVisible(terms);
      await tester.pumpAndSettle();
      await tester.tap(terms);
      await tester.pump();
      await _submit(tester);

      expect(find.text(_termsRequired), findsNothing);
      expect(setup.requests.single.url.path, '/auth/register');
      expect(setup.session.token, 'test-token');
    });

    testWidgets('si es desmarca, torna a bloquejar el registre', (
      tester,
    ) async {
      final setup = _Setup();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: RegisterScreen(authApi: setup.api, authSession: setup.session),
        ),
      );

      await _fillForm(tester);
      final checkbox = find.byKey(const ValueKey('register-terms'));
      await tester.ensureVisible(checkbox);
      await tester.pumpAndSettle();
      await tester.tap(checkbox);
      await tester.pump();
      await tester.tap(checkbox);
      await tester.pump();
      await _submit(tester);

      expect(find.text(_termsRequired), findsOneWidget);
      expect(setup.requests, isEmpty);
    });

    testWidgets('amb la pantalla de termes, els enllaços l\'obren', (
      tester,
    ) async {
      var opened = 0;
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: Form(
              child: TermsAcceptanceField(onOpenTerms: (_) => opened++),
            ),
          ),
        ),
      );

      await tester.tapOnText(
        find.textRange.ofSubstring('política de privacitat'),
      );
      await tester.pump();

      expect(opened, 1);
      // Obrir els termes no els accepta.
      final checkbox = tester.widget<Checkbox>(
        find.byKey(const ValueKey('register-terms')),
      );
      expect(checkbox.value, isFalse);
    });

    testWidgets('en anglès, la casella i l\'error surten traduïts', (
      tester,
    ) async {
      final setup = _Setup();
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: const Locale('en'),
          home: RegisterScreen(authApi: setup.api, authSession: setup.session),
        ),
      );

      expect(find.textContaining('I have read and accept the'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('register-terms')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('register-terms')));
      await tester.pump();
      // Envia sense acceptar: el botó és el FilledButton del formulari.
      final button = find.byType(FilledButton);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'You must accept the terms of use and the privacy policy to create '
          'the account.',
        ),
        findsOneWidget,
      );
      expect(setup.requests, isEmpty);
    });
  });
}

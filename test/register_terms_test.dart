import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/register_screen.dart';
import 'package:caliu/widgets/terms_acceptance_field.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

/// Checkbox error message, in Catalan (the tests' language).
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

String _termsJson(String version) =>
    '{"version":"$version","url":"https://example.cat/termes-v$version.html"}';

const _notConfiguredJson =
    '{"error":"Versió de termes sense configurar",'
    '"code":"TERMS_NOT_CONFIGURED"}';

const _unavailable = 'No s’han pogut carregar els termes d’ús.';

const _mismatchJson =
    '{"error":"Cal acceptar la versió vigent dels termes",'
    '"code":"TERMS_VERSION_MISMATCH"}';

class _Setup {
  _Setup({this.termsVersions = const ['1.0'], this.mismatches = 0});

  /// Version returned by each GET /auth/terms call (the last one repeats);
  /// null responds 503 (terms not configured).
  final List<String?> termsVersions;

  /// How many sign-ups respond TERMS_VERSION_MISMATCH before accepting one.
  int mismatches;

  final session = _MemorySession();

  /// Sign-up requests (GET /auth/terms is counted separately).
  final requests = <http.Request>[];
  var termsFetches = 0;

  late final api = AuthApi(
    client: MockClient((request) async {
      if (request.url.path == '/auth/terms') {
        final index = termsFetches++;
        final version = termsVersions[index.clamp(0, termsVersions.length - 1)];
        return version == null
            ? http.Response(_notConfiguredJson, 503)
            : http.Response(_termsJson(version), 200);
      }
      requests.add(request);
      if (mismatches > 0) {
        mismatches--;
        return http.Response(_mismatchJson, 400);
      }
      return http.Response(_authJson, 201);
    }),
    baseUrl: 'http://localhost:3000',
  );

  String? sentVersion(int index) =>
      (jsonDecode(requests[index].body)
              as Map<String, dynamic>)['acceptedTermsVersion']
          as String?;
}

Future<void> _acceptTerms(WidgetTester tester) async {
  final checkbox = find.byKey(const ValueKey('register-terms'));
  await tester.ensureVisible(checkbox);
  await tester.pumpAndSettle();
  await tester.tap(checkbox);
  await tester.pump();
}

bool _termsAccepted(WidgetTester tester) => tester
    .widget<Checkbox>(find.byKey(const ValueKey('register-terms')))
    .value!;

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

      // Tapping the text also checks the box, and the error disappears on
      // submit.
      final terms = find.textContaining('He llegit i accepto');
      await tester.ensureVisible(terms);
      await tester.pumpAndSettle();
      await tester.tap(terms);
      await tester.pump();
      await _submit(tester);

      expect(find.text(_termsRequired), findsNothing);
      expect(setup.requests.single.url.path, '/auth/register');
      expect(setup.sentVersion(0), '1.0');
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
              child: TermsAcceptanceField(onOpenTerms: () => opened++),
            ),
          ),
        ),
      );

      await tester.tapOnText(
        find.textRange.ofSubstring('política de privacitat'),
      );
      await tester.pump();

      expect(opened, 1);
      // Opening the terms does not accept them.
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

      // Waits for the terms of GET /auth/terms: until then they cannot be
      // checked.
      await tester.pumpAndSettle();
      expect(find.textContaining('I have read and accept the'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('register-terms')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('register-terms')));
      await tester.pump();
      // Submits without accepting: the button is the form's FilledButton.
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

  group('Versió dels termes del backend', () {
    testWidgets('els enllaços obren la pàgina de GET /auth/terms', (
      tester,
    ) async {
      final setup = _Setup();
      final opened = <Uri>[];
      await tester.pumpWidget(
        LocalizedTestApp(
          home: RegisterScreen(
            authApi: setup.api,
            authSession: setup.session,
            openUrl: (url) async {
              opened.add(url);
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final terms = find.textContaining('He llegit i accepto');
      await tester.ensureVisible(terms);
      await tester.pumpAndSettle();
      await tester.tapOnText(find.textRange.ofSubstring('termes d’ús'));
      await tester.pumpAndSettle();

      expect(opened, [Uri.parse('https://example.cat/termes-v1.0.html')]);
      expect(setup.termsFetches, 1);
      expect(_termsAccepted(tester), isFalse);
    });

    for (final (language, link, page) in [
      ('es', 'términos de uso', 'terminos-v1.0.html'),
      ('en', 'terms of use', 'terms-v1.0.html'),
    ]) {
      testWidgets('en $language obre la pàgina $page', (tester) async {
        final setup = _Setup();
        final opened = <Uri>[];
        await tester.pumpWidget(
          LocalizedTestApp(
            locale: Locale(language),
            home: RegisterScreen(
              authApi: setup.api,
              authSession: setup.session,
              openUrl: (url) async {
                opened.add(url);
                return true;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final terms = find.textContaining(link);
        await tester.ensureVisible(terms);
        await tester.pumpAndSettle();
        await tester.tapOnText(find.textRange.ofSubstring(link));
        await tester.pumpAndSettle();

        expect(opened, [Uri.parse('https://example.cat/$page')]);
      });
    }

    testWidgets('si no es poden obrir, ho avisa', (tester) async {
      final setup = _Setup();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: RegisterScreen(
            authApi: setup.api,
            authSession: setup.session,
            openUrl: (_) async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final terms = find.textContaining('He llegit i accepto');
      await tester.ensureVisible(terms);
      await tester.pumpAndSettle();
      await tester.tapOnText(find.textRange.ofSubstring('termes d’ús'));
      await tester.pumpAndSettle();

      expect(
        find.text('No s’han pogut obrir els termes d’ús.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'si els termes han canviat, cal tornar-los a acceptar i envia la nova versió',
      (tester) async {
        final setup = _Setup(termsVersions: ['1.0', '2.0'], mismatches: 1);
        await tester.pumpWidget(
          LocalizedTestApp(
            home: RegisterScreen(
              authApi: setup.api,
              authSession: setup.session,
            ),
          ),
        );

        await _fillForm(tester);
        await _acceptTerms(tester);
        await _submit(tester);

        expect(setup.sentVersion(0), '1.0');
        expect(
          find.text(
            'Els termes d’ús s’han actualitzat. Revisa’ls i torna’ls a '
            'acceptar per crear el compte.',
          ),
          findsOneWidget,
        );
        expect(_termsAccepted(tester), isFalse);
        expect(setup.session.token, isNull);

        await _acceptTerms(tester);
        await _submit(tester);

        expect(setup.requests, hasLength(2));
        expect(setup.sentVersion(1), '2.0');
        expect(setup.session.token, 'test-token');
      },
    );

    testWidgets('sense termes carregats no es poden acceptar', (tester) async {
      final setup = _Setup(termsVersions: [null]);
      await tester.pumpWidget(
        LocalizedTestApp(
          home: RegisterScreen(authApi: setup.api, authSession: setup.session),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(_unavailable), findsOneWidget);
      await _fillForm(tester);
      await _acceptTerms(tester);
      expect(_termsAccepted(tester), isFalse);
      await _submit(tester);

      expect(setup.requests, isEmpty);
      expect(setup.termsFetches, 1);
      expect(setup.session.token, isNull);
    });

    testWidgets(
      'si el primer GET falla, el reintent no accepta els termes per si sol',
      (tester) async {
        final setup = _Setup(termsVersions: [null, '1.0']);
        await tester.pumpWidget(
          LocalizedTestApp(
            home: RegisterScreen(
              authApi: setup.api,
              authSession: setup.session,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _fillForm(tester);

        final retry = find.text('Tornar a provar');
        await tester.ensureVisible(retry);
        await tester.pumpAndSettle();
        await tester.tap(retry);
        await tester.pumpAndSettle();

        expect(setup.termsFetches, 2);
        expect(find.text(_unavailable), findsNothing);
        expect(_termsAccepted(tester), isFalse);

        // Without accepting the loaded terms, there is no sign-up.
        await _submit(tester);
        expect(find.text(_termsRequired), findsOneWidget);
        expect(setup.requests, isEmpty);

        await _acceptTerms(tester);
        await _submit(tester);

        expect(setup.requests, hasLength(1));
        expect(setup.sentVersion(0), '1.0');
        expect(setup.session.token, 'test-token');
      },
    );
  });
}

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/register_screen.dart';
import 'package:caliu/terms_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

class _MemorySession implements AuthSessionStore {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

RegisterScreen _registerScreen() => RegisterScreen(
  authApi: AuthApi(
    client: MockClient((_) async => http.Response('{}', 500)),
    baseUrl: 'http://localhost:3000',
  ),
  authSession: _MemorySession(),
);

Future<void> _tapLink(WidgetTester tester, String text) async {
  final link = find.textRange.ofSubstring(text);
  await tester.ensureVisible(find.textContaining('He llegit i accepto'));
  await tester.pumpAndSettle();
  await tester.tapOnText(link);
  await tester.pumpAndSettle();
}

void main() {
  group('Pantalla de termes i privacitat (tasca #298)', () {
    testWidgets('per defecte obre els termes d\'ús', (tester) async {
      await tester.pumpWidget(const LocalizedTestApp(home: TermsScreen()));

      expect(find.text('Termes i privacitat'), findsOneWidget);
      expect(find.byKey(const ValueKey('terms-of-use')), findsOneWidget);
      expect(find.text('1. Què és Caliu'), findsOneWidget);
      expect(find.byKey(const ValueKey('privacy-policy')), findsNothing);
    });

    testWidgets('es pot obrir directament a la política de privacitat', (
      tester,
    ) async {
      await tester.pumpWidget(
        const LocalizedTestApp(
          home: TermsScreen(initialSection: TermsSection.privacyPolicy),
        ),
      );

      expect(find.byKey(const ValueKey('privacy-policy')), findsOneWidget);
      expect(find.text('1. Responsable del tractament'), findsOneWidget);
    });

    testWidgets('es canvia de document amb les pestanyes', (tester) async {
      await tester.pumpWidget(const LocalizedTestApp(home: TermsScreen()));

      await tester.tap(find.text('Privacitat'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('privacy-policy')), findsOneWidget);
      expect(find.byKey(const ValueKey('terms-of-use')), findsNothing);
    });

    testWidgets('surt traduïda en castellà', (tester) async {
      await tester.pumpWidget(
        const LocalizedTestApp(locale: Locale('es'), home: TermsScreen()),
      );

      expect(find.text('Términos y privacidad'), findsOneWidget);
      expect(find.text('1. Qué es Caliu'), findsOneWidget);
    });

    testWidgets('surt traduïda en anglès', (tester) async {
      await tester.pumpWidget(
        const LocalizedTestApp(
          locale: Locale('en'),
          home: TermsScreen(initialSection: TermsSection.privacyPolicy),
        ),
      );

      expect(find.text('Terms and privacy'), findsOneWidget);
      expect(find.text('1. Data controller'), findsOneWidget);
    });

    testWidgets('l\'enllaç «termes d\'ús» del registre obre els termes', (
      tester,
    ) async {
      await tester.pumpWidget(LocalizedTestApp(home: _registerScreen()));

      await _tapLink(tester, 'termes d’ús');

      expect(find.byType(TermsScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('terms-of-use')), findsOneWidget);
    });

    testWidgets('llegir la privacitat no accepta els termes', (tester) async {
      await tester.pumpWidget(LocalizedTestApp(home: _registerScreen()));

      await _tapLink(tester, 'política de privacitat');
      expect(find.byKey(const ValueKey('privacy-policy')), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(TermsScreen), findsNothing);
      final checkbox = tester.widget<Checkbox>(
        find.byKey(const ValueKey('register-terms')),
      );
      expect(checkbox.value, isFalse);
    });
  });
}

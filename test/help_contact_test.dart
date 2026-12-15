import 'package:caliu/help/help_contact_screen.dart';
import 'package:caliu/help/help_facts.dart';
import 'package:caliu/help/help_screen.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

Future<AppLocalizations> _strings([String language = 'ca']) =>
    AppLocalizations.delegate.load(Locale(language));

String _body(Uri uri) => Uri.decodeComponent(
  uri.query
      .split('&')
      .singleWhere((part) => part.startsWith('body='))
      .substring(5),
);

/// Captures what the app copies to the clipboard.
List<String> _captureClipboard(WidgetTester tester) {
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return copied;
}

void main() {
  group('supportEmailUri', () {
    test('amb sessió, porta l’usuari, l’idioma i la plataforma', () async {
      final strings = await _strings();
      final uri = supportEmailUri(
        strings: strings,
        language: 'ca',
        platform: 'android',
        username: ' nuria_42 ',
      );
      expect(uri.scheme, 'mailto');
      expect(uri.path, HelpFacts.supportEmail);
      expect(uri.query, contains('subject=Ajuda%20amb%20Caliu'));
      expect(uri.query, isNot(contains('+')));
      final body = _body(uri);
      expect(body, contains('Usuari: nuria_42'));
      expect(body, contains('Idioma: ca · Plataforma: android'));
    });

    test('sense sessió, no diu cap usuari', () async {
      final uri = supportEmailUri(
        strings: await _strings('en'),
        language: 'en',
        platform: 'web',
      );
      final body = _body(uri);
      expect(body, isNot(contains('User:')));
      expect(body, contains('Language: en · Platform: web'));
    });
  });

  test('helpPlatformName distingeix la web i el sistema', () {
    expect(helpPlatformName(isWeb: true), 'web');
    expect(
      helpPlatformName(isWeb: false, platform: TargetPlatform.android),
      'android',
    );
    expect(helpPlatformName(isWeb: false, platform: TargetPlatform.iOS), 'iOS');
  });

  group('Pantalla de contacte', () {
    testWidgets('el menú obre el contacte amb l’usuari', (tester) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => openHelp(context, username: 'nuria_42'),
              child: const Text('obre'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('obre'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('help-section-contact')));
      await tester.pumpAndSettle();
      expect(find.byType(HelpContactScreen), findsOneWidget);
      expect(find.text('Necessites ajuda?'), findsOneWidget);
      expect(find.text(HelpFacts.supportEmail), findsOneWidget);
      expect(find.byKey(const ValueKey('help-contact-info')), findsOneWidget);
      expect(
        tester
            .widget<HelpContactScreen>(find.byType(HelpContactScreen))
            .username,
        'nuria_42',
      );
    });

    testWidgets('en tocar el correu, s’obre amb l’usuari', (tester) async {
      final opened = <Uri>[];
      await tester.pumpWidget(
        LocalizedTestApp(
          home: HelpContactScreen(
            username: 'nuria_42',
            platform: 'android',
            launcher: (uri) async {
              opened.add(uri);
              return true;
            },
          ),
        ),
      );
      final copied = _captureClipboard(tester);
      await tester.tap(find.byKey(const ValueKey('help-contact-email')));
      await tester.pumpAndSettle();

      expect(opened, hasLength(1));
      expect(_body(opened.single), contains('Usuari: nuria_42'));
      expect(copied, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    });

    for (final (name, launcher) in <(String, HelpLinkLauncher)>[
      ('no hi ha app de correu', (_) async => false),
      ('el sistema falla', (_) async => throw PlatformException(code: 'x')),
    ]) {
      testWidgets('si $name, copia l’adreça i ho avisa', (tester) async {
        await tester.pumpWidget(
          LocalizedTestApp(
            home: HelpContactScreen(launcher: launcher, platform: 'web'),
          ),
        );
        final copied = _captureClipboard(tester);
        await tester.tap(find.byKey(const ValueKey('help-contact-email')));
        await tester.pumpAndSettle();

        expect(copied, [HelpFacts.supportEmail]);
        expect(
          find.text(
            'No s\'ha pogut obrir el correu. Hem copiat l\'adreça: '
            '${HelpFacts.supportEmail}',
          ),
          findsOneWidget,
        );
      });
    }
  });
}

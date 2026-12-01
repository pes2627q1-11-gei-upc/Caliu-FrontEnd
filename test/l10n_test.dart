import 'package:flutter/material.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/resolve_app_locale.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _l10nHarness({required Locale locale, required Widget child}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    localeResolutionCallback: resolveAppLocale,
    home: child,
  );
}

void main() {
  testWidgets('tradueix navMap a ca, es i en', (tester) async {
    Future<void> expectNavMap(Locale locale, String expected) async {
      await tester.pumpWidget(
        _l10nHarness(
          locale: locale,
          child: Builder(
            builder: (context) => Text(AppLocalizations.of(context).navMap),
          ),
        ),
      );
      expect(find.text(expected), findsOneWidget);
    }

    await expectNavMap(const Locale('ca'), 'Mapa');
    await expectNavMap(const Locale('es'), 'Mapa');
    await expectNavMap(const Locale('en'), 'Map');
  });

  testWidgets('Locale fr cau a català', (tester) async {
    await tester.pumpWidget(
      _l10nHarness(
        locale: const Locale('fr'),
        child: Builder(
          builder: (context) => Text(AppLocalizations.of(context).navHome),
        ),
      ),
    );
    expect(find.text('Inici'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });

  test('resol null, regions i fallback sense dependre de l’ordre', () {
    const supported = [Locale('en'), Locale('es'), Locale('ca')];
    expect(resolveAppLocale(null, supported), const Locale('ca'));
    expect(resolveAppLocale(const Locale('fr'), supported), const Locale('ca'));
    expect(
      resolveAppLocale(const Locale('es', 'MX'), supported),
      const Locale('es'),
    );
    expect(
      resolveAppLocale(const Locale('en', 'US'), supported),
      const Locale('en'),
    );
  });

  for (final entry in {
    'ca': [
      'Inici',
      'Idioma',
      'Dispositiu',
      'No s’ha pogut desar l’idioma. Torna-ho a provar.',
    ],
    'es': [
      'Inicio',
      'Idioma',
      'Dispositivo',
      'No se ha podido guardar el idioma. Inténtalo de nuevo.',
    ],
    'en': [
      'Home',
      'Language',
      'Device',
      'Could not save the language. Please try again.',
    ],
  }.entries) {
    test('tradueix les claus del selector a ${entry.key}', () async {
      final l10n = await AppLocalizations.delegate.load(Locale(entry.key));
      expect(l10n.navHome, entry.value[0]);
      expect(l10n.languageTitle, entry.value[1]);
      expect(l10n.languageDevice, entry.value[2]);
      expect(l10n.languageSaveError, entry.value[3]);
    });
  }
}

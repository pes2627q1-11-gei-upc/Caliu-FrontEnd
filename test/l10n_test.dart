import 'package:flutter/material.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _l10nHarness({required Locale locale, required Widget child}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    localeResolutionCallback: (deviceLocale, supportedLocales) {
      if (deviceLocale != null) {
        for (final supported in supportedLocales) {
          if (supported.languageCode == deviceLocale.languageCode) {
            return supported;
          }
        }
      }
      return const Locale('ca');
    },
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
}

import 'package:caliu/data/locale_controller.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/resolve_app_locale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app({required LocaleController locales, required Widget home}) {
  return ListenableBuilder(
    listenable: locales,
    builder: (context, _) {
      return MaterialApp(
        locale: locales.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: resolveAppLocale,
        home: home,
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    final binding = TestWidgetsFlutterBinding.instance;
    binding.platformDispatcher.clearLocaleTestValue();
    binding.platformDispatcher.clearLocalesTestValue();
  });

  testWidgets('tria anglès i mostra Map i Profile', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final locales = LocaleController(preferences: prefs);
    await locales.load();

    await tester.pumpWidget(
      _app(
        locales: locales,
        home: Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            return Scaffold(
              body: Column(
                children: [
                  Text(l10n.navMap),
                  Text(l10n.navProfile),
                  TextButton(
                    onPressed: () => locales.setLocale(const Locale('en')),
                    child: const Text('pick-en'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('pick-en'));
    await tester.pumpAndSettle();

    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Mapa'), findsNothing);
  });

  testWidgets('Dispositiu segueix l’idioma del sistema', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final locales = LocaleController(preferences: prefs);
    await locales.load();
    await locales.setLocale(const Locale('en'));

    tester.platformDispatcher.localeTestValue = const Locale('es');
    tester.platformDispatcher.localesTestValue = const [Locale('es')];

    await tester.pumpWidget(
      _app(
        locales: locales,
        home: Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            return Scaffold(
              body: Column(
                children: [
                  Text(l10n.navHome),
                  Text(l10n.navMap),
                  Text(l10n.navProfile),
                  TextButton(
                    onPressed: () => locales.setLocale(null),
                    child: const Text('pick-device'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.text('pick-device'));
    await tester.pumpAndSettle();

    expect(locales.locale, isNull);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Mapa'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });
}

import 'package:flutter/material.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/resolve_app_locale.dart';

import 'data/avatar_controller.dart';
import 'data/favorite_alerts_controller.dart';
import 'data/favorites_controller.dart';
import 'data/locale_controller.dart';
import 'data/preferred_radius.dart';
import 'main_screen.dart';

Future<void> main() async {
  // Els controladors llegeixen el token de FlutterSecureStorage (platform
  // channels), que requereix el binding inicialitzat abans de runApp.
  WidgetsFlutterBinding.ensureInitialized();
  await LocaleController.shared.load();
  AvatarController.shared.load();
  FavoritesController.shared.load();
  // Radi d'activitat per defecte del mapa i la cerca (H.U #9).
  PreferredRadius.shared.load();
  if (favoriteAlertsAvailable) FavoriteAlertsController.shared.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.localeController});

  /// Per als tests; per defecte, [LocaleController.shared].
  final LocaleController? localeController;

  @override
  Widget build(BuildContext context) {
    final locales = localeController ?? LocaleController.shared;
    return ListenableBuilder(
      listenable: locales,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locales.locale,
          localeResolutionCallback: resolveAppLocale,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
            useMaterial3: true,
          ),
          home: const MainScreen(),
        );
      },
    );
  }
}

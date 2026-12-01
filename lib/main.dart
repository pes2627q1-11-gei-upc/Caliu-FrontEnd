import 'package:flutter/material.dart';
import 'package:caliu/l10n/app_localizations.dart';

import 'data/avatar_controller.dart';
import 'data/favorite_alerts_controller.dart';
import 'data/favorites_controller.dart';
import 'data/preferred_radius.dart';
import 'main_screen.dart';

void main() {
  // Els controladors llegeixen el token de FlutterSecureStorage (platform
  // channels), que requereix el binding inicialitzat abans de runApp.
  WidgetsFlutterBinding.ensureInitialized();
  AvatarController.shared.load();
  FavoritesController.shared.load();
  // Radi d'activitat per defecte del mapa i la cerca (H.U #9).
  PreferredRadius.shared.load();
  if (favoriteAlertsAvailable) FavoriteAlertsController.shared.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supportedLocales) {
        if (locale != null) {
          for (final supported in supportedLocales) {
            if (supported.languageCode == locale.languageCode) {
              return supported;
            }
          }
        }
        return const Locale('ca');
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

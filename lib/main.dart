import 'package:flutter/material.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/resolve_app_locale.dart';

import 'app_navigator.dart';
import 'data/locale_controller.dart';
import 'data/push_notifications.dart';
import 'deep_links.dart';
import 'data/user_data_sync.dart';
import 'main_screen.dart';
import 'widgets/initial_permissions_prompt.dart';

Future<void> main() async {
  // Els controladors llegeixen el token de FlutterSecureStorage (platform
  // channels), que requereix el binding inicialitzat abans de runApp.
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await LocaleController.shared.load();
  } catch (_) {
    // En arrencar, el controller comença amb locale == null.
    debugPrint('No s’ha pogut carregar l’idioma; se segueix el dispositiu.');
  }
  // Preferits, alertes, radi (H.U #9) i foto del compte desat (H.U #27).
  UserDataSync.shared.load();
  runApp(MyApp(push: PushNotificationService.shared));
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.localeController,
    this.home,
    this.push,
    this.eventScreen,
    this.chatScreen,
  });

  /// Pantalla inicial injectada als tests per evitar serveis de plataforma.
  final Widget? home;

  /// Per als tests; per defecte, [LocaleController.shared].
  final LocaleController? localeController;

  /// Notificacions push: tocar un recordatori obre la fitxa (tasca #273).
  /// Als tests és null, perquè no s'inicialitzi Firebase.
  final PushNotificationService? push;

  /// Fitxa que obre una notificació; els tests n'injecten una sense xarxa.
  final EventScreenBuilder? eventScreen;

  /// Xat que obre la notificació d'un missatge nou (#401); per als tests.
  final EventScreenBuilder? chatScreen;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Després del primer frame, perquè el navegador ja hi sigui si la
    // notificació és la que ha obert l'app.
    final push = widget.push;
    if (push != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => push.setOpenedHandler(
          (data) => openNotification(
            data,
            builder: widget.eventScreen ?? eventDetailScreen,
            chatBuilder: widget.chatScreen ?? eventChatDetailScreen,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locales = widget.localeController ?? LocaleController.shared;
    return ListenableBuilder(
      listenable: locales,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: appNavigatorKey,
          navigatorObservers: [initialPermissionsRouteObserver],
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
          home:
              widget.home ??
              const InitialPermissionsPrompt(child: MainScreen()),
          // Enllaços compartits oberts amb l'app instal·lada (#346).
          onGenerateRoute: deepLinkRoute,
        );
      },
    );
  }
}

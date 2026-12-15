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
  // Controllers read the token from FlutterSecureStorage (platform
  // channels), which requires the binding to be initialized before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await LocaleController.shared.load();
  } catch (_) {
    // On startup, the controller starts with locale == null.
    debugPrint('No s’ha pogut carregar l’idioma; se segueix el dispositiu.');
  }
  // Favorites, alerts, radius (H.U #9) and photo of the saved account (H.U
  // #27).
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

  /// Initial screen injected in tests to avoid platform services.
  final Widget? home;

  /// For tests; by default, [LocaleController.shared].
  final LocaleController? localeController;

  /// Push notifications: tapping a reminder opens the detail (task #273).
  /// In tests it is null, so Firebase is not initialized.
  final PushNotificationService? push;

  /// Detail opened by a notification; tests inject one without network.
  final EventScreenBuilder? eventScreen;

  /// Chat opened by a new message notification (#401); for tests.
  final EventScreenBuilder? chatScreen;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // After the first frame, so the navigator is already there if the
    // notification is the one that opened the app.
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
          // Shared links opened with the app installed (#346).
          onGenerateRoute: deepLinkRoute,
        );
      },
    );
  }
}

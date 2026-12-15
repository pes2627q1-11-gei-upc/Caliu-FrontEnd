import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/resolve_app_locale.dart';
import 'package:flutter/material.dart';

/// Harness with an explicit language for the tests that check Catalan texts.
class LocalizedTestApp extends MaterialApp {
  const LocalizedTestApp({
    super.key,
    super.home,
    super.builder,
    super.theme,
    super.routes = const {},
    super.navigatorKey,
    super.navigatorObservers = const [],
    super.initialRoute,
    super.onGenerateRoute,
    super.locale = const Locale('ca'),
  }) : super(
         localizationsDelegates: AppLocalizations.localizationsDelegates,
         supportedLocales: AppLocalizations.supportedLocales,
         localeResolutionCallback: resolveAppLocale,
       );
}

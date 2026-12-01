import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/resolve_app_locale.dart';
import 'package:flutter/material.dart';

/// Harness amb idioma explícit per als tests que comproven textos catalans.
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

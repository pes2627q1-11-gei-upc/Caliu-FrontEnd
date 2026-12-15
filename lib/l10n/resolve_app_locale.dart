import 'package:flutter/widgets.dart';

/// Picks a supported locale from the requested one; if there is none, Catalan.
Locale resolveAppLocale(Locale? locale, Iterable<Locale> supportedLocales) {
  if (locale != null) {
    for (final supported in supportedLocales) {
      if (supported.languageCode == locale.languageCode) {
        return supported;
      }
    }
  }
  return const Locale('ca');
}

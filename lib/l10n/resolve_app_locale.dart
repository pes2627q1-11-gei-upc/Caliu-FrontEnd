import 'package:flutter/widgets.dart';

/// Triï un locale suportat a partir del demanat; si no n'hi ha, català.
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

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get appTitle => 'Caliu';

  @override
  String get navHome => 'Inici';

  @override
  String get navMap => 'Mapa';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navChat => 'Xat';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageDevice => 'Dispositiu';

  @override
  String get languageSaveError =>
      'No s’ha pogut desar l’idioma. Torna-ho a provar.';
}

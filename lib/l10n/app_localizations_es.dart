// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Caliu';

  @override
  String get navHome => 'Inicio';

  @override
  String get navMap => 'Mapa';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navChat => 'Chat';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageDevice => 'Dispositivo';

  @override
  String get languageSaveError =>
      'No se ha podido guardar el idioma. Inténtalo de nuevo.';
}

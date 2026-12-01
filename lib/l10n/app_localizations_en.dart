// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Caliu';

  @override
  String get navHome => 'Home';

  @override
  String get navMap => 'Map';

  @override
  String get navProfile => 'Profile';

  @override
  String get navChat => 'Chat';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageDevice => 'Device';

  @override
  String get languageSaveError =>
      'Could not save the language. Please try again.';
}

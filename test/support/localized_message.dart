import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/default_app_localizations.dart';

/// Text català d’un codi local, amb null conservat per als tests d’estat.
String? displayedMessage(String? message) =>
    message == null ? null : localizeMessage(defaultAppLocalizations, message);

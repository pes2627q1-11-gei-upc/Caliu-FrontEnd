import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/default_app_localizations.dart';

/// Catalan text of a local code, keeping null for the state tests.
String? displayedMessage(String? message) =>
    message == null ? null : localizeMessage(defaultAppLocalizations, message);

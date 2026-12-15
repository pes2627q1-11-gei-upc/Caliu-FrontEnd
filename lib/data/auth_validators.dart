import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/default_app_localizations.dart';

import 'dart:convert';

class AuthValidators {
  static final RegExp _usernameCharacters = RegExp(
    r'^[\p{L}\p{N}._-]+$',
    unicode: true,
  );
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? username(String? value, {AppLocalizations? strings}) {
    strings ??= defaultAppLocalizations;
    final candidate = value?.trim() ?? '';
    if (candidate.isEmpty) return strings.authUsernameRequired;

    final length = candidate.runes.length;
    if (length < 3 || length > 30) {
      return strings.authUsernameLength;
    }
    if (!_usernameCharacters.hasMatch(candidate)) {
      return strings.authUsernameCharacters;
    }
    return null;
  }

  static String? email(String? value, {AppLocalizations? strings}) {
    strings ??= defaultAppLocalizations;
    final candidate = value?.trim() ?? '';
    if (candidate.isEmpty) return strings.authEmailRequired;
    if (candidate.length > 254 || !_emailPattern.hasMatch(candidate)) {
      return strings.authEmailInvalid;
    }
    return null;
  }

  static String? loginIdentifier(String? value, {AppLocalizations? strings}) {
    strings ??= defaultAppLocalizations;
    final candidate = value?.trim() ?? '';
    if (candidate.isEmpty) return strings.authIdentifierRequired;
    return candidate.contains('@') ? email(candidate, strings: strings) : null;
  }

  static String? password(String? value, {AppLocalizations? strings}) {
    strings ??= defaultAppLocalizations;
    final candidate = value ?? '';
    if (candidate.isEmpty || candidate.trim().isEmpty) {
      return strings.authPasswordRequired;
    }
    if (candidate.runes.length < 8) {
      return strings.authPasswordShort;
    }
    if (utf8.encode(candidate).length > 72) {
      return strings.authPasswordLong;
    }
    if (candidate.runes.any(
      (character) =>
          character < 0x20 || (character >= 0x7f && character <= 0x9f),
    )) {
      return strings.authPasswordControls;
    }
    return null;
  }

  static String? passwordConfirmation(
    String? value,
    String password, {
    AppLocalizations? strings,
  }) {
    strings ??= defaultAppLocalizations;
    if (value != password) return strings.authPasswordMismatch;
    return null;
  }
}

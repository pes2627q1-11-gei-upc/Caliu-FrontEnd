import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../login_screen.dart';
import 'login_prompt.dart';

/// Message the user sees on the login screen when reaching it from a heart.
const favoritesLoginNotice = 'i18n.favoritesLoginNotice';

/// Login screen opened from the favorites. Tests put a
/// fake one so as not to depend on the authentication API.
typedef FavoritesLoginBuilder = WidgetBuilder;

Widget _defaultLoginBuilder(BuildContext context) =>
    const LoginScreen(notice: favoritesLoginNotice);

/// Explains that a session is needed to manage favorites and, if the user
/// accepts, opens the login (task #191). Returns `true` if they signed in.
Future<bool> requestFavoritesLogin(
  BuildContext context, {
  FavoritesLoginBuilder? loginBuilder,
}) {
  final strings = AppLocalizations.of(context);
  return requestLogin(
    context,
    icon: Icons.favorite,
    title: strings.favoritesLoginDialogTitle,
    message: strings.favoritesLoginDialogBody,
    loginBuilder: loginBuilder ?? _defaultLoginBuilder,
  );
}

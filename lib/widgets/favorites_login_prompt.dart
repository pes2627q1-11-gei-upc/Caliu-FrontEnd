import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../login_screen.dart';
import 'login_prompt.dart';

/// Missatge que veu l'usuari a la pantalla de login quan hi arriba des d'un cor.
const favoritesLoginNotice = 'i18n.favoritesLoginNotice';

/// Pantalla de login que s'obre des dels preferits. Els tests en posen una
/// de falsa per no dependre de l'API d'autenticació.
typedef FavoritesLoginBuilder = WidgetBuilder;

Widget _defaultLoginBuilder(BuildContext context) =>
    const LoginScreen(notice: favoritesLoginNotice);

/// Explica que cal sessió per gestionar preferits i, si l'usuari accepta,
/// obre el login (tasca #191). Retorna `true` si ha iniciat sessió.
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

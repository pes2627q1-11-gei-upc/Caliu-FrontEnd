import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';

/// Generic dialog: explains why a session is needed and, if the user accepts,
/// opens [loginBuilder]. Returns `true` if they signed in. Used by the
/// favorites heart (task #191) and the «Hi aniré» button (task #242).
Future<bool> requestLogin(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required WidgetBuilder loginBuilder,
}) async {
  final navigator = Navigator.of(context);
  final strings = AppLocalizations.of(context);
  final wantsLogin = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(icon, color: CaliuColors.red),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(strings.favoritesNotNow),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          child: Text(strings.favoritesLoginAction),
        ),
      ],
    ),
  );
  if (wantsLogin != true) return false;

  final loggedIn = await navigator.push<bool>(
    MaterialPageRoute<bool>(builder: loginBuilder),
  );
  return loggedIn == true;
}

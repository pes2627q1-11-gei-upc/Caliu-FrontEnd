import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import '../data/auth_api.dart';
import '../data/auth_session.dart';
import '../data/google_identity.dart';
import '../data/user_data_sync.dart';
import '../google_username_screen.dart';

/// Entra amb Google (H.U #233, tasques #316 i #317).
///
/// 1. Demana el compte a [google]. Si l'usuari tanca el selector, retorna
///    `false` sense cap error (cancel·lació).
/// 2. Envia el token a `POST /auth/google` i desa la sessió.
/// 3. Si és el primer accés, obre [GoogleUsernameScreen]; si ja hi ha un
///    compte amb el mateix correu, demana la contrasenya per vincular-lo.
///    Tornar enrere en qualsevol dels dos passos també és una cancel·lació.
///
/// Retorna `true` si hi ha sessió. Qualsevol altre error es llança com a
/// [AuthApiException] amb un missatge per a [localizeMessage]. Si no s'ha
/// entrat, s'oblida el compte de Google perquè el proper intent torni a
/// preguntar quin.
Future<bool> signInWithGoogle(
  BuildContext context, {
  required GoogleIdentity google,
  AuthApi? authApi,
  AuthSessionStore? authSession,
  UserDataSync? userData,
  Future<bool> Function(Uri url)? openUrl,
}) async {
  final api = authApi ?? AuthApi();
  final session = authSession ?? AuthSession();
  var signedIn = false;
  try {
    final String? idToken;
    try {
      idToken = await google.signIn();
    } on GoogleIdentityException catch (error) {
      throw AuthApiException(error.message);
    } on Exception {
      throw const AuthApiException('i18n.googleSignInFailed');
    }
    if (idToken == null) return false;

    String? password;
    while (true) {
      try {
        final result = await api.loginWithGoogle(
          idToken: idToken,
          password: password,
        );
        try {
          await session.saveToken(result.token);
        } on Exception {
          throw const AuthApiException('i18n.loginSessionSaveError');
        }
        (userData ?? UserDataSync.shared).reload().ignore();
        return signedIn = true;
      } on AuthApiException catch (error) {
        if (!context.mounted) return false;
        if (error.code == googleRegistrationRequiredCode) {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) => GoogleUsernameScreen(
                idToken: idToken!,
                authApi: api,
                authSession: session,
                userData: userData,
                openUrl: openUrl,
              ),
            ),
          );
          return signedIn = created == true;
        }
        if (error.code != googleLinkPasswordCode) rethrow;
        password = await showDialog<String>(
          context: context,
          builder: (_) => GoogleLinkPasswordDialog(
            // El primer 403 només vol dir que cal la contrasenya.
            errorMessage: password == null ? null : error.message,
          ),
        );
        if (password == null) return false;
      }
    }
  } finally {
    if (!signedIn) await _forget(google);
  }
}

Future<void> _forget(GoogleIdentity google) async {
  try {
    await google.signOut();
  } on Exception {
    // No impedeix tornar-ho a provar.
  }
}

/// Ja hi ha un compte de Caliu amb el correu de Google: es demana la
/// contrasenya per vincular-los (tasca #317). Retorna la contrasenya, o null
/// si l'usuari cancel·la.
class GoogleLinkPasswordDialog extends StatefulWidget {
  const GoogleLinkPasswordDialog({super.key, this.errorMessage});

  /// Error de l'intent anterior (p. ex. contrasenya incorrecta).
  final String? errorMessage;

  @override
  State<GoogleLinkPasswordDialog> createState() =>
      _GoogleLinkPasswordDialogState();
}

class _GoogleLinkPasswordDialogState extends State<GoogleLinkPasswordDialog> {
  final _controller = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.isEmpty) return;
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final error = widget.errorMessage;
    return AlertDialog(
      key: const ValueKey('google-link'),
      title: Text(strings.googleLinkTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.googleLinkBody),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('google-link-password'),
            controller: _controller,
            obscureText: _obscure,
            autofocus: true,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: strings.loginPassword,
              border: const OutlineInputBorder(),
              errorText: error == null ? null : localizeMessage(strings, error),
              suffixIcon: IconButton(
                tooltip: _obscure
                    ? strings.registerShowPassword
                    : strings.registerHidePassword,
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('google-link-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.profileCancel),
        ),
        FilledButton(
          key: const ValueKey('google-link-submit'),
          onPressed: _submit,
          child: Text(strings.googleLinkSubmit),
        ),
      ],
    );
  }
}

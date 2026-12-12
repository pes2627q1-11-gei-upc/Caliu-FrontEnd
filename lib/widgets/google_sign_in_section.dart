import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../data/auth_api.dart';
import '../data/auth_session.dart';
import '../data/google_identity.dart';
import '../data/google_sign_in_identity.dart';
import '../data/user_data_sync.dart';
import '../theme/caliu_colors.dart';
import 'google_sign_in_button.dart';

/// Separador «o» i botó «Continua amb Google» de les pantalles de login i de
/// registre (H.U #233, tasca #315). No es mostra res si l'app no té el client
/// de Google.
class GoogleSignInSection extends StatelessWidget {
  const GoogleSignInSection({
    super.key,
    required this.identity,
    required this.enabled,
    required this.authApi,
    required this.authSession,
    required this.userData,
    required this.onSignedIn,
    required this.onError,
  });

  final GoogleIdentity? identity;
  final bool enabled;
  final AuthApi authApi;
  final AuthSessionStore authSession;
  final UserDataSync? userData;
  final VoidCallback onSignedIn;
  final ValueChanged<String> onError;

  @override
  Widget build(BuildContext context) {
    if (identity == null && !googleSignInConfigured) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  AppLocalizations.of(context).loginOr,
                  style: const TextStyle(color: CaliuColors.textMuted),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),
          GoogleSignInButton(
            identity: identity,
            enabled: enabled,
            authApi: authApi,
            authSession: authSession,
            userData: userData,
            onSignedIn: onSignedIn,
            onError: onError,
          ),
        ],
      ),
    );
  }
}

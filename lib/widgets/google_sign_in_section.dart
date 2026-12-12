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
///
/// Si l'usuari cancel·la el flux, mostra un avís sota el botó (tasca #317) i
/// ho diu a la pantalla ([onCancelled]) perquè n'amagui l'error. L'avís
/// desapareix quan comença un altre intent, quan hi ha un error o quan la
/// pantalla envia el formulari ([enabled] passa a `false`).
class GoogleSignInSection extends StatefulWidget {
  const GoogleSignInSection({
    super.key,
    required this.identity,
    required this.enabled,
    required this.authApi,
    required this.authSession,
    required this.userData,
    required this.onSignedIn,
    required this.onError,
    required this.onCancelled,
  });

  final GoogleIdentity? identity;
  final bool enabled;
  final AuthApi authApi;
  final AuthSessionStore authSession;
  final UserDataSync? userData;
  final VoidCallback onSignedIn;
  final ValueChanged<String> onError;
  final VoidCallback onCancelled;

  @override
  State<GoogleSignInSection> createState() => _GoogleSignInSectionState();
}

class _GoogleSignInSectionState extends State<GoogleSignInSection> {
  bool _cancelled = false;

  @override
  void didUpdateWidget(GoogleSignInSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled && !widget.enabled) _cancelled = false;
  }

  void _onError(String message) {
    setState(() => _cancelled = false);
    widget.onError(message);
  }

  void _onCancelled() {
    setState(() => _cancelled = true);
    widget.onCancelled();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.identity == null && !googleSignInConfigured) {
      return const SizedBox.shrink();
    }
    final strings = AppLocalizations.of(context);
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
                  strings.loginOr,
                  style: const TextStyle(color: CaliuColors.textMuted),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),
          GoogleSignInButton(
            identity: widget.identity,
            enabled: widget.enabled,
            authApi: widget.authApi,
            authSession: widget.authSession,
            userData: widget.userData,
            onSignedIn: widget.onSignedIn,
            onError: _onError,
            onCancelled: _onCancelled,
            onStarted: () => setState(() => _cancelled = false),
          ),
          if (_cancelled) ...[
            const SizedBox(height: 12),
            Row(
              key: const ValueKey('google-sign-in-cancelled'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 20,
                  color: CaliuColors.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.googleSignInCancelled,
                    style: const TextStyle(color: CaliuColors.textMuted),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

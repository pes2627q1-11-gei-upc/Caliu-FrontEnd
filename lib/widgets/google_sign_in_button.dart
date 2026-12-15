import 'dart:async';

import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/auth_api.dart';
import '../data/auth_session.dart';
import '../data/google_identity.dart';
import '../data/google_sign_in_identity.dart';
import '../data/user_data_sync.dart';
import '../theme/caliu_colors.dart';
import 'google_sign_in_flow.dart';
import 'google_web_button/google_web_button.dart';

/// «Continua amb Google» button of the login screen (H.U #233, task #315).
///
/// It opens the account picker and follows the [signInWithGoogle] flow
/// (first access, linking an account, errors). It is not shown if the app does
/// not have the Google client ([googleSignInConfigured]).
///
/// On the web, Google requires using its button: when the user signs in with
/// it, the token arrives through [webSignIns] and the same flow continues.
class GoogleSignInButton extends StatefulWidget {
  const GoogleSignInButton({
    super.key,
    required this.onSignedIn,
    required this.onError,
    this.onCancelled,
    this.onReauthenticate,
    this.onStarted,
    this.enabled = true,
    this.identity,
    this.authApi,
    this.authSession,
    this.userData,
    this.isWeb = kIsWeb,
    this.webSignIns,
    this.webButton = googleWebButton,
  });

  /// There is a session (existing, new or linked account).
  final VoidCallback onSignedIn;

  /// Return the credential only. Never log in or link an account in this mode.
  final ValueChanged<String>? onReauthenticate;

  /// Error message for `localizeMessage`.
  final ValueChanged<String> onError;

  /// The user cancelled the flow without signing in: they closed the picker or
  /// went back from the username or the password (task #317).
  final VoidCallback? onCancelled;

  /// Starts a Google sign-in attempt.
  final VoidCallback? onStarted;

  final bool enabled;

  /// For tests. By default, [GoogleSignInIdentity.shared] if the app has
  /// the Google client; otherwise, the button is not shown.
  final GoogleIdentity? identity;

  final AuthApi? authApi;
  final AuthSessionStore? authSession;
  final UserDataSync? userData;

  /// For web tests.
  final bool isWeb;

  /// Web: tokens of each sign-in with the Google button. By default,
  /// [GoogleSignInIdentity.webSignIns].
  final Stream<String>? webSignIns;

  /// Web: the Google button.
  final Widget Function() webButton;

  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  late final GoogleIdentity? _identity =
      widget.identity ??
      (googleSignInConfigured ? GoogleSignInIdentity.shared : null);

  bool _busy = false;
  StreamSubscription<String>? _webSubscription;
  Future<void>? _webReady;

  @override
  void initState() {
    super.initState();
    final identity = _identity;
    if (!widget.isWeb || identity == null) return;
    final shared = identity is GoogleSignInIdentity ? identity : null;
    _webReady = shared?.initialize() ?? Future<void>.value();
    final tokens = widget.webSignIns ?? shared?.webSignIns;
    _webSubscription = tokens?.listen(
      (token) => _run(_SignedInIdentity(token, identity)),
    );
  }

  @override
  void dispose() {
    _webSubscription?.cancel();
    super.dispose();
  }

  Future<void> _run(GoogleIdentity google) async {
    if (_busy || !widget.enabled) return;
    widget.onStarted?.call();
    setState(() => _busy = true);
    try {
      final reauthenticate = widget.onReauthenticate;
      if (reauthenticate != null) {
        final token = await google.signIn();
        if (mounted && widget.enabled && token != null && token.isNotEmpty) {
          reauthenticate(token);
        }
        return;
      }
      final signedIn = await signInWithGoogle(
        context,
        google: google,
        authApi: widget.authApi,
        authSession: widget.authSession,
        userData: widget.userData,
      );
      if (!mounted) return;
      if (signedIn) {
        widget.onSignedIn();
      } else {
        widget.onCancelled?.call();
      }
    } on GoogleIdentityException catch (error) {
      if (mounted) widget.onError(error.message);
    } on AuthApiException catch (error) {
      if (mounted) widget.onError(error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final identity = _identity;
    if (identity == null) return const SizedBox.shrink();
    if (widget.isWeb) {
      return FutureBuilder<void>(
        future: _webReady,
        builder: (context, snapshot) =>
            snapshot.connectionState == ConnectionState.done &&
                !snapshot.hasError
            ? Center(child: widget.webButton())
            : const SizedBox.shrink(),
      );
    }
    return OutlinedButton.icon(
      key: const ValueKey('google-sign-in'),
      onPressed: _busy || !widget.enabled ? null : () => _run(identity),
      style: OutlinedButton.styleFrom(
        foregroundColor: CaliuColors.maroonDeep,
        backgroundColor: Colors.white,
        side: BorderSide(color: CaliuColors.maroon.withValues(alpha: 0.3)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      icon: _busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text(
              'G',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4285F4),
              ),
            ),
      label: Text(AppLocalizations.of(context).googleContinue),
    );
  }
}

/// Web: the user has already signed in with the Google button and the token is
/// there.
class _SignedInIdentity implements GoogleIdentity {
  const _SignedInIdentity(this._token, this._google);

  final String _token;
  final GoogleIdentity _google;

  @override
  Future<String?> signIn() async => _token;

  @override
  Future<void> signOut() => _google.signOut();
}

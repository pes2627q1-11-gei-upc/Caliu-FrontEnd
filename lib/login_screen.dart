import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/auth_api.dart';
import 'data/auth_session.dart';
import 'data/auth_validators.dart';
import 'data/google_identity.dart';
import 'data/google_sign_in_identity.dart';
import 'data/user_data_sync.dart';
import 'data/password_reset_api.dart';
import 'forgot_password_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/google_sign_in_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.notice,
    this.authApi,
    this.authSession,
    this.userData,
    this.passwordResetApi,
    this.showForgotPassword = passwordResetAvailable,
    this.googleIdentity,
  });

  final String? notice;
  final AuthApi? authApi;
  final AuthSessionStore? authSession;

  /// Dades del compte a carregar en entrar. Per defecte, [UserDataSync.shared].
  final UserDataSync? userData;

  /// Per a "He oblidat la contrasenya"; per defecte, [createPasswordResetApi].
  final PasswordResetApi? passwordResetApi;

  /// Mostrar l'enllaç «He oblidat la contrasenya». Per defecte, només si el
  /// backend ja envia el correu ([passwordResetAvailable]).
  final bool showForgotPassword;

  /// Per als tests de «Continua amb Google» (tasca #315). Per defecte, el
  /// selector real si l'app té el client de Google; si no, no hi ha botó.
  final GoogleIdentity? googleIdentity;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthApi _authApi = widget.authApi ?? AuthApi();
  late final AuthSessionStore _authSession =
      widget.authSession ?? AuthSession();

  bool _isSubmitting = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  /// Avís després de canviar la contrasenya (tasca #174).
  String? _resetNotice;

  Future<void> _openForgotPassword() async {
    final identifier = _identifierController.text.trim();
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ForgotPasswordScreen(
          initialEmail: identifier.contains('@') ? identifier : '',
          api: widget.passwordResetApi,
        ),
      ),
    );
    if (changed == true && mounted) {
      setState(() {
        _passwordController.clear();
        _errorMessage = null;
        _resetNotice = 'i18n.loginPasswordChanged';
      });
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final result = await _authApi.login(
        identifier: _identifierController.text,
        password: _passwordController.text,
      );
      await _authSession.saveToken(result.token);
      // Preferits i preferències del compte que acaba d'entrar (#291).
      (widget.userData ?? UserDataSync.shared).reload().ignore();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        // Compte bloquejat (tasca #325): no cal tornar a provar la contrasenya.
        if (error.code == accountBlockedCode) _passwordController.clear();
        _isSubmitting = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'i18n.loginSessionSaveError';
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Text(AppLocalizations.of(context).loginTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        AppLocalizations.of(context).loginWelcome,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: CaliuColors.maroon,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context).loginIntro,
                        style: const TextStyle(color: CaliuColors.textMuted),
                      ),
                      if (widget.notice case final notice?) ...[
                        const SizedBox(height: 16),
                        _LoginNotice(message: notice),
                      ],
                      if (_resetNotice case final notice?) ...[
                        const SizedBox(height: 16),
                        _LoginNotice(message: notice),
                      ],
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _identifierController,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .loginIdentifier,
                          prefixIcon: const Icon(Icons.person_outline),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) => AuthValidators.loginIdentifier(
                          value,
                          strings: AppLocalizations.of(context),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) =>
                            _isSubmitting ? null : _login(),
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).loginPassword,
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? AppLocalizations.of(context).loginShowPassword
                                : AppLocalizations.of(context)
                                      .loginHidePassword,
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                        ),
                        validator: (value) => AuthValidators.password(
                          value,
                          strings: AppLocalizations.of(context),
                        ),
                      ),
                      if (widget.showForgotPassword)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _isSubmitting
                                ? null
                                : _openForgotPassword,
                            child: Text(
                              AppLocalizations.of(context).loginForgotPassword,
                            ),
                          ),
                        ),
                      if (_errorMessage case final message?) ...[
                        const SizedBox(height: 16),
                        _LoginError(
                          message: message,
                          blocked: message == 'i18n.authAccountBlocked',
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _isSubmitting ? null : _login,
                        style: FilledButton.styleFrom(
                          backgroundColor: CaliuColors.maroon,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(AppLocalizations.of(context).loginTitle),
                      ),
                      // Tasca #315: només si l'app té el client de Google.
                      _GoogleSection(
                        identity: widget.googleIdentity,
                        enabled: !_isSubmitting,
                        authApi: _authApi,
                        authSession: _authSession,
                        userData: widget.userData,
                        onSignedIn: () => Navigator.of(context).pop(true),
                        onError: (message) =>
                            setState(() => _errorMessage = message),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Separador «o» i el botó «Continua amb Google» (tasca #315). No es mostra
/// res si l'app no té el client de Google.
class _GoogleSection extends StatelessWidget {
  const _GoogleSection({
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

class _LoginError extends StatelessWidget {
  const _LoginError({required this.message, this.blocked = false});

  final String message;

  /// Compte bloquejat per un administrador (tasca #325).
  final bool blocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: blocked ? const ValueKey('login-account-blocked') : null,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CaliuColors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CaliuColors.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            blocked ? Icons.block : Icons.error_outline,
            color: CaliuColors.red,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              localizeMessage(AppLocalizations.of(context), message),
              style: const TextStyle(color: CaliuColors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginNotice extends StatelessWidget {
  const _LoginNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CaliuColors.maroon.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CaliuColors.maroon.withValues(alpha: 0.3)),
      ),
      child: Text(
        localizeMessage(AppLocalizations.of(context), message),
        style: const TextStyle(color: CaliuColors.maroon),
      ),
    );
  }
}

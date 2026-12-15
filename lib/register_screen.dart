import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/auth_api.dart';
import 'data/auth_session.dart';
import 'data/auth_validators.dart';
import 'data/google_identity.dart';
import 'data/user_data_sync.dart';
import 'theme/caliu_colors.dart';
import 'widgets/google_sign_in_section.dart';
import 'widgets/terms_loading.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    this.authApi,
    this.authSession,
    this.onOpenTerms,
    this.openUrl,
    this.userData,
    this.googleIdentity,
  });

  final AuthApi? authApi;
  final AuthSessionStore? authSession;

  /// Opens the text of the terms and privacy policy (task #298).
  /// By default, it opens the page returned by `GET /auth/terms`.
  final VoidCallback? onOpenTerms;

  /// Opens a URL outside the app. By default, [launchUrl]; tests
  /// pass their own.
  final Future<bool> Function(Uri url)? openUrl;

  /// Account data to load on sign-in. By default, [UserDataSync.shared].
  final UserDataSync? userData;

  /// For the «Continua amb Google» tests (task #315). By default, the
  /// real picker if the app has the Google client; otherwise, there is no
  /// button.
  final GoogleIdentity? googleIdentity;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TermsLoading<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  late final AuthApi _authApi = widget.authApi ?? AuthApi();
  late final AuthSessionStore _authSession =
      widget.authSession ?? AuthSession();

  bool _isSubmitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  String? _errorMessage;

  @override
  AuthApi get termsApi => _authApi;

  @override
  Future<bool> Function(Uri url)? get termsUrlOpener => widget.openUrl;

  @override
  void initState() {
    super.initState();
    loadTerms();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    final acceptedTermsVersion = this.acceptedTermsVersion;
    if (acceptedTermsVersion == null) {
      setState(() => _errorMessage = 'i18n.registerTermsRequired');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final result = await _authApi.register(
        username: _usernameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        acceptedTermsVersion: acceptedTermsVersion,
      );
      await _authSession.saveToken(result.token);
      // Favorites and preferences of the account that has just signed in
      // (#291).
      (widget.userData ?? UserDataSync.shared).reload().ignore();
      if (mounted) Navigator.of(context).pop(true);
    } on AuthApiException catch (error) {
      if (!mounted) return;
      if (error.code == termsVersionMismatchCode) {
        // There is a new version: it is loaded and must be accepted again.
        rejectTerms();
        loadTerms();
      }
      setState(() {
        _errorMessage = error.message;
        _isSubmitting = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'i18n.registerSessionSaveError';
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
        title: Text(AppLocalizations.of(context).registerTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [_registrationForm(context)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _registrationForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppLocalizations.of(context).registerWelcome,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: CaliuColors.maroon,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).registerIntro,
            style: const TextStyle(color: CaliuColors.textMuted),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _usernameController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).registerUsername,
              prefixIcon: const Icon(Icons.person_outline),
              border: const OutlineInputBorder(),
            ),
            validator: (value) => AuthValidators.username(
              value,
              strings: AppLocalizations.of(context),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).registerEmail,
              prefixIcon: const Icon(Icons.email_outlined),
              border: const OutlineInputBorder(),
            ),
            validator: (value) => AuthValidators.email(
              value,
              strings: AppLocalizations.of(context),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).registerPassword,
              helperText: AppLocalizations.of(context).registerPasswordHelp,
              prefixIcon: const Icon(Icons.lock_outline),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _obscurePassword
                    ? AppLocalizations.of(context).registerShowPassword
                    : AppLocalizations.of(context).registerHidePassword,
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
              ),
            ),
            validator: (value) => AuthValidators.password(
              value,
              strings: AppLocalizations.of(context),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _confirmationController,
            obscureText: _obscureConfirmation,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _isSubmitting ? null : _register(),
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).registerConfirmPassword,
              prefixIcon: const Icon(Icons.lock_outline),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _obscureConfirmation
                    ? AppLocalizations.of(context).registerShowPassword
                    : AppLocalizations.of(context).registerHidePassword,
                onPressed: () => setState(
                  () => _obscureConfirmation = !_obscureConfirmation,
                ),
                icon: Icon(
                  _obscureConfirmation
                      ? Icons.visibility
                      : Icons.visibility_off,
                ),
              ),
            ),
            validator: (value) => AuthValidators.passwordConfirmation(
              value,
              _passwordController.text,
              strings: AppLocalizations.of(context),
            ),
          ),
          const SizedBox(height: 12),
          // Only loaded terms can be accepted: which version is saved.
          termsSection(
            enabled: !_isSubmitting,
            onOpenTerms: widget.onOpenTerms,
          ),
          if (_errorMessage case final message?) ...[
            const SizedBox(height: 16),
            _RegistrationError(message: message),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _isSubmitting ? null : _register,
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
                : Text(AppLocalizations.of(context).registerTitle),
          ),
          // Task #315: the first access with Google creates the account (#316).
          GoogleSignInSection(
            identity: widget.googleIdentity,
            enabled: !_isSubmitting,
            authApi: _authApi,
            authSession: _authSession,
            userData: widget.userData,
            onSignedIn: () => Navigator.of(context).pop(true),
            onError: (message) => setState(() => _errorMessage = message),
            onCancelled: () => setState(() => _errorMessage = null),
          ),
        ],
      ),
    );
  }
}

class _RegistrationError extends StatelessWidget {
  const _RegistrationError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CaliuColors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CaliuColors.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: CaliuColors.red),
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

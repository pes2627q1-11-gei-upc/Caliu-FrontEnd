import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/auth_api.dart';
import 'data/auth_session.dart';
import 'data/auth_validators.dart';
import 'data/terms_url.dart';
import 'data/user_data_sync.dart';
import 'theme/caliu_colors.dart';
import 'widgets/terms_acceptance_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    this.authApi,
    this.authSession,
    this.onOpenTerms,
    this.openUrl,
    this.userData,
  });

  final AuthApi? authApi;
  final AuthSessionStore? authSession;

  /// Obre el text dels termes i la política de privacitat (tasca #298).
  /// Per defecte, obre la pàgina que retorna `GET /auth/terms`.
  final VoidCallback? onOpenTerms;

  /// Obre una URL fora de l'app. Per defecte, [launchUrl]; els tests en
  /// passen una de pròpia.
  final Future<bool> Function(Uri url)? openUrl;

  /// Dades del compte a carregar en entrar. Per defecte, [UserDataSync.shared].
  final UserDataSync? userData;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _termsKey = GlobalKey<FormFieldState<bool>>();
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

  /// Termes vigents (`GET /auth/terms`). Mentre no n'hi ha, no es poden
  /// acceptar.
  TermsInfo? _terms;
  bool _termsFailed = false;

  /// Versió que es va acceptar en marcar la casella; és la que s'envia.
  String? _acceptedTermsVersion;

  @override
  void initState() {
    super.initState();
    _loadTerms();
  }

  Future<void> _loadTerms() async {
    TermsInfo? terms;
    try {
      terms = await _authApi.fetchTerms();
    } on AuthApiException {
      terms = null;
    }
    if (!mounted) return;
    setState(() {
      _terms = terms;
      _termsFailed = terms == null;
      // Una versió diferent de l'acceptada s'ha de tornar a acceptar.
      if (terms?.version != _acceptedTermsVersion) _rejectTerms();
    });
  }

  void _retryTerms() {
    setState(() => _termsFailed = false);
    _loadTerms();
  }

  void _rejectTerms() {
    _acceptedTermsVersion = null;
    _termsKey.currentState?.didChange(false);
  }

  Future<void> _openTerms() async {
    final terms = _terms;
    // La pàgina en l'idioma de l'app: termes, terminos o terms (tasca #298).
    final languageCode = Localizations.localeOf(context).languageCode;
    final page = terms == null
        ? null
        : localizedTermsUrl(terms.url, languageCode);
    try {
      final open =
          widget.openUrl ??
          (url) => launchUrl(url, mode: LaunchMode.externalApplication);
      if (page != null && await open(page)) return;
    } on PlatformException {
      // El dispositiu no ha pogut obrir l'enllaç.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).registerTermsOpenError),
      ),
    );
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
    final acceptedTermsVersion = _acceptedTermsVersion;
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
      // Preferits i preferències del compte que acaba d'entrar (#291).
      (widget.userData ?? UserDataSync.shared).reload().ignore();
      if (mounted) Navigator.of(context).pop(true);
    } on AuthApiException catch (error) {
      if (!mounted) return;
      if (error.code == termsVersionMismatchCode) {
        // Hi ha una versió nova: es carrega i s'ha de tornar a acceptar.
        _rejectTerms();
        _loadTerms();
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
          // Obligatòria (RGPD, H.U #29): sense acceptar-la, el formulari no
          // valida i no es crea el compte (tasca #297).
          // Només es poden acceptar uns termes carregats: es desa quina versió.
          TermsAcceptanceField(
            key: _termsKey,
            enabled: !_isSubmitting && _terms != null,
            onChanged: (accepted) =>
                _acceptedTermsVersion = accepted ? _terms?.version : null,
            onOpenTerms: widget.onOpenTerms ?? _openTerms,
          ),
          if (_termsFailed)
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).registerTermsUnavailable,
                    style: const TextStyle(color: CaliuColors.red),
                  ),
                ),
                TextButton(
                  onPressed: _retryTerms,
                  child: Text(AppLocalizations.of(context).registerTermsRetry),
                ),
              ],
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

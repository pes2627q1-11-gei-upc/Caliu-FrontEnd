import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import 'data/auth_api.dart';
import 'data/auth_session.dart';
import 'data/auth_validators.dart';
import 'data/user_data_sync.dart';
import 'theme/caliu_colors.dart';
import 'widgets/terms_loading.dart';

/// First access with Google (H.U #233, task #316): the Google account does not
/// have a Caliu one yet, so a username must be chosen and the
/// terms accepted. `POST /auth/google` is repeated with the same token.
///
/// Returns `true` (with `Navigator.pop`) if the account was created and the
/// session is already saved.
class GoogleUsernameScreen extends StatefulWidget {
  const GoogleUsernameScreen({
    super.key,
    required this.idToken,
    this.authApi,
    this.authSession,
    this.userData,
    this.onOpenTerms,
    this.openUrl,
  });

  /// Google ID token that returned the 409 `GOOGLE_REGISTRATION_REQUIRED`.
  final String idToken;

  final AuthApi? authApi;
  final AuthSessionStore? authSession;

  /// Account data to load on sign-in. By default, [UserDataSync.shared].
  final UserDataSync? userData;

  /// Opens the terms text. By default, the `GET /auth/terms` page.
  final VoidCallback? onOpenTerms;

  /// Opens a URL outside the app (tests).
  final Future<bool> Function(Uri url)? openUrl;

  @override
  State<GoogleUsernameScreen> createState() => _GoogleUsernameScreenState();
}

class _GoogleUsernameScreenState extends State<GoogleUsernameScreen>
    with TermsLoading<GoogleUsernameScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  late final AuthApi _authApi = widget.authApi ?? AuthApi();
  late final AuthSessionStore _authSession =
      widget.authSession ?? AuthSession();

  bool _isSubmitting = false;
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
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    final version = acceptedTermsVersion;
    if (version == null) {
      setState(() => _errorMessage = 'i18n.registerTermsRequired');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final result = await _authApi.loginWithGoogle(
        idToken: widget.idToken,
        username: _usernameController.text,
        acceptedTermsVersion: version,
      );
      await _authSession.saveToken(result.token);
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
    final strings = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Text(strings.googleUsernameTitle),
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
                        strings.googleUsernameIntro,
                        style: const TextStyle(color: CaliuColors.textMuted),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        key: const ValueKey('google-username'),
                        controller: _usernameController,
                        enabled: !_isSubmitting,
                        autofocus: true,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: strings.registerUsername,
                          prefixIcon: const Icon(Icons.person_outline),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            AuthValidators.username(value, strings: strings),
                      ),
                      const SizedBox(height: 12),
                      termsSection(
                        enabled: !_isSubmitting,
                        onOpenTerms: widget.onOpenTerms,
                      ),
                      if (_errorMessage case final message?) ...[
                        const SizedBox(height: 16),
                        Text(
                          localizeMessage(strings, message),
                          key: const ValueKey('google-username-error'),
                          style: const TextStyle(color: CaliuColors.red),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        key: const ValueKey('google-username-submit'),
                        onPressed: _isSubmitting ? null : _submit,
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
                            : Text(strings.googleUsernameSubmit),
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

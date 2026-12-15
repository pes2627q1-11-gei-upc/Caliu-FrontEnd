import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/auth_api.dart';
import '../data/terms_url.dart';
import '../theme/caliu_colors.dart';
import 'terms_acceptance_field.dart';

/// Current terms for the screens that create an account: the sign-up and the
/// first access with Google (task #316).
///
/// It loads `GET /auth/terms`, only allows accepting loaded terms and
/// remembers which version was accepted ([acceptedTermsVersion]), which is the
/// one that must be sent to the backend.
mixin TermsLoading<T extends StatefulWidget> on State<T> {
  final termsFieldKey = GlobalKey<FormFieldState<bool>>();

  /// Current terms. While there are none, they cannot be accepted.
  TermsInfo? terms;
  bool termsFailed = false;

  /// Version accepted when checking the box; it is the one that is sent.
  String? acceptedTermsVersion;

  AuthApi get termsApi;

  /// Opens a URL outside the app. If null, [launchUrl].
  Future<bool> Function(Uri url)? get termsUrlOpener;

  Future<void> loadTerms() async {
    TermsInfo? loaded;
    try {
      loaded = await termsApi.fetchTerms();
    } on AuthApiException {
      loaded = null;
    }
    if (!mounted) return;
    setState(() {
      terms = loaded;
      termsFailed = loaded == null;
      // A version different from the accepted one must be accepted again.
      if (loaded?.version != acceptedTermsVersion) rejectTerms();
    });
  }

  void retryTerms() {
    setState(() => termsFailed = false);
    loadTerms();
  }

  void rejectTerms() {
    acceptedTermsVersion = null;
    termsFieldKey.currentState?.didChange(false);
  }

  Future<void> openTerms() async {
    final current = terms;
    final languageCode = Localizations.localeOf(context).languageCode;
    final page = current == null
        ? null
        : localizedTermsUrl(current.url, languageCode);
    try {
      final open =
          termsUrlOpener ??
          (url) => launchUrl(url, mode: LaunchMode.externalApplication);
      if (page != null && await open(page)) return;
    } on PlatformException {
      // The device could not open the link.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).registerTermsOpenError),
      ),
    );
  }

  /// Terms checkbox and, if they could not be loaded, the retry
  /// button.
  Widget termsSection({required bool enabled, VoidCallback? onOpenTerms}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Required (GDPR, H.U #29): without accepting it, the form does not
        // validate and the account is not created (task #297).
        TermsAcceptanceField(
          key: termsFieldKey,
          enabled: enabled && terms != null,
          onChanged: (accepted) =>
              acceptedTermsVersion = accepted ? terms?.version : null,
          onOpenTerms: onOpenTerms ?? openTerms,
        ),
        if (termsFailed)
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).registerTermsUnavailable,
                  style: const TextStyle(color: CaliuColors.red),
                ),
              ),
              TextButton(
                onPressed: retryTerms,
                child: Text(AppLocalizations.of(context).registerTermsRetry),
              ),
            ],
          ),
      ],
    );
  }
}

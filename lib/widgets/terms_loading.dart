import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/auth_api.dart';
import '../data/terms_url.dart';
import '../theme/caliu_colors.dart';
import 'terms_acceptance_field.dart';

/// Termes vigents per a les pantalles que creen un compte: el registre i el
/// primer accés amb Google (tasca #316).
///
/// Carrega `GET /auth/terms`, només deixa acceptar uns termes carregats i
/// recorda quina versió s'ha acceptat ([acceptedTermsVersion]), que és la que
/// s'ha d'enviar al backend.
mixin TermsLoading<T extends StatefulWidget> on State<T> {
  final termsFieldKey = GlobalKey<FormFieldState<bool>>();

  /// Termes vigents. Mentre no n'hi ha, no es poden acceptar.
  TermsInfo? terms;
  bool termsFailed = false;

  /// Versió que es va acceptar en marcar la casella; és la que s'envia.
  String? acceptedTermsVersion;

  AuthApi get termsApi;

  /// Obre una URL fora de l'app. Si és null, [launchUrl].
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
      // Una versió diferent de l'acceptada s'ha de tornar a acceptar.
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
      // El dispositiu no ha pogut obrir l'enllaç.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).registerTermsOpenError),
      ),
    );
  }

  /// Casella dels termes i, si no s'han pogut carregar, el botó de tornar-ho
  /// a provar.
  Widget termsSection({required bool enabled, VoidCallback? onOpenTerms}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Obligatòria (RGPD, H.U #29): sense acceptar-la, el formulari no
        // valida i no es crea el compte (tasca #297).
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

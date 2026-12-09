import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'theme/caliu_colors.dart';

/// Document que s'obre en primer lloc a [TermsScreen].
enum TermsSection { termsOfUse, privacyPolicy }

/// Text dels termes d'ús i de la política de privacitat (H.U #29, tasca
/// #298). Es mostren en dues pestanyes i s'obren des dels enllaços de la
/// casella del registre.
///
/// El text és a l'app (traduït a ca/es/en), de manera que no depèn del
/// backend.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key, this.initialSection = TermsSection.termsOfUse});

  final TermsSection initialSection;

  /// Obre la pantalla amb la pestanya de [section].
  static Future<void> open(BuildContext context, TermsSection section) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TermsScreen(initialSection: section),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return DefaultTabController(
      length: TermsSection.values.length,
      initialIndex: initialSection.index,
      child: Scaffold(
        backgroundColor: CaliuColors.beige,
        appBar: AppBar(
          backgroundColor: CaliuColors.maroonDeep,
          foregroundColor: Colors.white,
          title: Text(strings.termsScreenTitle),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: CaliuColors.amber,
            tabs: [
              Tab(text: strings.termsTabTermsOfUse),
              Tab(text: strings.termsTabPrivacy),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(
            children: [
              _TermsDocument(
                key: const ValueKey('terms-of-use'),
                sections: [
                  (strings.termsOfUse1Title, strings.termsOfUse1Body),
                  (strings.termsOfUse2Title, strings.termsOfUse2Body),
                  (strings.termsOfUse3Title, strings.termsOfUse3Body),
                  (strings.termsOfUse4Title, strings.termsOfUse4Body),
                  (strings.termsOfUse5Title, strings.termsOfUse5Body),
                  (strings.termsOfUse6Title, strings.termsOfUse6Body),
                  (strings.termsOfUse7Title, strings.termsOfUse7Body),
                ],
              ),
              _TermsDocument(
                key: const ValueKey('privacy-policy'),
                sections: [
                  (strings.termsPrivacy1Title, strings.termsPrivacy1Body),
                  (strings.termsPrivacy2Title, strings.termsPrivacy2Body),
                  (strings.termsPrivacy3Title, strings.termsPrivacy3Body),
                  (strings.termsPrivacy4Title, strings.termsPrivacy4Body),
                  (strings.termsPrivacy5Title, strings.termsPrivacy5Body),
                  (strings.termsPrivacy6Title, strings.termsPrivacy6Body),
                  (strings.termsPrivacy7Title, strings.termsPrivacy7Body),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un document: la versió i una llista d'apartats (títol, text).
class _TermsDocument extends StatelessWidget {
  const _TermsDocument({super.key, required this.sections});

  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SelectionArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Text(
                AppLocalizations.of(context).termsVersion,
                style: textTheme.bodySmall?.copyWith(
                  color: CaliuColors.textMuted,
                ),
              ),
              for (final (title, body) in sections) ...[
                const SizedBox(height: 20),
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    color: CaliuColors.maroon,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(body, style: const TextStyle(height: 1.45)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

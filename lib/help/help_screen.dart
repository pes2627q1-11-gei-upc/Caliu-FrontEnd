import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../help_guides_screen.dart';
import '../theme/caliu_colors.dart';
import 'help_faq_screen.dart';
import 'help_glossary_screen.dart';
import 'help_scaffold.dart';
import 'help_tutorial_screen.dart';

/// Seccions de l'Ajuda (HU #407). Una sola llista per al menú, la navegació i
/// els títols: afegir una secció és afegir-la aquí.
enum HelpSection {
  guides,
  faqs,
  glossary,
  tutorial;

  /// La secció amb aquest nom, o null si no existeix.
  static HelpSection? fromName(String? name) {
    for (final section in values) {
      if (section.name == name) return section;
    }
    return null;
  }

  IconData get icon => switch (this) {
    HelpSection.guides => Icons.explore_outlined,
    HelpSection.faqs => Icons.help_outline,
    HelpSection.glossary => Icons.list_alt,
    HelpSection.tutorial => Icons.lightbulb_outline,
  };

  String title(AppLocalizations strings) => switch (this) {
    HelpSection.guides => strings.helpGuidesTitle,
    HelpSection.faqs => strings.helpFaqsTitle,
    HelpSection.glossary => strings.helpGlossaryTitle,
    HelpSection.tutorial => strings.helpTutorialTitle,
  };

  Widget screen({String? faqId}) => switch (this) {
    HelpSection.guides => const HelpGuidesScreen(),
    HelpSection.faqs => HelpFaqScreen(initialFaqId: faqId),
    HelpSection.glossary => const HelpGlossaryScreen(),
    HelpSection.tutorial => const HelpTutorialScreen(),
  };
}

/// Obre l'Ajuda. Amb [section], obre directament aquella secció per sobre del
/// menú, de manera que el botó enrere hi torna. Amb [faqId], la pregunta surt
/// oberta.
Future<void> openHelp(
  BuildContext context, {
  HelpSection? section,
  String? faqId,
}) {
  final navigator = Navigator.of(context);
  final menu = navigator.push<void>(
    MaterialPageRoute(builder: (_) => const HelpMenuScreen()),
  );
  if (section == null) return menu;
  return navigator.push<void>(
    MaterialPageRoute(builder: (_) => section.screen(faqId: faqId)),
  );
}

/// Menú de l'Ajuda: una fila per secció.
class HelpMenuScreen extends StatelessWidget {
  const HelpMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return HelpScaffold(
      title: strings.helpTitle,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (final section in HelpSection.values) ...[
            ListTile(
              key: ValueKey('help-section-${section.name}'),
              leading: Icon(section.icon, color: CaliuColors.maroon),
              title: Text(
                section.title(strings),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: CaliuColors.maroonDeep,
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(
                context,
              ).push<void>(MaterialPageRoute(builder: (_) => section.screen())),
            ),
            const Divider(height: 1, color: CaliuColors.filterBorder),
          ],
        ],
      ),
    );
  }
}

/// Entrada «Ajuda» del perfil. Es veu amb sessió i sense.
class HelpEntryTile extends StatelessWidget {
  const HelpEntryTile({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ListTile(
      key: const Key('open-help'),
      leading: const Icon(Icons.help_outline),
      title: Text(strings.helpTitle),
      subtitle: Text(strings.helpEntrySubtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => openHelp(context),
    );
  }
}

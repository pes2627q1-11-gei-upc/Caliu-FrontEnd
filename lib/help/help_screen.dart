import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../help_guides_screen.dart';
import '../theme/caliu_colors.dart';
import 'help_contact_screen.dart';
import 'help_faq_screen.dart';
import 'help_glossary_screen.dart';
import 'help_scaffold.dart';
import 'help_tutorial_screen.dart';

/// Help sections (HU #407). A single list for the menu, the navigation and
/// the titles: adding a section means adding it here.
enum HelpSection {
  guides,
  faqs,
  glossary,
  tutorial,
  contact;

  /// The section with this name, or null if it does not exist.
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
    HelpSection.contact => Icons.chat_bubble_outline,
  };

  String title(AppLocalizations strings) => switch (this) {
    HelpSection.guides => strings.helpGuidesTitle,
    HelpSection.faqs => strings.helpFaqsTitle,
    HelpSection.glossary => strings.helpGlossaryTitle,
    HelpSection.tutorial => strings.helpTutorialTitle,
    HelpSection.contact => strings.helpContactTitle,
  };

  /// Section screen. [username] is the session one, if any, so
  /// the contact message already carries it.
  Widget screen({String? faqId, String? username}) => switch (this) {
    HelpSection.guides => const HelpGuidesScreen(),
    HelpSection.faqs => HelpFaqScreen(initialFaqId: faqId),
    HelpSection.glossary => const HelpGlossaryScreen(),
    HelpSection.tutorial => const HelpTutorialScreen(),
    HelpSection.contact => HelpContactScreen(username: username),
  };
}

/// Opens the Help. With [section], it opens that section directly on top of the
/// menu, so the back button returns to it. With [faqId], the question appears
/// open. With [username], the contact knows who is writing.
Future<void> openHelp(
  BuildContext context, {
  HelpSection? section,
  String? faqId,
  String? username,
}) {
  final navigator = Navigator.of(context);
  final menu = navigator.push<void>(
    MaterialPageRoute(builder: (_) => HelpMenuScreen(username: username)),
  );
  if (section == null) return menu;
  return navigator.push<void>(
    MaterialPageRoute(
      builder: (_) => section.screen(faqId: faqId, username: username),
    ),
  );
}

/// Help menu as a screen, for when it is opened from elsewhere (for
/// example, the notice of a failed check-in).
class HelpMenuScreen extends StatelessWidget {
  const HelpMenuScreen({super.key, this.username});

  /// Session username, if any.
  final String? username;

  @override
  Widget build(BuildContext context) {
    return HelpScaffold(
      title: AppLocalizations.of(context).helpTitle,
      body: HelpSectionList(username: username),
    );
  }
}

/// List of Help sections. It is the content of the profile's «Ajuda» tab
/// and of [HelpMenuScreen].
class HelpSectionList extends StatelessWidget {
  const HelpSectionList({super.key, this.username});

  /// Session username, if any.
  final String? username;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ListView(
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
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => section.screen(username: username),
              ),
            ),
          ),
          const Divider(height: 1, color: CaliuColors.filterBorder),
        ],
      ],
    );
  }
}

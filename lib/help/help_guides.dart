import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';
import 'help_facts.dart';

/// Un pas d'una guia.
typedef HelpGuideStep = ({String title, String description});

/// Guia d'ús (HU #412). Les guies [ordered] expliquen un procés i numeren els
/// passos; la resta expliquen conceptes i els marquen amb un punt.
class HelpGuide {
  const HelpGuide({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.steps,
    this.ordered = true,
  });

  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool ordered;
  final List<HelpGuideStep> steps;
}

/// Les guies en l'idioma de l'app i amb les xifres de [HelpFacts].
List<HelpGuide> helpGuides(AppLocalizations s) {
  HelpGuideStep step(String title, String description) =>
      (title: title, description: description);

  return [
    HelpGuide(
      id: 'find',
      icon: Icons.search,
      title: s.helpGuideFindTitle,
      subtitle: s.helpGuideFindSubtitle,
      steps: [
        step(s.helpGuideFindStep1Title, s.helpGuideFindStep1Body),
        step(s.helpGuideFindStep2Title, s.helpGuideFindStep2Body),
        step(s.helpGuideFindStep3Title, s.helpGuideFindStep3Body),
        step(s.helpGuideFindStep4Title, s.helpGuideFindStep4Body),
      ],
    ),
    HelpGuide(
      id: 'save',
      icon: Icons.favorite_border,
      title: s.helpGuideSaveTitle,
      subtitle: s.helpGuideSaveSubtitle,
      steps: [
        step(s.helpGuideSaveStep1Title, s.helpGuideSaveStep1Body),
        step(s.helpGuideSaveStep2Title, s.helpGuideSaveStep2Body),
        step(s.helpGuideSaveStep3Title, s.helpGuideSaveStep3Body),
        step(s.helpGuideSaveStep4Title, s.helpGuideSaveStep4Body),
      ],
    ),
    HelpGuide(
      id: 'going',
      icon: Icons.event_available,
      title: s.helpGuideGoingTitle,
      subtitle: s.helpGuideGoingSubtitle,
      steps: [
        step(s.helpGuideGoingStep1Title, s.helpGuideGoingStep1Body),
        step(s.helpGuideGoingStep2Title, s.helpGuideGoingStep2Body),
        step(
          s.helpGuideGoingStep3Title,
          s.helpGuideGoingStep3Body(HelpFacts.checkInRadiusMeters),
        ),
        step(s.helpGuideGoingStep4Title, s.helpGuideGoingStep4Body),
      ],
    ),
    HelpGuide(
      id: 'chat',
      icon: Icons.forum_outlined,
      title: s.helpGuideChatTitle,
      subtitle: s.helpGuideChatSubtitle,
      steps: [
        step(s.helpGuideChatStep1Title, s.helpGuideChatStep1Body),
        step(s.helpGuideChatStep2Title, s.helpGuideChatStep2Body),
        step(s.helpGuideChatStep3Title, s.helpGuideChatStep3Body),
        step(s.helpGuideChatStep4Title, s.helpGuideChatStep4Body),
      ],
    ),
    HelpGuide(
      id: 'assistant',
      icon: Icons.auto_awesome_outlined,
      ordered: false,
      title: s.helpGuideAssistantTitle,
      subtitle: s.helpGuideAssistantSubtitle,
      steps: [
        step(s.helpGuideAssistantStep1Title, s.helpGuideAssistantStep1Body),
        step(s.helpGuideAssistantStep2Title, s.helpGuideAssistantStep2Body),
        step(s.helpGuideAssistantStep3Title, s.helpGuideAssistantStep3Body),
        step(s.helpGuideAssistantStep4Title, s.helpGuideAssistantStep4Body),
      ],
    ),
    HelpGuide(
      id: 'achievements',
      icon: Icons.emoji_events_outlined,
      ordered: false,
      title: s.helpGuideAchievementsTitle,
      subtitle: s.helpGuideAchievementsSubtitle,
      steps: [
        step(
          s.helpGuideAchievementsStep1Title,
          s.helpGuideAchievementsStep1Body,
        ),
        step(
          s.helpGuideAchievementsStep2Title,
          s.helpGuideAchievementsStep2Body,
        ),
        step(
          s.helpGuideAchievementsStep3Title,
          s.helpGuideAchievementsStep3Body,
        ),
        step(
          s.helpGuideAchievementsStep4Title,
          s.helpGuideAchievementsStep4Body,
        ),
      ],
    ),
  ];
}

/// Color del marcador d'un pas: del groc del primer al vermell de l'últim, com
/// una petita barra de progrés.
Color guideStepColor(int index, int count) {
  final t = count <= 1 ? 0.0 : index / (count - 1);
  return Color.lerp(CaliuColors.amber, CaliuColors.red, t)!;
}

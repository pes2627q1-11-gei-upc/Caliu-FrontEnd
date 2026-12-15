import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'event_when.dart';
import 'share_links_api.dart';

/// A step of a Help usage guide (H.U #412).
class HelpGuideStep {
  const HelpGuideStep({required this.title, required this.description});

  /// Short title. In process guides, with the verb in the imperative.
  final String title;

  /// A sentence saying where the action is in the app.
  final String description;
}

/// A Help usage guide (H.U #412): icon, title, one-line subtitle and
/// the steps.
class HelpGuide {
  const HelpGuide({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.steps,
    this.ordered = true,
  });

  /// Stable identifier, independent of the language.
  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<HelpGuideStep> steps;

  /// Process guide (numbered steps 1..n) or concepts guide (bulleted steps).
  final bool ordered;
}

/// The 6 Help usage guides (task #414, H.U #412), in the language of
/// [strings].
///
/// Figures that may change come from the same constants the
/// app uses: the check-in radius and margin ([checkInRadiusMeters] and
/// [checkInGrace]) and the maximum events of a shared link
/// ([shareLinkMaxEvents]).
List<HelpGuide> helpGuides(AppLocalizations strings) => [
  HelpGuide(
    id: 'search',
    icon: Icons.search,
    title: strings.helpGuideSearchTitle,
    subtitle: strings.helpGuideSearchSubtitle,
    steps: [
      HelpGuideStep(
        title: strings.helpGuideSearchStep1Title,
        description: strings.helpGuideSearchStep1Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideSearchStep2Title,
        description: strings.helpGuideSearchStep2Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideSearchStep3Title,
        description: strings.helpGuideSearchStep3Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideSearchStep4Title,
        description: strings.helpGuideSearchStep4Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideSearchStep5Title,
        description: strings.helpGuideSearchStep5Body,
      ),
    ],
  ),
  HelpGuide(
    id: 'favorites',
    icon: Icons.favorite_border,
    title: strings.helpGuideFavoritesTitle,
    subtitle: strings.helpGuideFavoritesSubtitle,
    steps: [
      HelpGuideStep(
        title: strings.helpGuideFavoritesStep1Title,
        description: strings.helpGuideFavoritesStep1Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideFavoritesStep2Title,
        description: strings.helpGuideFavoritesStep2Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideFavoritesStep3Title,
        description: strings.helpGuideFavoritesStep3Body(shareLinkMaxEvents),
      ),
      HelpGuideStep(
        title: strings.helpGuideFavoritesStep4Title,
        description: strings.helpGuideFavoritesStep4Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideFavoritesStep5Title,
        description: strings.helpGuideFavoritesStep5Body,
      ),
    ],
  ),
  HelpGuide(
    id: 'going',
    icon: Icons.how_to_reg_outlined,
    title: strings.helpGuideGoingTitle,
    subtitle: strings.helpGuideGoingSubtitle,
    steps: [
      HelpGuideStep(
        title: strings.helpGuideGoingStep1Title,
        description: strings.helpGuideGoingStep1Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideGoingStep2Title,
        description: strings.helpGuideGoingStep2Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideGoingStep3Title,
        description: strings.helpGuideGoingStep3Body(
          checkInRadiusMeters,
          checkInGrace.inMinutes,
        ),
      ),
      HelpGuideStep(
        title: strings.helpGuideGoingStep4Title,
        description: strings.helpGuideGoingStep4Body,
      ),
    ],
  ),
  HelpGuide(
    id: 'event-chat',
    icon: Icons.forum_outlined,
    title: strings.helpGuideEventChatTitle,
    subtitle: strings.helpGuideEventChatSubtitle,
    ordered: false,
    steps: [
      HelpGuideStep(
        title: strings.helpGuideEventChatStep1Title,
        description: strings.helpGuideEventChatStep1Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideEventChatStep2Title,
        description: strings.helpGuideEventChatStep2Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideEventChatStep3Title,
        description: strings.helpGuideEventChatStep3Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideEventChatStep4Title,
        description: strings.helpGuideEventChatStep4Body,
      ),
    ],
  ),
  HelpGuide(
    id: 'assistant',
    icon: Icons.chat_bubble_outline,
    title: strings.helpGuideAssistantTitle,
    subtitle: strings.helpGuideAssistantSubtitle,
    ordered: false,
    steps: [
      HelpGuideStep(
        title: strings.helpGuideAssistantStep1Title,
        description: strings.helpGuideAssistantStep1Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideAssistantStep2Title,
        description: strings.helpGuideAssistantStep2Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideAssistantStep3Title,
        description: strings.helpGuideAssistantStep3Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideAssistantStep4Title,
        description: strings.helpGuideAssistantStep4Body,
      ),
    ],
  ),
  HelpGuide(
    id: 'achievements',
    icon: Icons.emoji_events_outlined,
    title: strings.helpGuideAchievementsTitle,
    subtitle: strings.helpGuideAchievementsSubtitle,
    ordered: false,
    steps: [
      HelpGuideStep(
        title: strings.helpGuideAchievementsStep1Title,
        description: strings.helpGuideAchievementsStep1Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideAchievementsStep2Title,
        description: strings.helpGuideAchievementsStep2Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideAchievementsStep3Title,
        description: strings.helpGuideAchievementsStep3Body,
      ),
      HelpGuideStep(
        title: strings.helpGuideAchievementsStep4Title,
        description: strings.helpGuideAchievementsStep4Body,
      ),
    ],
  ),
];

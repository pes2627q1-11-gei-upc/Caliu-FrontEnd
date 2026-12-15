import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'help_facts.dart';

/// A step of the quick tutorial (HU #426).
typedef TutorialStep = ({
  IconData icon,
  String title,
  String description,
  List<String> tips,
});

/// The 5 tutorial steps, with the figures from [HelpFacts].
List<TutorialStep> helpTutorial(AppLocalizations s) {
  return [
    (
      icon: Icons.waving_hand_outlined,
      title: s.helpTutorialWelcomeTitle,
      description: s.helpTutorialWelcomeBody,
      tips: [
        s.helpTutorialWelcomeTip1,
        s.helpTutorialWelcomeTip2,
        s.helpTutorialWelcomeTip3,
      ],
    ),
    (
      icon: Icons.explore_outlined,
      title: s.helpTutorialDiscoverTitle,
      description: s.helpTutorialDiscoverBody,
      tips: [
        s.helpTutorialDiscoverTip1,
        s.helpTutorialDiscoverTip2,
        s.helpTutorialDiscoverTip3,
      ],
    ),
    (
      icon: Icons.favorite_border,
      title: s.helpTutorialSaveTitle,
      description: s.helpTutorialSaveBody,
      tips: [
        s.helpTutorialSaveTip1,
        s.helpTutorialSaveTip2,
        s.helpTutorialSaveTip3,
      ],
    ),
    (
      icon: Icons.event_available,
      title: s.helpTutorialGoingTitle,
      description: s.helpTutorialGoingBody,
      tips: [
        s.helpTutorialGoingTip1,
        s.helpTutorialGoingTip2(HelpFacts.checkInRadiusMeters),
        s.helpTutorialGoingTip3,
      ],
    ),
    (
      icon: Icons.emoji_events_outlined,
      title: s.helpTutorialCommunityTitle,
      description: s.helpTutorialCommunityBody,
      tips: [
        s.helpTutorialCommunityTip1,
        s.helpTutorialCommunityTip2,
        s.helpTutorialCommunityTip3,
      ],
    ),
  ];
}

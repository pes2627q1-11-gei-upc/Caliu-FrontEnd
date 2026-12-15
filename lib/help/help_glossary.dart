import 'package:caliu/l10n/app_localizations.dart';

import 'help_facts.dart';
import 'help_text.dart';

/// A glossary term (HU #422). The name is exactly the one in the interface.
typedef HelpTerm = ({String term, String definition});

/// The terms in the app language, with the figures from [HelpFacts].
List<HelpTerm> helpGlossary(AppLocalizations s) {
  HelpTerm term(String name, String definition) =>
      (term: name, definition: definition);

  return [
    term(s.helpTermGoingName, s.helpTermGoingDefinition),
    term(
      s.helpTermCheckInName,
      s.helpTermCheckInDefinition(HelpFacts.checkInRadiusMeters),
    ),
    term(s.helpTermAchievementName, s.helpTermAchievementDefinition),
    term(s.helpTermSavedName, s.helpTermSavedDefinition),
    term(s.helpTermSharedLinkName, s.helpTermSharedLinkDefinition),
    term(s.helpTermEventChatName, s.helpTermEventChatDefinition),
    term(s.helpTermAssistantName, s.helpTermAssistantDefinition),
    term(s.helpTermForYouName, s.helpTermForYouDefinition),
    term(
      s.helpTermReminderName,
      s.helpTermReminderDefinition(HelpFacts.reminderLeadMinutes),
    ),
    term(s.helpTermCalendarName, s.helpTermCalendarDefinition),
    term(s.helpTermFollowName, s.helpTermFollowDefinition),
    term(
      s.helpTermGettingThereName,
      s.helpTermGettingThereDefinition(HelpFacts.mobilityArea),
    ),
    term(s.helpTermFinishedName, s.helpTermFinishedDefinition),
    term(s.helpTermAgendaName, s.helpTermAgendaDefinition),
    term(s.helpTermMapName, s.helpTermMapDefinition),
    term(s.helpTermFiltersName, s.helpTermFiltersDefinition),
    term(s.helpTermHistoryName, s.helpTermHistoryDefinition),
  ];
}

/// Terms containing [query] in the name or the definition, sorted
/// alphabetically ignoring case and accents.
List<HelpTerm> filterGlossary(List<HelpTerm> terms, String query) {
  final found = [
    for (final term in terms)
      if (helpTextMatches(term.term, query) ||
          helpTextMatches(term.definition, query))
        term,
  ];
  found.sort((a, b) => foldHelpText(a.term).compareTo(foldHelpText(b.term)));
  return found;
}

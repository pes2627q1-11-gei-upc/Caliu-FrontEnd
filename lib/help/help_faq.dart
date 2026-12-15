import 'package:caliu/l10n/app_localizations.dart';

import 'help_facts.dart';
import 'help_text.dart';

/// FAQ categories (HU #416).
enum FaqCategory { events, agenda, community, achievements, account, technical }

/// Visible name of each category.
String faqCategoryLabel(AppLocalizations strings, FaqCategory category) {
  return switch (category) {
    FaqCategory.events => strings.helpFaqCategoryEvents,
    FaqCategory.agenda => strings.helpFaqCategoryAgenda,
    FaqCategory.community => strings.helpFaqCategoryCommunity,
    FaqCategory.achievements => strings.helpFaqCategoryAchievements,
    FaqCategory.account => strings.helpFaqCategoryAccount,
    FaqCategory.technical => strings.helpFaqCategoryTechnical,
  };
}

/// A frequently asked question. The [id] is stable so other screens can
/// open it directly (e.g. the check-in opens [HelpFaqIds.checkIn]).
class HelpFaq {
  const HelpFaq({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
  });

  final String id;
  final FaqCategory category;
  final String question;
  final String answer;
}

/// Identifiers of the questions opened from other screens.
abstract final class HelpFaqIds {
  static const checkIn = 'check-in';
  static const mobility = 'mobility';
  static const location = 'location';
}

/// All the questions, in the app language and with the figures from
/// [HelpFacts].
List<HelpFaq> helpFaqs(AppLocalizations s) {
  HelpFaq faq(String id, FaqCategory category, String q, String a) =>
      HelpFaq(id: id, category: category, question: q, answer: a);
  const events = FaqCategory.events;
  const agenda = FaqCategory.agenda;
  const community = FaqCategory.community;
  const achievements = FaqCategory.achievements;
  const account = FaqCategory.account;
  const technical = FaqCategory.technical;

  return [
    faq('find', events, s.helpFaqFindQuestion, s.helpFaqFindAnswer),
    faq(
      HelpFaqIds.mobility,
      events,
      s.helpFaqMobilityQuestion,
      s.helpFaqMobilityAnswer(HelpFacts.mobilityArea),
    ),
    faq('finished', events, s.helpFaqFinishedQuestion, s.helpFaqFinishedAnswer),
    faq('data', events, s.helpFaqDataQuestion, s.helpFaqDataAnswer),
    faq('save', agenda, s.helpFaqSaveQuestion, s.helpFaqSaveAnswer),
    faq('going', agenda, s.helpFaqGoingQuestion, s.helpFaqGoingAnswer),
    faq(
      'reminders',
      agenda,
      s.helpFaqRemindersQuestion,
      s.helpFaqRemindersAnswer(
        HelpFacts.dayBeforeReminderHour,
        HelpFacts.reminderLeadMinutes,
        HelpFacts.allDayReminderHour,
      ),
    ),
    faq('calendar', agenda, s.helpFaqCalendarQuestion, s.helpFaqCalendarAnswer),
    faq('share', agenda, s.helpFaqShareQuestion, s.helpFaqShareAnswer),
    faq('chat', community, s.helpFaqChatQuestion, s.helpFaqChatAnswer),
    faq('follow', community, s.helpFaqFollowQuestion, s.helpFaqFollowAnswer),
    faq(
      'assistant',
      community,
      s.helpFaqAssistantQuestion,
      s.helpFaqAssistantAnswer,
    ),
    faq(
      HelpFaqIds.checkIn,
      achievements,
      s.helpFaqCheckInQuestion,
      s.helpFaqCheckInAnswer(
        HelpFacts.checkInRadiusMeters,
        HelpFacts.checkInMarginMinutes,
      ),
    ),
    faq(
      'achievements',
      achievements,
      s.helpFaqAchievementsQuestion,
      s.helpFaqAchievementsAnswer,
    ),
    faq(
      'language',
      account,
      s.helpFaqLanguageQuestion,
      s.helpFaqLanguageAnswer,
    ),
    faq(
      'password',
      account,
      s.helpFaqPasswordQuestion,
      s.helpFaqPasswordAnswer,
    ),
    faq(
      'notifications',
      account,
      s.helpFaqNotificationsQuestion,
      s.helpFaqNotificationsAnswer,
    ),
    faq('delete', account, s.helpFaqDeleteQuestion, s.helpFaqDeleteAnswer),
    faq(
      HelpFaqIds.location,
      technical,
      s.helpFaqLocationQuestion,
      s.helpFaqLocationAnswer,
    ),
    faq('push', technical, s.helpFaqPushQuestion, s.helpFaqPushAnswer),
    faq('slow', technical, s.helpFaqSlowQuestion, s.helpFaqSlowAnswer),
  ];
}

/// Questions of [category] (all if null) containing [query] in the
/// question or the answer, ignoring case and accents.
List<HelpFaq> filterFaqs(
  List<HelpFaq> faqs,
  FaqCategory? category,
  String query,
) {
  return [
    for (final faq in faqs)
      if ((category == null || faq.category == category) &&
          (helpTextMatches(faq.question, query) ||
              helpTextMatches(faq.answer, query)))
        faq,
  ];
}

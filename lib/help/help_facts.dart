import '../data/event_when.dart' as app;

/// Figures that appear in the help texts (HU #407 and #416).
///
/// They are the same rules the backend applies. If they change there, they only
/// need to be changed here: no help text has them written by hand.
abstract final class HelpFacts {
  /// Maximum distance to check in (`CHECK_IN_RADIUS_METERS`). It is the
  /// same constant used by the check-in button.
  static const checkInRadiusMeters = app.checkInRadiusMeters;

  /// Margin before the start and after the end to check in
  /// (`TIME_MARGIN_MS`).
  static const checkInMarginMinutes = 30;

  /// Lead time of the «Hi aniré» reminder (`REMINDER_LEAD_MINUTES`).
  static const reminderLeadMinutes = 60;

  /// Time of the reminder for all-day events
  /// (`ALL_DAY_REMINDER_HOUR`).
  static const allDayReminderHour = 9;

  /// Time of the day-before notification (`DAY_BEFORE_REMINDER_HOUR`).
  static const dayBeforeReminderHour = 18;

  /// Area where there is sustainable mobility data (WayGo).
  static const mobilityArea = 'Barcelona';

  /// Support address of the Caliu team.
  static const supportEmail = 'culturatcaliu@gmail.com';
}

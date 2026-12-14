import '../data/event_when.dart' as app;

/// Xifres que surten als textos d'ajuda (HU #407 i #416).
///
/// Són les mateixes regles que aplica el backend. Si allà canvien, només cal
/// tocar-les aquí: cap text d'ajuda les porta escrites a mà.
abstract final class HelpFacts {
  /// Distància màxima per fer check-in (`CHECK_IN_RADIUS_METERS`). És la
  /// mateixa constant que fa servir el botó de check-in.
  static const checkInRadiusMeters = app.checkInRadiusMeters;

  /// Marge abans de l'inici i després de la fi per fer check-in
  /// (`TIME_MARGIN_MS`).
  static const checkInMarginMinutes = 30;

  /// Antelació del recordatori «Hi aniré» (`REMINDER_LEAD_MINUTES`).
  static const reminderLeadMinutes = 60;

  /// Hora del recordatori dels esdeveniments de dia sencer
  /// (`ALL_DAY_REMINDER_HOUR`).
  static const allDayReminderHour = 9;

  /// Hora de l'avís del dia abans (`DAY_BEFORE_REMINDER_HOUR`).
  static const dayBeforeReminderHour = 18;

  /// Zona on hi ha dades de mobilitat sostenible (WayGo).
  static const mobilityArea = 'Barcelona';

  /// Adreça de suport de l'equip de Caliu.
  static const supportEmail = 'culturatcaliu@gmail.com';
}

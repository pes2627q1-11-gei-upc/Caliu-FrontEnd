import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';

import 'event.dart';

/// Data i horari de la fitxa i del text compartit, amb el mateix criteri.
String detailWhen(Event event, AppLocalizations strings) {
  final start = event.startDate?.toLocal();
  final schedule = event.schedule?.trim() ?? '';
  if (start == null) {
    return schedule.isEmpty ? strings.eventDatePending : schedule;
  }
  return strings.eventDetailsLine(
    localizedDay(start, strings, weekday: true),
    schedule.isEmpty ? localizedTime(start, strings) : schedule,
  );
}

/// Data de previsualització; la UI passa l’idioma actual, sense BuildContext.
String previewWhen(Event event, DateTime now, {AppLocalizations? strings}) {
  strings ??= defaultAppLocalizations;
  final start = event.startDate?.toLocal();
  if (start == null) return strings.eventDatePending;
  final end = event.endDate?.toLocal() ?? start;
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final startDay = DateTime(start.year, start.month, start.day);
  if (startDay.isBefore(today) && !end.isBefore(now)) {
    return strings.eventUntil(localizedDay(end, strings));
  }
  final day = startDay == today
      ? strings.eventToday
      : startDay == tomorrow
      ? strings.eventTomorrow
      : localizedDay(start, strings, weekday: true);
  final hasTime = start.hour != 0 || start.minute != 0;
  if (!hasTime) return day;
  return strings.eventDateTime(day, localizedTime(start, strings));
}

/// L'esdeveniment ja ha acabat a [now]. Es fa servir la data de fi (o la
/// d'inici si no n'hi ha). Si no té hora (00:00), dura tot aquell dia.
/// Sense cap data, només ha acabat si el backend l'ha arxivat (#285).
///
/// Les dates tenen prioritat sobre `archivedAt`: l'arxivat es fa un cop al
/// dia, i si l'agenda allarga un esdeveniment no es desarxiva fins a
/// l'execució següent.
bool eventHasEnded(Event event, DateTime now) {
  final end = (event.endDate ?? event.startDate)?.toLocal();
  if (end == null) return event.archivedAt != null;
  final endsAt = end.hour == 0 && end.minute == 0
      ? DateTime(end.year, end.month, end.day + 1)
      : end;
  return !endsAt.isAfter(now);
}

/// Ordena els esdeveniments posant primer els que encara no han acabat i
/// després els finalitzats (#288). Dins de cada grup es manté l'ordre
/// original (als preferits, el darrer guardat primer).
List<Event> upcomingFirst(List<Event> events, DateTime now) => [
  ...events.where((event) => !eventHasEnded(event, now)),
  ...events.where((event) => eventHasEnded(event, now)),
];

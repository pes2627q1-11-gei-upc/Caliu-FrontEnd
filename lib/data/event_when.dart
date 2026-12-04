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
/// Sense cap data, es considera que no ha acabat.
bool eventHasEnded(Event event, DateTime now) {
  final end = (event.endDate ?? event.startDate)?.toLocal();
  if (end == null) return false;
  final endsAt = end.hour == 0 && end.minute == 0
      ? DateTime(end.year, end.month, end.day + 1)
      : end;
  return !endsAt.isAfter(now);
}

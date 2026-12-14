import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';

import 'event.dart';
import 'madrid_time.dart';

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

/// Marge després de la fi en què el backend encara accepta el check-in
/// (`TIME_MARGIN_MS` de `domain/checkIn.js`).
const checkInGrace = Duration(minutes: 30);

/// Distància màxima a l'esdeveniment per fer check-in, en metres
/// (`CHECK_IN_RADIUS_METERS` de `domain/checkIn.js`). Es mostra als avisos
/// del check-in i a les guies d'ús (#414).
const checkInRadiusMeters = 200;

/// Fins quan es pot fer check-in (#397), amb el mateix criteri que el backend
/// (`checkInWindow` de `domain/checkIn.js`): la fi de l'esdeveniment més
/// [checkInGrace]. Si la fi és a les 00:00 (data sense hora), dura tot aquell
/// dia. Si no té fi o no és posterior a l'inici, no se sap quant dura i
/// s'admet fins al final del dia en què comença. Com al backend, els dies es
/// compten en hora de Barcelona, sigui quina sigui la zona del mòbil. Null si
/// no té cap data.
DateTime? checkInClosesAt(Event event) {
  final start = event.startDate ?? event.endDate;
  if (start == null) return null;
  final end = event.endDate;
  final hasDuration = end != null && end.isAfter(start);
  final last = madridWallClock(hasDuration ? end : start);
  final dateOnly = last.hour == 0 && last.minute == 0 && last.second == 0;
  final endsAt = hasDuration && !dateOnly
      ? end
      : utcFromMadrid(DateTime.utc(last.year, last.month, last.day + 1));
  return endsAt.add(checkInGrace);
}

/// Ordena els esdeveniments posant primer els que encara no han acabat i
/// després els finalitzats (#288). Dins de cada grup es manté l'ordre
/// original (als preferits, el darrer guardat primer).
List<Event> upcomingFirst(List<Event> events, DateTime now) => [
  ...events.where((event) => !eventHasEnded(event, now)),
  ...events.where((event) => eventHasEnded(event, now)),
];

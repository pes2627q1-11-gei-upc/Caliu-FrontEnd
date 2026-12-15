import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';

import 'event.dart';
import 'madrid_time.dart';

/// Date and schedule of the detail and of the shared text, with the same
/// criterion.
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

/// Preview date; the UI passes the current language, without BuildContext.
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

/// The event has already ended at [now]. The end date is used (or the
/// start date if there is none). If it has no time (00:00), it lasts that whole
/// day. Without any date, it has only ended if the backend has archived it
/// (#285).
///
/// Dates take priority over `archivedAt`: archiving happens once a
/// day, and if the agenda extends an event it is not unarchived until
/// the next run.
bool eventHasEnded(Event event, DateTime now) {
  final end = (event.endDate ?? event.startDate)?.toLocal();
  if (end == null) return event.archivedAt != null;
  final endsAt = end.hour == 0 && end.minute == 0
      ? DateTime(end.year, end.month, end.day + 1)
      : end;
  return !endsAt.isAfter(now);
}

/// Margin after the end during which the backend still accepts the check-in
/// (`TIME_MARGIN_MS` of `domain/checkIn.js`).
const checkInGrace = Duration(minutes: 30);

/// Maximum distance to the event to check in, in meters
/// (`CHECK_IN_RADIUS_METERS` of `domain/checkIn.js`). Shown in the check-in
/// notices and in the usage guides (#414).
const checkInRadiusMeters = 200;

/// Until when check-in is possible (#397), with the same criterion as the
/// backend (`checkInWindow` of `domain/checkIn.js`): the end of the event plus
/// [checkInGrace]. If the end is at 00:00 (date without time), it lasts that
/// whole day. If it has no end or it is not after the start, its duration is
/// unknown and it is allowed until the end of the day it starts. As in the
/// backend, days are counted in Barcelona time, whatever the phone's zone. Null
/// if it has no date.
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

/// Sorts the events putting first those that have not ended yet and
/// then the finished ones (#288). Within each group the original
/// order is kept (in favorites, the last saved first).
List<Event> upcomingFirst(List<Event> events, DateTime now) => [
  ...events.where((event) => !eventHasEnded(event, now)),
  ...events.where((event) => eventHasEnded(event, now)),
];

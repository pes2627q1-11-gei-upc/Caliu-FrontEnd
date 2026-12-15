import 'event.dart';
import 'madrid_time.dart';

/// Day components in Europe/Madrid, regardless of the phone's zone.
/// Same DST rule as Event.googleCalendarUri and the ingestion.
DateTime madridCalendarDay(DateTime instant) {
  final madrid = madridWallClock(instant);
  return DateTime(madrid.year, madrid.month, madrid.day);
}

/// Groups multi-day events, clipping them to the visible month and without
/// repeating an event if it is both a favorite and «Hi aniré».
Map<DateTime, List<Event>> calendarEventsByDay(
  List<Event> events,
  DateTime month,
) {
  final first = DateTime(month.year, month.month);
  final last = DateTime(month.year, month.month + 1, 0);
  final days = <DateTime, List<Event>>{};
  final seen = <String>{};
  final sorted = List<Event>.of(events)
    ..sort((a, b) {
      final order = (a.startDate ?? first).compareTo(b.startDate ?? first);
      return order == 0 ? a.id.compareTo(b.id) : order;
    });
  for (final event in sorted) {
    final start = event.startDate;
    if (start == null || !seen.add(event.id)) continue;
    var day = madridCalendarDay(start);
    var end = madridCalendarDay(event.endDate ?? start);
    if (day.isBefore(first)) day = first;
    if (end.isAfter(last)) end = last;
    while (!day.isAfter(end)) {
      days.putIfAbsent(day, () => []).add(event);
      // Advances by components; DST change days do not last 24 h.
      day = DateTime(day.year, day.month, day.day + 1);
    }
  }
  return days;
}

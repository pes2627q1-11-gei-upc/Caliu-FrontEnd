import 'event.dart';

/// Components del dia a Europe/Madrid, independentment de la zona del mòbil.
/// Mateixa regla de canvi d'hora que Event.googleCalendarUri i la ingesta.
DateTime madridCalendarDay(DateTime instant) {
  final utc = instant.toUtc();
  DateTime clockChange(int month) {
    final lastDay = DateTime.utc(utc.year, month + 1, 0, 1);
    return lastDay.subtract(Duration(days: lastDay.weekday % 7));
  }

  final summer = !utc.isBefore(clockChange(3)) && utc.isBefore(clockChange(10));
  final madrid = utc.add(Duration(hours: summer ? 2 : 1));
  return DateTime(madrid.year, madrid.month, madrid.day);
}

/// Agrupa actes de diversos dies, retallant-los al mes visible i sense
/// repetir un acte si és alhora preferit i «Hi aniré».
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
      // Avança per components; els dies del canvi d'hora no duren 24 h.
      day = DateTime(day.year, day.month, day.day + 1);
    }
  }
  return days;
}

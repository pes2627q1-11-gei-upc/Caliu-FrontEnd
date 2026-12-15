// Barcelona time (Europe/Madrid), regardless of the phone's zone: the
// one of the agenda data, of the synchronizer and of the backend
// (`domain/localTime.js`). EU DST rule: summer time
// (UTC+2) goes from the last Sunday of March to the last one of October, at
// 01:00 UTC.

/// Barcelona wall-clock time at instant [instant], as a UTC DateTime
/// with those components. For example, `2026-12-04T23:00:00Z` (00:00 on
/// 5 December in Barcelona) gives `DateTime.utc(2026, 12, 5)`.
DateTime madridWallClock(DateTime instant) {
  final utc = instant.toUtc();
  DateTime clockChange(int month) {
    final lastDay = DateTime.utc(utc.year, month + 1, 0, 1);
    return lastDay.subtract(Duration(days: lastDay.weekday % 7));
  }

  final summerTime =
      !utc.isBefore(clockChange(3)) && utc.isBefore(clockChange(10));
  return utc.add(Duration(hours: summerTime ? 2 : 1));
}

/// Instant of the Barcelona wall-clock time [wallClock] (components in a
/// UTC DateTime, like those of [madridWallClock]).
DateTime utcFromMadrid(DateTime wallClock) {
  for (final offset in [2, 1]) {
    final utc = wallClock.subtract(Duration(hours: offset));
    if (madridWallClock(utc) == wallClock) return utc;
  }
  // On the spring jump, a nonexistent hour is shifted one hour forward.
  return wallClock.subtract(const Duration(hours: 1));
}

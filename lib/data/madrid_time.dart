// Hora de Barcelona (Europe/Madrid), independentment de la zona del mòbil: la
// de les dades de l'agenda, la del sincronitzador i la del backend
// (`domain/localTime.js`). Regla de canvi d'hora de la UE: l'horari d'estiu
// (UTC+2) va de l'últim diumenge de març a l'últim d'octubre, a les 01:00 UTC.

/// Hora de rellotge de Barcelona a l'instant [instant], com un DateTime UTC
/// amb aquests components. Per exemple, `2026-12-04T23:00:00Z` (les 00:00 del
/// 5 de desembre a Barcelona) dona `DateTime.utc(2026, 12, 5)`.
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

/// Instant de l'hora de rellotge de Barcelona [wallClock] (components en un
/// DateTime UTC, com els de [madridWallClock]).
DateTime utcFromMadrid(DateTime wallClock) {
  for (final offset in [2, 1]) {
    final utc = wallClock.subtract(Duration(hours: offset));
    if (madridWallClock(utc) == wallClock) return utc;
  }
  // Al salt de primavera, una hora inexistent es desplaça una hora endavant.
  return wallClock.subtract(const Duration(hours: 1));
}

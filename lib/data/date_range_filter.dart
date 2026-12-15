/// Quick date filters for the search (US5): Avui, Demà and Cap de setmana.
///
/// The calculation is pure logic: it receives `now` as a parameter so it can be
/// tested with fixed dates. Dates are computed in the device's local time and
/// [EventQuery] sends them to the API converted to UTC.
enum DateRangeFilter {
  today,
  tomorrow,
  weekend;

  /// Interval [from, to] (both inclusive) corresponding to the filter.
  DateRange rangeFor(DateTime now) {
    switch (this) {
      case DateRangeFilter.today:
        return DateRange(now, _endOfDay(now));
      case DateRangeFilter.tomorrow:
        final tomorrow = DateTime(now.year, now.month, now.day + 1);
        return DateRange(tomorrow, _endOfDay(tomorrow));
      case DateRangeFilter.weekend:
        if (now.weekday == DateTime.sunday) {
          return DateRange(now, _endOfDay(now));
        }
        if (now.weekday == DateTime.saturday) {
          final sunday = DateTime(now.year, now.month, now.day + 1);
          return DateRange(now, _endOfDay(sunday));
        }
        final daysToSaturday = DateTime.saturday - now.weekday;
        final saturday = DateTime(
          now.year,
          now.month,
          now.day + daysToSaturday,
        );
        final sunday = DateTime(
          saturday.year,
          saturday.month,
          saturday.day + 1,
        );
        return DateRange(saturday, _endOfDay(sunday));
    }
  }

  static DateTime _endOfDay(DateTime day) =>
      DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
}

class DateRange {
  const DateRange(this.from, this.to);

  final DateTime from;
  final DateTime to;

  @override
  bool operator ==(Object other) =>
      other is DateRange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'DateRange($from → $to)';
}

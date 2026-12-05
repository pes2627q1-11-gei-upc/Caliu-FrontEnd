import 'package:caliu/data/calendar_dates.dart';
import 'package:caliu/data/event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el dia és el de Madrid, també a l’estiu i al canvi d’hora', () {
    for (final (instant, expected) in [
      (DateTime.utc(2026, 12, 3, 23), DateTime(2026, 12, 4)),
      (DateTime.utc(2026, 7, 3, 22), DateTime(2026, 7, 4)),
      (DateTime.utc(2026, 3, 28, 23), DateTime(2026, 3, 29)),
      (DateTime.utc(2026, 3, 29, 22), DateTime(2026, 3, 30)),
      (DateTime.utc(2026, 10, 24, 22), DateTime(2026, 10, 25)),
      (DateTime.utc(2026, 10, 25, 22), DateTime(2026, 10, 25)),
      (DateTime.utc(2026, 10, 25, 23), DateTime(2026, 10, 26)),
    ]) {
      expect(madridCalendarDay(instant), expected);
    }
  });

  test('retalla els actes llargs al mes i exclou els de fora del rang', () {
    final days = calendarEventsByDay([
      Event(
        id: 'llarg',
        title: 'Mostra',
        startDate: DateTime.utc(2026, 11, 1),
        endDate: DateTime.utc(2027, 2, 1),
      ),
      Event(
        id: 'abans',
        title: 'Abans',
        startDate: DateTime.utc(2026, 11, 30, 12),
      ),
      Event(
        id: 'després',
        title: 'Després',
        startDate: DateTime.utc(2026, 12, 31, 23),
      ),
      const Event(id: 'sense-data', title: 'Sense data'),
    ], DateTime(2026, 12));
    expect(days.length, 31);
    expect(days.keys.first, DateTime(2026, 12, 1));
    expect(days.keys.last, DateTime(2026, 12, 31));
    expect(days.values.every((events) => events.single.id == 'llarg'), isTrue);
  });

  test('ordena per data i id, i no duplica preferits + Hi aniré', () {
    final first = Event(
      id: 'a',
      title: 'Primer',
      startDate: DateTime.utc(2026, 12, 4, 9),
    );
    final second = Event(id: 'b', title: 'Segon', startDate: first.startDate);
    final third = Event(
      id: 'c',
      title: 'Tercer',
      startDate: DateTime.utc(2026, 12, 4, 18),
    );
    final days = calendarEventsByDay([
      third,
      second,
      first,
      third,
    ], DateTime(2026, 12));
    expect(days[DateTime(2026, 12, 4)]!.map((e) => e.id), ['a', 'b', 'c']);
  });

  test(
    'el febrer de traspàs i els actes sense fi ocupen els dies correctes',
    () {
      final days = calendarEventsByDay([
        Event(
          id: 'febrer',
          title: 'Mostra',
          startDate: DateTime.utc(2028, 2, 27, 23),
          endDate: DateTime.utc(2028, 3, 1, 12),
        ),
        Event(
          id: 'sense-fi',
          title: 'Concert',
          startDate: DateTime.utc(2028, 2, 28, 23),
        ),
      ], DateTime(2028, 2));
      expect(days.keys, [DateTime(2028, 2, 28), DateTime(2028, 2, 29)]);
      expect(days[DateTime(2028, 2, 29)]!.map((e) => e.id), [
        'febrer',
        'sense-fi',
      ]);
    },
  );

  test('un acte que travessa el canvi d’hora no perd cap dia', () {
    final days = calendarEventsByDay([
      Event(
        id: 'dst',
        title: 'Mostra',
        startDate: DateTime.utc(2026, 3, 27, 23),
        endDate: DateTime.utc(2026, 3, 30, 21, 59),
      ),
    ], DateTime(2026, 3));
    expect(days.keys, [
      DateTime(2026, 3, 28),
      DateTime(2026, 3, 29),
      DateTime(2026, 3, 30),
    ]);
  });
}

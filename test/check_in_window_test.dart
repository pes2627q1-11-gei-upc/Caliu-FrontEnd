import 'dart:convert';

import 'package:caliu/data/event.dart';
import 'package:caliu/data/event_when.dart';
import 'package:caliu/event_detail_screen.dart';
import 'package:caliu/widgets/check_in_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

// #397: el botó de check-in surt durant la mateixa franja que accepta el
// backend (`checkInWindow` de domain/checkIn.js), que compta els dies en hora
// de Barcelona. Totes les dates són instants UTC, com les de l'API, perquè el
// resultat no depengui de la zona del mòbil (a la CI és UTC).

DateTime _utc(String iso) => DateTime.parse(iso);

final _start = _utc('2026-12-05T18:00:00Z'); // 19:00 a Barcelona
// Mitjanit del 6 de desembre a Barcelona (UTC+1) més el marge de 30 min.
final _closesAtMidnight = _utc('2026-12-05T23:30:00Z');

Event _event({DateTime? start, DateTime? end}) =>
    Event(id: 'e', title: 'Concert', startDate: start ?? _start, endDate: end);

Future<void> _pumpDetail(
  WidgetTester tester, {
  required DateTime now,
  DateTime? start,
  DateTime? end,
}) async {
  final body = jsonEncode({
    'id': 'event-1',
    'title': 'Concert a la plaça',
    'startDate': (start ?? _start).toIso8601String(),
    if (end != null) 'endDate': end.toIso8601String(),
  });
  await http.runWithClient(() async {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: EventDetailScreen(eventId: 'event-1', now: now),
      ),
    );
    await tester.pumpAndSettle();
  }, () => MockClient((_) async => http.Response(body, 200)));
}

void main() {
  group('checkInClosesAt', () {
    test('amb una fi real, tanca 30 min després de la fi', () {
      final end = _utc('2026-12-05T20:00:00Z');
      expect(checkInClosesAt(_event(end: end)), end.add(checkInGrace));
    });

    test('sense fi, o igual a l’inici, tanca al final del dia (#397)', () {
      expect(checkInClosesAt(_event()), _closesAtMidnight);
      expect(checkInClosesAt(_event(end: _start)), _closesAtMidnight);
      expect(
        checkInClosesAt(
          _event(end: _start.subtract(const Duration(minutes: 1))),
        ),
        _closesAtMidnight,
      );
    });

    test('la fi a les 00:00 de Barcelona (en UTC, les 23:00 del dia abans) '
        'compta tot aquell dia, com al backend', () {
      // Exposició de diversos dies que acaba el 5 de desembre (data sense hora).
      final multiDay = _event(
        start: _utc('2026-12-02T23:00:00Z'),
        end: _utc('2026-12-04T23:00:00Z'),
      );
      expect(checkInClosesAt(multiDay), _closesAtMidnight);
    });

    test('a l’estiu, el final del dia és a les 22:00 UTC (UTC+2)', () {
      final summer = _event(start: _utc('2026-07-10T17:00:00Z'));
      expect(checkInClosesAt(summer), _utc('2026-07-10T22:30:00Z'));
    });

    test('sense cap data, null', () {
      expect(checkInClosesAt(const Event(id: 'x', title: 'x')), isNull);
    });
  });

  group('la fitxa mostra el botó durant la franja del backend (#397)', () {
    for (final (name, end) in [
      ('sense data de fi', null),
      ('amb la fi igual a l’inici', _start),
    ]) {
      testWidgets('$name, el botó surt a mig esdeveniment', (tester) async {
        // 21:00 a Barcelona.
        await _pumpDetail(tester, now: _utc('2026-12-05T20:00:00Z'), end: end);
        expect(find.byType(CheckInButton), findsOneWidget);
      });

      testWidgets('$name, l’endemà ja no surt', (tester) async {
        // 09:00 del 6 de desembre a Barcelona.
        await _pumpDetail(tester, now: _utc('2026-12-06T08:00:00Z'), end: end);
        expect(find.byType(CheckInButton), findsNothing);
      });
    }

    testWidgets('amb la fi a les 00:00 de Barcelona, surt fins a les 00:30 '
        'de l’endemà', (tester) async {
      final start = _utc('2026-12-02T23:00:00Z'); // 3 de desembre
      final end = _utc('2026-12-04T23:00:00Z'); // 00:00 del 5 de desembre
      final justBefore = _closesAtMidnight.subtract(const Duration(minutes: 1));
      await _pumpDetail(tester, now: justBefore, start: start, end: end);
      expect(find.byType(CheckInButton), findsOneWidget);
      await _pumpDetail(
        tester,
        now: _closesAtMidnight.add(const Duration(minutes: 1)),
        start: start,
        end: end,
      );
      expect(find.byType(CheckInButton), findsNothing);
    });

    testWidgets('amb una fi real, s’amaga 30 min després de la fi', (
      tester,
    ) async {
      final end = _utc('2026-12-05T19:00:00Z');
      await _pumpDetail(tester, now: _utc('2026-12-05T19:29:00Z'), end: end);
      expect(find.byType(CheckInButton), findsOneWidget);
      await _pumpDetail(tester, now: _utc('2026-12-05T19:31:00Z'), end: end);
      expect(find.byType(CheckInButton), findsNothing);
    });
  });
}

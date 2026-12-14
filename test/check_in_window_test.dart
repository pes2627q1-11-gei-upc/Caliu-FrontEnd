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
// backend (`checkInWindow` de domain/checkIn.js).

final _start = DateTime(2026, 12, 5, 19); // acte de les 19:00
final _endOfDay = DateTime(2026, 12, 6); // mitjanit d'aquell dia

Event _event({DateTime? start, DateTime? end}) =>
    Event(id: 'e', title: 'Concert', startDate: start ?? _start, endDate: end);

Future<void> _pumpDetail(
  WidgetTester tester, {
  required DateTime now,
  DateTime? end,
}) async {
  final body = jsonEncode({
    'id': 'event-1',
    'title': 'Concert a la plaça',
    'startDate': _start.toUtc().toIso8601String(),
    if (end != null) 'endDate': end.toUtc().toIso8601String(),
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
      final end = DateTime(2026, 12, 5, 21);
      expect(checkInClosesAt(_event(end: end)), end.add(checkInGrace));
    });

    test('sense fi, o igual a l’inici, tanca al final del dia (#397)', () {
      final closes = _endOfDay.add(checkInGrace);
      expect(checkInClosesAt(_event()), closes);
      expect(checkInClosesAt(_event(end: _start)), closes);
      expect(
        checkInClosesAt(
          _event(end: _start.subtract(const Duration(minutes: 1))),
        ),
        closes,
      );
    });

    test('amb la fi a les 00:00 (data sense hora), dura tot aquell dia', () {
      final day = DateTime(2026, 12, 5);
      expect(
        checkInClosesAt(_event(start: DateTime(2026, 12, 3), end: day)),
        _endOfDay.add(checkInGrace),
      );
      expect(
        checkInClosesAt(_event(start: day, end: day)),
        _endOfDay.add(checkInGrace),
      );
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
        await _pumpDetail(tester, now: DateTime(2026, 12, 5, 21), end: end);
        expect(find.byType(CheckInButton), findsOneWidget);
      });

      testWidgets('$name, l’endemà ja no surt', (tester) async {
        await _pumpDetail(tester, now: DateTime(2026, 12, 6, 9), end: end);
        expect(find.byType(CheckInButton), findsNothing);
      });
    }

    testWidgets('amb una fi real, s’amaga 30 min després de la fi', (
      tester,
    ) async {
      final end = DateTime(2026, 12, 5, 20);
      await _pumpDetail(tester, now: DateTime(2026, 12, 5, 20, 29), end: end);
      expect(find.byType(CheckInButton), findsOneWidget);
      await _pumpDetail(tester, now: DateTime(2026, 12, 5, 20, 31), end: end);
      expect(find.byType(CheckInButton), findsNothing);
    });
  });
}

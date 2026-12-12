import 'package:caliu/data/events_api.dart';

import 'dart:async';

import 'package:caliu/data/calendar_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/calendar_mocks.dart';

void main() {
  final from = DateTime(2026, 12);
  final to = DateTime(2027, 1);

  CalendarApi apiWith(
    Future<http.Response> Function(http.Request) handler, {
    CalendarTestSession? session,
  }) {
    final api = CalendarApi(
      client: MockClient(handler),
      session: session ?? CalendarTestSession(),
      baseUrl: 'http://localhost:3000',
    );
    addTearDown(api.close);
    return api;
  }

  test('GET amb rang [from,to), token i conversió de _id a Event.id', () async {
    final api = apiWith((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/users/me/calendar');
      expect(request.url.queryParameters, {
        'lang': defaultEventsLanguageCode(),
        'from': '2026-12-01',
        'to': '2027-01-01',
      });
      expect(request.headers['authorization'], 'Bearer test-token');
      return calendarResponse([calendarConcert, calendarExhibition]);
    });
    final events = await api.fetchEvents(from: from, to: to);
    expect(events.map((item) => item.event.id), ['concert', 'expo']);
    expect(events.first.event.title, 'Concert de Nadal');
    expect(events.first.event.startDate, DateTime.utc(2026, 12, 4, 18));
    expect(events.first.event.endDate, DateTime.utc(2026, 12, 4, 20));
  });

  test('conserva images i admet actes sense imatge amb un sol GET', () async {
    var calls = 0;
    final api = apiWith((request) async {
      calls++;
      expect(request.method, 'GET');
      expect(request.url.path, '/users/me/calendar');
      return calendarResponse([
        {
          ...calendarConcert,
          'images': ['https://example.test/concert.jpg'],
        },
        calendarExhibition,
        {...calendarExhibition, '_id': 'empty-images', 'images': <String>[]},
      ]);
    });
    final events = await api.fetchEvents(from: from, to: to);
    expect(calls, 1);
    expect(events.first.event.id, calendarConcert['_id']);
    expect(events.first.event.imageUrl, 'https://example.test/concert.jpg');
    expect(events.skip(1).map((item) => item.event.imageUrl), [null, null]);
  });

  test('llista buida i acte sense data de fi són respostes vàlides', () async {
    var calls = 0;
    final api = apiWith(
      (_) async => calendarResponse(
        calls++ == 0
            ? []
            : [
                {...calendarConcert}..remove('endDate'),
              ],
      ),
    );
    expect(await api.fetchEvents(from: from, to: to), isEmpty);
    expect(
      (await api.fetchEvents(from: from, to: to)).single.event.endDate,
      isNull,
    );
  });

  for (final (rawSources, expected) in <(Object?, Set<CalendarEventSource>)>[
    (['favorite'], {CalendarEventSource.favorite}),
    (['going'], {CalendarEventSource.going}),
    (
      ['favorite', 'going'],
      {CalendarEventSource.favorite, CalendarEventSource.going},
    ),
    (null, {}),
    ('favorite', {}),
    ({'favorite': true}, {}),
    (<String>[], {}),
    (['unknown', null, 7, {}], {}),
    (['unknown', 'going', 'going', null], {CalendarEventSource.going}),
  ]) {
    test('interpreta sources sense trencar el parseig: $rawSources', () async {
      final api = apiWith(
        (_) async => calendarResponse([
          {...calendarConcert, 'sources': rawSources},
        ]),
      );
      final item = (await api.fetchEvents(from: from, to: to)).single;
      expect(item.sources, expected);
      expect(item.event.id, 'concert');
      expect(item.event.title, 'Concert de Nadal');
      expect(item.event.startDate, DateTime.utc(2026, 12, 4, 18));
    });
  }

  test('admet un backend antic sense el camp sources', () async {
    final api = apiWith((_) async => calendarResponse([calendarConcert]));
    final item = (await api.fetchEvents(from: from, to: to)).single;
    expect(item.sources, isEmpty);
    expect(item.event.id, 'concert');
  });

  for (final token in [null, '']) {
    test('sense token ($token) no fa cap petició', () async {
      final api = apiWith(
        (_) async => throw StateError('No ha de consultar la xarxa'),
        session: CalendarTestSession(token),
      );
      await expectLater(
        api.fetchEvents(from: from, to: to),
        throwsA(
          isA<CalendarApiException>().having(
            (e) => e.isUnauthorized,
            '401',
            isTrue,
          ),
        ),
      );
    });
  }

  test('rellegeix el token: no conserva el d’un altre compte', () async {
    final session = CalendarTestSession('primer');
    final headers = <String?>[];
    final api = apiWith((request) async {
      headers.add(request.headers['authorization']);
      return calendarResponse([]);
    }, session: session);
    await api.fetchEvents(from: from, to: to);
    await session.saveToken('segon');
    await api.fetchEvents(from: from, to: to);
    await session.clear();
    await expectLater(
      api.fetchEvents(from: from, to: to),
      throwsA(isA<CalendarApiException>()),
    );
    expect(headers, ['Bearer primer', 'Bearer segon']);
  });

  for (final status in [400, 401, 403, 500, 503]) {
    test(
      'propaga l’estat HTTP $status com a error, sense dades falses',
      () async {
        final api = apiWith((_) async => http.Response('error intern', status));
        await expectLater(
          api.fetchEvents(from: from, to: to),
          throwsA(
            isA<CalendarApiException>().having(
              (e) => e.statusCode,
              'status',
              status,
            ),
          ),
        );
      },
    );
  }

  for (final body in ['no-json', '[]', '{}', '{"items":{}}']) {
    test('rebutja una resposta incorrecta: $body', () async {
      final api = apiWith((_) async => http.Response(body, 200));
      await expectLater(
        api.fetchEvents(from: from, to: to),
        throwsA(isA<CalendarApiException>()),
      );
    });
  }

  for (final item in <Object?>[
    null,
    'acte',
    {...calendarConcert, '_id': ''},
    {...calendarConcert, 'title': null},
    {...calendarConcert, 'startDate': null},
    {...calendarConcert, 'startDate': 'sense-data'},
    {...calendarConcert, 'endDate': 'sense-data'},
    {...calendarConcert, 'endDate': 7},
    {...calendarConcert, 'endDate': '2026-12-03T00:00:00Z'},
  ]) {
    test(
      'no converteix entrades incorrectes en un calendari buit: $item',
      () async {
        final api = apiWith((_) async => calendarResponse([item]));
        await expectLater(
          api.fetchEvents(from: from, to: to),
          throwsA(isA<CalendarApiException>()),
        );
      },
    );
  }

  for (final error in [
    http.ClientException('xarxa'),
    TimeoutException('temps'),
  ]) {
    test(
      'tracta errors de xarxa i temps d’espera: ${error.runtimeType}',
      () async {
        final api = apiWith((_) async => throw error);
        await expectLater(
          api.fetchEvents(from: from, to: to),
          throwsA(isA<CalendarApiException>()),
        );
      },
    );
  }

  test(
    'rebutja un rang buit o invertit abans de consultar el servidor',
    () async {
      final api = apiWith(
        (_) async => throw StateError('No ha de fer la petició'),
      );
      for (final end in [from, DateTime(2026, 11)]) {
        await expectLater(
          api.fetchEvents(from: from, to: end),
          throwsArgumentError,
        );
      }
    },
  );
}

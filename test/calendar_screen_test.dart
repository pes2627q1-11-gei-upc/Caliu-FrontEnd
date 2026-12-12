import 'dart:async';
import 'dart:convert';

import 'package:caliu/calendar_screen.dart';
import 'package:caliu/data/calendar_api.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/event_detail_screen.dart';
import 'package:caliu/profile_screen.dart';
import 'package:caliu/widgets/event_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/calendar_mocks.dart';
import 'support/localized_test_app.dart';

final _now = DateTime.utc(2026, 12, 4, 12);

CalendarApi _api(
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

Future<void> _pump(
  WidgetTester tester,
  CalendarApi api, {
  Locale locale = const Locale('ca'),
  WidgetBuilder? loginBuilder,
  DateTime? now,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      home: CalendarScreen(
        api: api,
        now: now ?? _now,
        loginBuilder: loginBuilder,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _day(int day) => find.byKey(
  ValueKey('calendar-day-2026-12-${day.toString().padLeft(2, '0')}'),
);
Finder _marker(int day) => find.byKey(
  ValueKey('calendar-marker-2026-12-${day.toString().padLeft(2, '0')}'),
);

void main() {
  for (final (language, favorite, going, both) in [
    ('ca', 'Preferits', 'Hi aniré', 'Preferits i «Hi aniré»'),
    ('es', 'Favoritos', 'Iré', 'Favoritos e «Iré»'),
    ('en', 'Favorites', "I'm going", 'Favorites and going'),
  ]) {
    testWidgets('#382: cada acte mostra només els seus orígens ($language)', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _pump(
        tester,
        _api(
          (_) async => calendarResponse([
            {
              ...calendarConcert,
              '_id': 'favorite',
              'sources': ['favorite'],
            },
            {
              ...calendarConcert,
              '_id': 'going',
              'sources': ['going'],
            },
            {
              ...calendarConcert,
              '_id': 'both',
              'sources': ['favorite', 'going'],
            },
            {...calendarConcert, '_id': 'legacy'},
          ]),
        ),
        locale: Locale(language),
      );
      for (final (id, label) in [
        ('favorite', favorite),
        ('going', going),
        ('both', both),
        ('legacy', both),
      ]) {
        final tile = find.byWidgetPredicate(
          (widget) => widget is EventListTile && widget.event.id == id,
        );
        await tester.ensureVisible(tile);
        expect(tester.widget<EventListTile>(tile).subtitle, label);
        expect(
          find.descendant(of: tile, matching: find.text(label)),
          findsOneWidget,
        );
      }
    });
  }

  for (final sources in <Object?>[
    null,
    'favorite',
    <String>[],
    ['unknown', null, 7],
  ]) {
    testWidgets('#382: sources invàlid conserva el text antic: $sources', (
      tester,
    ) async {
      await _pump(
        tester,
        _api(
          (_) async => calendarResponse([
            {...calendarConcert, 'sources': sources},
          ]),
        ),
      );
      expect(find.text('Preferits i «Hi aniré»'), findsOneWidget);
    });
  }

  testWidgets(
    'manté el placeholder dels actes sense images o amb images buit',
    (tester) async {
      await _pump(
        tester,
        _api(
          (_) async => calendarResponse([
            calendarConcert,
            {...calendarExhibition, 'images': <String>[]},
          ]),
        ),
      );
      final tiles = find.byType(EventListTile);
      expect(tiles, findsNWidgets(2));
      expect(
        find.descendant(of: tiles, matching: find.byIcon(Icons.event)),
        findsNWidgets(2),
      );
      expect(
        find.descendant(of: tiles, matching: find.byType(Image)),
        findsNothing,
      );
    },
  );

  testWidgets('#329: marca els dies, inclosos actes de diversos dies', (
    tester,
  ) async {
    await _pump(
      tester,
      _api(
        (_) async => calendarResponse([calendarConcert, calendarExhibition]),
      ),
    );
    expect(_marker(3), findsNothing);
    for (final day in [4, 5, 6]) {
      expect(_marker(day), findsOneWidget);
    }
    expect(_marker(7), findsNothing);
    expect(_day(31), findsOneWidget);
    // Desembre de 2026 comença dimarts: la primera cel·la queda a la
    // segona columna quan la setmana comença dilluns (ca).
    expect(
      tester.getCenter(_day(1)).dx,
      greaterThan(tester.getCenter(_day(7)).dx),
    );
  });

  testWidgets(
    '#330: seleccionar un dia filtra la llista i mostra l’estat buit',
    (tester) async {
      await _pump(
        tester,
        _api(
          (_) async => calendarResponse([calendarConcert, calendarExhibition]),
        ),
      );
      expect(find.text('Concert de Nadal'), findsOneWidget);
      expect(find.text('Exposició de pintura'), findsOneWidget);
      await tester.tap(_day(5));
      await tester.pumpAndSettle();
      expect(find.text('Concert de Nadal'), findsNothing);
      expect(find.text('Exposició de pintura'), findsOneWidget);
      await tester.tap(_day(9));
      await tester.pumpAndSettle();
      expect(find.text('Exposició de pintura'), findsNothing);
      expect(
        find.text('No tens esdeveniments per a aquest dia.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    '#330: la targeta obre la fitxa real per id i recarrega en tornar',
    (tester) async {
      var calendarCalls = 0;
      final requests = <String>[];
      await http.runWithClient(
        () async {
          await _pump(
            tester,
            _api(
              (_) async => calendarResponse(
                calendarCalls++ == 0 ? [calendarConcert] : [],
              ),
            ),
          );
          await tester.ensureVisible(find.text('Concert de Nadal'));
          await tester.tap(find.text('Concert de Nadal'));
          await tester.pumpAndSettle();
          expect(find.byType(EventDetailScreen), findsOneWidget);
          expect(
            tester
                .widget<EventDetailScreen>(find.byType(EventDetailScreen))
                .eventId,
            'concert',
          );
          expect(requests, contains('/events/concert'));
          expect(find.text('Descripció completa'), findsOneWidget);
          await tester.tap(find.byIcon(Icons.arrow_back));
          await tester.pumpAndSettle();
          expect(calendarCalls, 2);
          expect(find.text('Concert de Nadal'), findsNothing);
        },
        () => MockClient((request) async {
          requests.add(request.url.path);
          return http.Response(
            jsonEncode({
              'id': 'concert',
              'title': 'Concert de Nadal',
              'description': 'Descripció completa',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
    },
  );

  testWidgets('#329: canvi de mes i any consulta el rang correcte', (
    tester,
  ) async {
    final ranges = <Map<String, String>>[];
    await _pump(
      tester,
      _api((request) async {
        ranges.add(request.url.queryParameters);
        return calendarResponse(ranges.length == 1 ? [calendarConcert] : []);
      }),
    );
    await tester.tap(find.byKey(const Key('calendar-next-month')));
    await tester.pumpAndSettle();
    expect(ranges.last, {
      'lang': defaultEventsLanguageCode(),
      'from': '2027-01-01',
      'to': '2027-02-01',
    });
    expect(find.text('Concert de Nadal'), findsNothing);
    await tester.tap(find.byKey(const Key('calendar-previous-month')));
    await tester.pumpAndSettle();
    expect(ranges.last, {
      'lang': defaultEventsLanguageCode(),
      'from': '2026-12-01',
      'to': '2027-01-01',
    });
  });

  testWidgets('#329: febrer de traspàs mostra el dia 29', (tester) async {
    await _pump(
      tester,
      _api((_) async => calendarResponse([])),
      now: DateTime.utc(2028, 2, 4, 12),
    );
    expect(
      find.byKey(const ValueKey('calendar-day-2028-02-29')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('calendar-day-2028-02-30')), findsNothing);
  });

  testWidgets('una resposta tardana no sobreescriu el mes visible', (
    tester,
  ) async {
    final december = Completer<http.Response>();
    final january = Completer<http.Response>();
    final api = _api(
      (request) => request.url.queryParameters['from'] == '2026-12-01'
          ? december.future
          : january.future,
    );
    await tester.pumpWidget(
      LocalizedTestApp(
        home: CalendarScreen(api: api, now: _now),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byKey(const Key('calendar-next-month')));
    await tester.pump();
    january.complete(calendarResponse([]));
    await tester.pumpAndSettle();
    december.complete(calendarResponse([calendarConcert]));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('calendar-day-2027-01-01')),
      findsOneWidget,
    );
    expect(find.text('Concert de Nadal'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('un error tardà del mes anterior també s’ignora', (tester) async {
    final december = Completer<http.Response>();
    final api = _api(
      (request) => request.url.queryParameters['from'] == '2026-12-01'
          ? december.future
          : Future.value(calendarResponse([])),
    );
    await tester.pumpWidget(
      LocalizedTestApp(
        home: CalendarScreen(api: api, now: _now),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('calendar-next-month')));
    await tester.pumpAndSettle();
    december.complete(http.Response('Error', 500));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('calendar-day-2027-01-01')),
      findsOneWidget,
    );
    expect(
      find.text('No s’ha pogut carregar el calendari. Torna-ho a provar.'),
      findsNothing,
    );
  });

  for (final status in [401, 503]) {
    testWidgets(
      'HTTP $status mostra un error o demana sessió, sense dades inventades',
      (tester) async {
        await _pump(tester, _api((_) async => http.Response('Error', status)));
        expect(
          find.byKey(const ValueKey('calendar-day-2026-12-04')),
          findsNothing,
        );
        expect(
          find.text(
            status == 401
                ? 'Inicia sessió per veure el teu calendari'
                : 'No s’ha pogut carregar el calendari. Torna-ho a provar.',
          ),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('reintentar recupera el calendari després d’un error', (
    tester,
  ) async {
    var calls = 0;
    await _pump(
      tester,
      _api(
        (_) async => calls++ == 0
            ? http.Response('Error', 503)
            : calendarResponse([calendarConcert]),
      ),
    );
    await tester.tap(find.text('Tornar a provar'));
    await tester.pumpAndSettle();
    expect(find.text('Concert de Nadal'), findsOneWidget);
  });

  testWidgets('sense sessió no consulta la xarxa; iniciar-la recarrega', (
    tester,
  ) async {
    final session = CalendarTestSession(null);
    var calls = 0;
    await _pump(
      tester,
      _api((_) async {
        calls++;
        return calendarResponse([calendarConcert]);
      }, session: session),
      loginBuilder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async {
            await session.saveToken('nou-token');
            if (context.mounted) Navigator.of(context).pop(true);
          },
          child: const Text('Entrar al compte de prova'),
        ),
      ),
    );
    expect(calls, 0);
    await tester.tap(find.text('Inicia sessió'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar al compte de prova'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('Concert de Nadal'), findsOneWidget);
  });

  testWidgets(
    '#331: canviar ca/es/en tradueix mes, dies i estat buit sense recarregar',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        var calls = 0;
        final api = _api((_) async {
          calls++;
          return calendarResponse([]);
        });
        for (final (language, month, weekday, empty) in [
          (
            'ca',
            'desembre',
            'dilluns',
            'Aquest mes no tens cap esdeveniment preferit ni cap pla «Hi aniré».',
          ),
          (
            'es',
            'diciembre',
            'lunes',
            'Este mes no tienes eventos favoritos ni planes «Iré».',
          ),
          (
            'en',
            'december',
            'Sunday',
            'You have no favorite events or plans marked as going this month.',
          ),
        ]) {
          await _pump(tester, api, locale: Locale(language));
          final label = tester
              .widget<Text>(find.byKey(const Key('calendar-month')))
              .data!;
          expect(label.toLowerCase(), contains(month));
          expect(find.bySemanticsLabel(weekday), findsOneWidget);
          expect(find.text(empty), findsOneWidget);
        }
        expect(calls, 1);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('320 px i text ampliat no produeixen desbordaments', (
    tester,
  ) async {
    tester.view.resetPhysicalSize();
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = _api((_) async => calendarResponse([calendarConcert]));
    await tester.pumpWidget(
      LocalizedTestApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: CalendarScreen(api: api, now: _now),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'tancar la pantalla mentre carrega no actualitza un widget eliminat',
    (tester) async {
      final response = Completer<http.Response>();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: CalendarScreen(api: _api((_) => response.future), now: _now),
        ),
      );
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      response.complete(calendarResponse([]));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Perfil obre el calendari i reutilitza la sessió del perfil', (
    tester,
  ) async {
    var calls = 0;
    final session = CalendarTestSession(null);
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          LocalizedTestApp(
            home: ProfileScreen(
              authSession: session,
              eventsApi: EventsApi(
                client: MockClient(
                  (_) async => http.Response('{"status":"ok"}', 200),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('open-calendar')));
        // Si el calendari ignorés la sessió injectada, aquesta sessió de prova
        // no arribaria a la petició autenticada.
        await session.saveToken('sessio-perfil');
        await tester.tap(find.byKey(const Key('open-calendar')));
        await tester.pumpAndSettle();
        expect(find.byType(CalendarScreen), findsOneWidget);
        expect(calls, 1);
      },
      () => MockClient((request) async {
        expect(request.url.path, '/users/me/calendar');
        expect(request.headers['authorization'], 'Bearer sessio-perfil');
        calls++;
        return calendarResponse([]);
      }),
    );
  });
}

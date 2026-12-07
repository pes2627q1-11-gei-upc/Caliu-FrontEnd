import 'dart:convert';

import 'support/localized_test_app.dart';

import 'package:caliu/activity_list.dart';
import 'package:caliu/attended_list.dart';
import 'package:caliu/data/activity_api.dart';
import 'package:caliu/data/attended_api.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/event_when.dart';
import 'package:caliu/data/favorite_alerts_controller.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/event_detail_screen.dart';
import 'package:caliu/favorites_list.dart';
import 'package:caliu/widgets/event_list_tile.dart';
import 'package:caliu/widgets/finished_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/favorites_mocks.dart';

// Tasca #288 (H.U #55): esdeveniments finalitzats a preferits i historial.

final _now = DateTime(2026, 12, 7, 12);

final _passat = Event(
  id: 'evt-passat',
  title: 'Mercat de novembre',
  startDate: DateTime(2026, 11, 20, 18),
  endDate: DateTime(2026, 11, 20, 21),
);
final _proper = Event(
  id: 'evt-proper',
  title: 'Concert de Nadal',
  startDate: DateTime(2026, 12, 20, 19),
);
final _arxivat = Event(
  id: 'evt-arxivat',
  title: 'Exposició tancada',
  startDate: DateTime(2026, 10, 1),
  endDate: DateTime(2026, 11, 30),
  archivedAt: DateTime(2026, 12, 1, 4, 30),
);

final _badge = find.byKey(const ValueKey('finished-badge'));

Map<String, dynamic> _json(Event event) => {
  'id': event.id,
  'title': event.title,
  'startDate': event.startDate?.toUtc().toIso8601String(),
  if (event.endDate != null)
    'endDate': event.endDate!.toUtc().toIso8601String(),
};

/// Respon a `GET /events/:id` amb l'esdeveniment demanat.
MockClient _eventsClient(List<Event> events) => MockClient((request) async {
  final id = request.url.pathSegments.last;
  final event = events.where((e) => e.id == id).firstOrNull;
  if (event == null) return http.Response('{}', 404);
  return http.Response(jsonEncode(_json(event)), 200);
});

class _ActivityApi implements ActivityApi {
  _ActivityApi(this.entries);

  final List<ActivityEntry> entries;

  @override
  Future<List<ActivityEntry>> fetchActivity() async => entries;
}

class _AttendedApi implements AttendedApi {
  _AttendedApi(this.events);

  final List<Event> events;

  @override
  Future<List<Event>> fetchAttended() async => events;
}

FavoritesController _favorites(List<Event> seed) =>
    FavoritesController(MockFavoritesApi(seed: seed, latency: Duration.zero));

/// Fila (Row) de la targeta que conté [title].
Finder _tileOf(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(EventListTile));

void main() {
  group('Event.archivedAt', () {
    test('es llegeix del JSON del backend (#285)', () {
      final event = Event.fromJson({
        'id': 'a',
        'title': 'Arxivat',
        'startDate': '2026-11-01T00:00:00.000Z',
        'archivedAt': '2026-12-01T04:30:00.000Z',
      });
      expect(event.archivedAt, DateTime.utc(2026, 12, 1, 4, 30));
      expect(Event.fromJson({'id': 'b', 'title': 'Actiu'}).archivedAt, isNull);
    });
  });

  group('eventHasEnded', () {
    test('sense dates, només ha acabat si està arxivat', () {
      expect(eventHasEnded(const Event(id: 'x', title: 'x'), _now), isFalse);
      expect(
        eventHasEnded(
          Event(id: 'x', title: 'x', archivedAt: DateTime(2026, 12, 1)),
          _now,
        ),
        isTrue,
      );
    });

    test('les dates manen sobre archivedAt (allargat i encara no '
        'desarxivat)', () {
      final allargat = Event(
        id: 'x',
        title: 'x',
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 12, 31, 20),
        archivedAt: DateTime(2026, 12, 1),
      );
      expect(eventHasEnded(allargat, _now), isFalse);
      expect(eventHasEnded(_arxivat, _now), isTrue);
    });
  });

  group('upcomingFirst', () {
    test('posa els finalitzats al final i manté l\'ordre de cada grup', () {
      final ordered = upcomingFirst([
        _passat,
        _proper,
        _arxivat,
        const Event(id: 'sense-data', title: 'Sense data'),
      ], _now);
      expect(ordered.map((e) => e.id), [
        'evt-proper',
        'sense-data',
        'evt-passat',
        'evt-arxivat',
      ]);
    });
  });

  group('FavoritesList', () {
    Future<void> pump(
      WidgetTester tester,
      FavoritesController favorites, {
      FavoriteAlertsController? alerts,
    }) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: FavoritesList(
              favorites: favorites,
              alerts: alerts,
              now: _now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('els finalitzats van al final, amb l\'etiqueta i apagats', (
      tester,
    ) async {
      final favorites = _favorites([_passat, _proper]);
      addTearDown(favorites.dispose);
      await pump(tester, favorites);

      final proper = tester.getTopLeft(find.text('Concert de Nadal'));
      final passat = tester.getTopLeft(find.text('Mercat de novembre'));
      expect(proper.dy, lessThan(passat.dy));

      expect(_badge, findsOneWidget);
      expect(find.text('Finalitzat'), findsOneWidget);
      expect(
        find.descendant(of: _tileOf('Mercat de novembre'), matching: _badge),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _tileOf('Concert de Nadal'), matching: _badge),
        findsNothing,
      );
      // Miniatura en grisos només a la targeta finalitzada.
      expect(
        find.descendant(
          of: _tileOf('Mercat de novembre'),
          matching: find.byType(ColorFiltered),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _tileOf('Concert de Nadal'),
          matching: find.byType(ColorFiltered),
        ),
        findsNothing,
      );
    });

    testWidgets('sense campana d\'alertes als finalitzats', (tester) async {
      final favorites = _favorites([_passat, _proper]);
      final alerts = FavoriteAlertsController(
        MockFavoriteAlertsApi(latency: Duration.zero),
      );
      addTearDown(favorites.dispose);
      addTearDown(alerts.dispose);
      await pump(tester, favorites, alerts: alerts);

      expect(find.byTooltip('Silenciar alertes'), findsOneWidget);
      expect(
        find.descendant(
          of: _tileOf('Concert de Nadal'),
          matching: find.byTooltip('Silenciar alertes'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('un finalitzat es pot obrir i treure dels preferits', (
      tester,
    ) async {
      final favorites = _favorites([_passat]);
      addTearDown(favorites.dispose);
      await http.runWithClient(() async {
        await pump(tester, favorites);
        await tester.tap(find.text('Mercat de novembre'));
        await tester.pumpAndSettle();
      }, () => _eventsClient([_passat]));

      expect(find.byType(EventDetailScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pumpAndSettle();
      expect(favorites.isFavorite(_passat.id), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('ActivityList', () {
    testWidgets('l\'etiqueta només surt als esdeveniments acabats', (
      tester,
    ) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: ActivityList(
              now: _now,
              api: _ActivityApi([
                ActivityEntry(
                  id: 'a1',
                  event: _proper,
                  at: DateTime(2026, 12, 6, 19),
                ),
                ActivityEntry(
                  id: 'a2',
                  event: _passat,
                  at: DateTime(2026, 11, 20, 19),
                ),
              ]),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_badge, findsOneWidget);
      final badge = tester.getTopLeft(_badge);
      final passat = tester.getTopLeft(find.text('Mercat de novembre'));
      final proper = tester.getTopLeft(find.text('Concert de Nadal'));
      expect(badge.dy, greaterThan(passat.dy));
      expect(badge.dy, greaterThan(proper.dy));
    });
  });

  group('AttendedList', () {
    testWidgets('marca els passats com a finalitzats sense apagar-los', (
      tester,
    ) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: AttendedList(now: _now, api: _AttendedApi([_passat])),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_badge, findsOneWidget);
      final tile = tester.widget<EventListTile>(find.byType(EventListTile));
      expect(tile.finished, isTrue);
      expect(tile.muted, isFalse);
      expect(find.byType(ColorFiltered), findsNothing);
    });
  });

  group('EventDetailScreen', () {
    Future<void> pump(WidgetTester tester, Event event) async {
      final favorites = _favorites([event]);
      addTearDown(favorites.dispose);
      await favorites.load();
      await http.runWithClient(() async {
        await tester.pumpWidget(
          LocalizedTestApp(
            home: EventDetailScreen(
              eventId: event.id,
              initialEvent: event,
              favorites: favorites,
              showAlerts: true,
              now: _now,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }, () => _eventsClient([event]));
    }

    testWidgets('finalitzat: avís i sense «Hi aniré», check-in ni '
        'calendari', (tester) async {
      await pump(tester, _passat);

      expect(_badge, findsOneWidget);
      expect(find.text('Aquest esdeveniment ja ha acabat.'), findsOneWidget);
      expect(find.text('Hi aniré'), findsNothing);
      expect(find.text('Fer check-in'), findsNothing);
      expect(find.text('Afegir al calendari'), findsNothing);
      expect(find.byTooltip('Silenciar alertes'), findsNothing);
      // Es pot continuar traient dels preferits.
      expect(find.text('Desat'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('proper: sense avís i amb totes les accions', (tester) async {
      await pump(tester, _proper);

      expect(_badge, findsNothing);
      expect(find.text('Aquest esdeveniment ja ha acabat.'), findsNothing);
      expect(find.text('Hi aniré'), findsOneWidget);
      expect(find.text('Fer check-in'), findsOneWidget);
      expect(find.text('Afegir al calendari'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('el check-in es manté 30 minuts després de la fi', (
      tester,
    ) async {
      final acabaDeTerminar = Event(
        id: 'evt-recent',
        title: 'Xerrada',
        startDate: _now.subtract(const Duration(hours: 2)),
        endDate: _now.subtract(const Duration(minutes: 10)),
      );
      await pump(tester, acabaDeTerminar);

      expect(_badge, findsOneWidget);
      expect(find.text('Fer check-in'), findsOneWidget);
      expect(find.text('Hi aniré'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  testWidgets('FinishedBadge mostra el text traduït', (tester) async {
    await tester.pumpWidget(
      const LocalizedTestApp(home: Scaffold(body: FinishedBadge())),
    );
    expect(find.text('Finalitzat'), findsOneWidget);
    expect(find.byIcon(Icons.event_busy), findsOneWidget);
  });
}

import 'support/localized_test_app.dart';

import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/event_mobility.dart';
import 'package:caliu/event_detail_screen.dart';
import 'package:caliu/widgets/event_mobility_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// HU #239 (tasks #349 and #350): «Com arribar-hi» section with WayGo data.
// The backend is mocked with MockClient; WayGo is never really called.

const _launcher = MethodChannel('plugins.flutter.io/url_launcher');
const _json = {'content-type': 'application/json; charset=utf-8'};

const _event = {
  'id': 'evt-1',
  'title': 'Concert',
  'municipality': 'Barcelona',
  'location': {
    'coordinates': [2.1701, 41.387],
  },
};

Map<String, Object?> _station({
  String id = 'bicing_20',
  int distance = 72,
  String mapsUrl =
      'https://www.google.com/maps/dir/?api=1&destination=41.3864,2.1705',
}) => {
  'id': id,
  'type': 'bike_station',
  'name': 'PL. CATALUNYA, 20',
  'address': 'PL. CATALUNYA, 20',
  'distanceMeters': distance,
  'mapsUrl': mapsUrl,
  'lat': 41.3864,
  'lng': 2.1705,
  'system': 'Bicing',
  'electricBikes': 11,
  'mechanicalBikes': 0,
  'freeSlots': 19,
};

const _charger = {
  'id': 'ev_1',
  'type': 'charging_point',
  'name': 'Carregador Pl. Catalunya',
  'address': 'Plaça de Catalunya',
  'distanceMeters': 5,
  'mapsUrl': 'https://www.google.com/maps/dir/?api=1&destination=41.387,2.17',
  'lat': 41.387,
  'lng': 2.17,
  'chargers': 3,
  'availableChargers': 2,
  'status': 'OPEN',
};

Map<String, Object?> _mobility({
  List<Object?>? points,
  Map<String, Object?>? summary,
}) => {
  'available': true,
  'origin': {'lat': 41.387, 'lng': 2.1701},
  'summary':
      summary ??
      {
        'bikeStations': 1,
        'freeSlots': 19,
        'chargingPoints': 1,
        'withinMeters': 500,
      },
  'total': 2,
  'points': points ?? [_station(), _charger],
};

const _unavailable = {
  'available': false,
  'origin': null,
  'summary': null,
  'total': 0,
  'points': <Object>[],
};

/// Mocked backend: the detail always responds; /mobility, according to
/// [mobility].
MockClient _backend(
  FutureOr<http.Response> Function(http.Request request) mobility, {
  List<Uri>? requests,
  Map<String, Object?> event = _event,
}) => MockClient((request) async {
  requests?.add(request.url);
  if (request.url.path.endsWith('/mobility')) return mobility(request);
  return http.Response(jsonEncode(event), 200, headers: _json);
});

http.Response _ok(Object body) =>
    http.Response(jsonEncode(body), 200, headers: _json);

Future<void> _showEvent(WidgetTester tester, MockClient client) async {
  await http.runWithClient(() async {
    await tester.pumpWidget(
      const LocalizedTestApp(home: EventDetailScreen(eventId: 'evt-1')),
    );
    await tester.pumpAndSettle();
  }, () => client);
}

void main() {
  group('EventMobility.fromJson', () {
    test('llegeix l’origen, el resum i els punts ordenats per distància', () {
      final mobility = EventMobility.fromJson(_mobility())!;

      expect(mobility.origin, const LatLng(41.387, 2.1701));
      expect(mobility.summary.bikeStations, 1);
      expect(mobility.summary.freeSlots, 19);
      expect(mobility.total, 2);
      expect(mobility.points.map((p) => p.id), ['ev_1', 'bicing_20']);

      final charger = mobility.points.first;
      expect(charger.type, MobilityPointType.chargingPoint);
      expect(charger.availableChargers, 2);
      expect(charger.position, const LatLng(41.387, 2.17));

      final station = mobility.points.last;
      expect(station.isBikeStation, isTrue);
      expect(station.system, 'Bicing');
      expect(station.electricBikes, 11);
      expect(station.mapsUrl?.queryParameters['destination'], '41.3864,2.1705');
    });

    test('descarta tipus desconeguts i enllaços que no són https', () {
      final mobility = EventMobility.fromJson(
        _mobility(
          points: [
            _station(mapsUrl: 'javascript:alert(1)'),
            {'type': 'taxi', 'name': 'Desconegut', 'distanceMeters': 1},
            'no és un punt',
          ],
        ),
      )!;

      expect(mobility.points, hasLength(1));
      expect(mobility.points.single.mapsUrl, isNull);
    });

    test('un punt sense coordenades no té posició al mini-mapa', () {
      final point = MobilityPoint.fromJson({
        ..._station(),
        'lat': null,
        'lng': null,
      })!;
      expect(point.position, isNull);
    });

    test('retorna null si no hi ha mobilitat o el format no és vàlid', () {
      expect(EventMobility.fromJson(_unavailable), isNull);
      expect(EventMobility.fromJson(_mobility(points: [])), isNull);
      expect(EventMobility.fromJson({..._mobility(), 'summary': null}), isNull);
      expect(EventMobility.fromJson('<html>'), isNull);
      expect(EventMobility.fromJson(null), isNull);
    });
  });

  group('EventMobilityApi', () {
    test('demana /events/{id}/mobility amb el límit', () async {
      Uri? requested;
      final api = EventMobilityApi(
        baseUrl: 'http://api.test',
        client: MockClient((request) async {
          requested = request.url;
          return _ok(_mobility());
        }),
      );

      final mobility = await api.fetchForEvent('evt 1', limit: 5);

      expect(
        requested.toString(),
        'http://api.test/events/evt%201/mobility?limit=5',
      );
      expect(mobility?.points, hasLength(2));
    });

    test('no llança mai: qualsevol fallada retorna null', () async {
      Future<EventMobility?> fetch(MockClient client, {Duration? timeout}) =>
          EventMobilityApi(
            baseUrl: 'http://api.test',
            client: client,
            timeout: timeout ?? const Duration(seconds: 8),
          ).fetchForEvent('evt-1');

      expect(
        await fetch(MockClient((_) async => http.Response('{}', 500))),
        isNull,
      );
      expect(
        await fetch(MockClient((_) async => http.Response('<html>', 200))),
        isNull,
      );
      expect(
        await fetch(MockClient((_) async => throw http.ClientException('x'))),
        isNull,
      );
      expect(await fetch(MockClient((_) async => _ok(_unavailable))), isNull);
      expect(
        await fetch(
          MockClient((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 200));
            return _ok(_mobility());
          }),
          timeout: const Duration(milliseconds: 20),
        ),
        isNull,
      );
    });
  });

  group('Secció «Com arribar-hi» a la fitxa', () {
    testWidgets('mostra el resum i el botó Veure mobilitat (#349)', (
      tester,
    ) async {
      await _showEvent(tester, _backend((_) => _ok(_mobility())));

      expect(find.text('COM ARRIBAR-HI'), findsOneWidget);
      expect(find.text('1 estació de bici a menys de 500 m'), findsOneWidget);
      expect(find.text('19 ancoratges lliures'), findsOneWidget);
      expect(find.text('1 punt de recàrrega a menys de 500 m'), findsOneWidget);
      expect(find.text('Veure mobilitat'), findsOneWidget);
    });

    testWidgets('si no hi ha res a 500 m, diu quants punts hi ha a la zona', (
      tester,
    ) async {
      await _showEvent(
        tester,
        _backend(
          (_) => _ok(
            _mobility(
              summary: {
                'bikeStations': 0,
                'freeSlots': 0,
                'chargingPoints': 0,
                'withinMeters': 500,
              },
            ),
          ),
        ),
      );

      expect(
        find.text('2 punts de mobilitat sostenible a la zona'),
        findsOneWidget,
      );
    });

    testWidgets('Veure mobilitat obre el mini-mapa i la llista de punts', (
      tester,
    ) async {
      // Tall screen: the whole detail fits without being under the bottom bar.
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _showEvent(tester, _backend((_) => _ok(_mobility())));

      await tester.tap(find.text('Veure mobilitat'));
      await tester.pumpAndSettle();

      expect(find.text('Mobilitat sostenible'), findsOneWidget);
      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      expect(map.initialCameraPosition.target, const LatLng(41.387, 2.1701));
      // The event and the two points.
      expect(map.markers, hasLength(3));

      final titles = tester
          .widgetList<MobilityPointTile>(find.byType(MobilityPointTile))
          .map((tile) => tile.point.name)
          .toList();
      expect(titles, ['Carregador Pl. Catalunya', 'PL. CATALUNYA, 20']);
      expect(find.text('Bicing · a 72 m'), findsOneWidget);
      expect(
        find.text('11 elèctriques · 0 mecàniques · 19 ancoratges'),
        findsOneWidget,
      );
      expect(find.text('2 de 3 connectors lliures'), findsOneWidget);
      expect(find.text('Dades de mobilitat de WayGo'), findsOneWidget);
    });

    testWidgets('el botó Ruta obre Google Maps cap al punt', (tester) async {
      MethodCall? launched;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _launcher,
        (call) async {
          launched = call;
          return true;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          _launcher,
          null,
        ),
      );

      await tester.pumpWidget(
        LocalizedTestApp(
          home: EventMobilityScreen(
            mobility: EventMobility.fromJson(_mobility(points: [_station()]))!,
            showMap: false,
          ),
        ),
      );
      await tester.tap(find.text('Ruta'));
      await tester.pumpAndSettle();

      final uri = Uri.parse(launched!.arguments['url'] as String);
      expect(uri.queryParameters['destination'], '41.3864,2.1705');
      expect(launched!.arguments['useWebView'], isFalse);
    });

    testWidgets('si no es pot obrir la ruta, avisa', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _launcher,
        (_) async => throw PlatformException(code: 'ACTIVITY_NOT_FOUND'),
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          _launcher,
          null,
        ),
      );

      await tester.pumpWidget(
        LocalizedTestApp(
          home: EventMobilityScreen(
            mobility: EventMobility.fromJson(_mobility(points: [_station()]))!,
            showMap: false,
          ),
        ),
      );
      await tester.tap(find.text('Ruta'));
      await tester.pumpAndSettle();

      expect(
        find.text('No s’ha pogut obrir la ruta a Google Maps'),
        findsOneWidget,
      );
    });

    testWidgets('un punt sense enllaç no té botó de ruta', (tester) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: EventMobilityScreen(
            mobility: EventMobility.fromJson(
              _mobility(points: [_station(mapsUrl: '')]),
            )!,
            showMap: false,
          ),
        ),
      );

      expect(find.byType(MobilityPointTile), findsOneWidget);
      expect(find.text('Ruta'), findsNothing);
    });
  });

  group('Si WayGo falla, la secció s’amaga (#350)', () {
    for (final (label, response)
        in <(String, FutureOr<http.Response> Function(http.Request))>[
          ('el backend diu available: false', (_) => _ok(_unavailable)),
          ('el backend respon 500', (_) => http.Response('{}', 500)),
          ('la resposta no és JSON', (_) => http.Response('<html>', 200)),
          ('no hi ha connexió', (_) => throw http.ClientException('offline')),
        ]) {
      testWidgets('quan $label, la resta de la fitxa funciona', (tester) async {
        await _showEvent(tester, _backend(response));

        expect(find.text('COM ARRIBAR-HI'), findsNothing);
        expect(find.text('Veure mobilitat'), findsNothing);
        expect(
          find.byKey(const ValueKey('event-mobility-section')),
          findsNothing,
        );
        // The detail is shown the same.
        expect(find.text('Concert'), findsOneWidget);
        expect(find.text('Veure ruta'), findsOneWidget);
        expect(find.text('Veure al mapa'), findsOneWidget);
      });
    }

    testWidgets('sense ubicació no es demana la mobilitat', (tester) async {
      final requests = <Uri>[];
      final event = {'id': 'evt-1', 'title': 'Concert'};
      await _showEvent(
        tester,
        _backend((_) => _ok(_mobility()), requests: requests, event: event),
      );

      expect(requests.where((url) => url.path.endsWith('/mobility')), isEmpty);
      expect(find.text('COM ARRIBAR-HI'), findsNothing);
    });

    testWidgets('mentre carrega no ocupa espai', (tester) async {
      final pending = Completer<http.Response>();
      await http.runWithClient(() async {
        await tester.pumpWidget(
          const LocalizedTestApp(home: EventDetailScreen(eventId: 'evt-1')),
        );
        await tester.pumpAndSettle();
      }, () => _backend((_) => pending.future));

      expect(find.text('Concert'), findsOneWidget);
      expect(find.text('COM ARRIBAR-HI'), findsNothing);

      pending.complete(_ok(_unavailable));
      await tester.pumpAndSettle();
      expect(find.text('COM ARRIBAR-HI'), findsNothing);
    });
  });
  group('Revisió de la PR #77', () {
    test('sense withinMeters (o 0), el resum fa servir 500 m', () {
      for (final within in [null, 0]) {
        final mobility = EventMobility.fromJson(
          _mobility(
            summary: {
              'bikeStations': 1,
              'freeSlots': 3,
              'chargingPoints': 0,
              'withinMeters': within,
            },
          ),
        )!;
        expect(mobility.summary.withinMeters, 500);
      }
    });

    testWidgets('dos punts sense id a la mateixa distància tenen marcador', (
      tester,
    ) async {
      final point = {..._station(distance: 80), 'id': null};
      await tester.pumpWidget(
        LocalizedTestApp(
          home: EventMobilityScreen(
            mobility: EventMobility.fromJson(
              _mobility(points: [point, point]),
            )!,
          ),
        ),
      );

      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      // The event and the two points, none overlapped.
      expect(map.markers, hasLength(3));
    });

    testWidgets(
      'sense origin, el mapa es centra al primer punt amb coordenades',
      (tester) async {
        final withoutPosition = {..._charger, 'lat': null, 'lng': null};
        await tester.pumpWidget(
          LocalizedTestApp(
            home: EventMobilityScreen(
              mobility: EventMobility.fromJson({
                ..._mobility(points: [withoutPosition, _station()]),
                'origin': null,
              })!,
            ),
          ),
        );

        final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
        expect(map.initialCameraPosition.target, const LatLng(41.3864, 2.1705));
        expect(map.markers, hasLength(1));
      },
    );

    testWidgets('sense cap coordenada, no es mostra el mini-mapa', (
      tester,
    ) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: EventMobilityScreen(
            mobility: EventMobility.fromJson({
              ..._mobility(
                points: [
                  {..._station(), 'lat': null, 'lng': null},
                ],
              ),
              'origin': null,
            })!,
          ),
        ),
      );

      expect(find.byType(GoogleMap), findsNothing);
      expect(find.byType(MobilityPointTile), findsOneWidget);
    });

    testWidgets('si canvia l’esdeveniment, torna a demanar la mobilitat', (
      tester,
    ) async {
      final api = _FakeMobilityApi({
        'evt-1': EventMobility.fromJson(_mobility())!,
        'evt-2': null,
      });
      Widget section(String id) => LocalizedTestApp(
        home: Scaffold(
          body: EventMobilitySection(
            eventId: id,
            municipality: 'Barcelona',
            api: api,
          ),
        ),
      );

      await tester.pumpWidget(section('evt-1'));
      await tester.pumpAndSettle();
      expect(find.text('Veure mobilitat'), findsOneWidget);

      await tester.pumpWidget(section('evt-2'));
      // While the new event loads, the data of the previous one is not shown.
      expect(find.text('Veure mobilitat'), findsNothing);
      await tester.pumpAndSettle();

      expect(api.requested, ['evt-1', 'evt-2']);
      expect(find.text('Veure mobilitat'), findsNothing);
    });
    testWidgets(
      'fora de Barcelona, explica que no hi ha mobilitat i no la demana',
      (tester) async {
        final api = _FakeMobilityApi({
          'evt-1': EventMobility.fromJson(_mobility())!,
        });

        await tester.pumpWidget(
          LocalizedTestApp(
            home: Scaffold(
              body: EventMobilitySection(
                eventId: 'evt-1',
                municipality: 'Santa Coloma de Gramenet',
                api: api,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(api.requested, isEmpty);
        expect(
          find.byKey(const ValueKey('event-mobility-out-of-area')),
          findsOneWidget,
        );
        expect(find.text('COM ARRIBAR-HI'), findsOneWidget);
        expect(find.textContaining('només estan disponibles'), findsOneWidget);
        expect(find.text('Veure mobilitat'), findsNothing);
      },
    );

    testWidgets('sense municipi, també ho explica', (tester) async {
      final api = _FakeMobilityApi({});

      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: EventMobilitySection(eventId: 'evt-1', api: api),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(api.requested, isEmpty);
      expect(
        find.byKey(const ValueKey('event-mobility-out-of-area')),
        findsOneWidget,
      );
    });

    testWidgets('si l’esdeveniment canvia a Barcelona, demana la mobilitat', (
      tester,
    ) async {
      final api = _FakeMobilityApi({
        'evt-2': EventMobility.fromJson(_mobility())!,
      });
      Widget section(String id, String town) => LocalizedTestApp(
        home: Scaffold(
          body: EventMobilitySection(eventId: id, municipality: town, api: api),
        ),
      );

      await tester.pumpWidget(section('evt-1', 'Girona'));
      await tester.pumpAndSettle();
      expect(find.textContaining('només estan disponibles'), findsOneWidget);

      await tester.pumpWidget(section('evt-2', 'Barcelona'));
      await tester.pumpAndSettle();

      expect(api.requested, ['evt-2']);
      expect(find.textContaining('només estan disponibles'), findsNothing);
      expect(find.text('Veure mobilitat'), findsOneWidget);
    });

    testWidgets('a Barcelona, si WayGo no torna res, la secció no surt', (
      tester,
    ) async {
      final api = _FakeMobilityApi({'evt-1': null});

      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: EventMobilitySection(
              eventId: 'evt-1',
              municipality: 'Barcelona',
              api: api,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(api.requested, ['evt-1']);
      expect(
        find.byKey(const ValueKey('event-mobility-section')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('event-mobility-out-of-area')),
        findsNothing,
      );
    });
  });

  group('isMobilityArea', () {
    test('accepta Barcelona sense mirar majúscules ni espais', () {
      expect(isMobilityArea('Barcelona'), isTrue);
      expect(isMobilityArea('  BARCELONA '), isTrue);
    });

    test('rebutja altres municipis i el municipi buit', () {
      expect(isMobilityArea('Santa Coloma de Gramenet'), isFalse);
      expect(isMobilityArea('Sant Cugat del Vallès'), isFalse);
      expect(isMobilityArea(''), isFalse);
      expect(isMobilityArea(null), isFalse);
    });
  });
}

class _FakeMobilityApi extends EventMobilityApi {
  _FakeMobilityApi(this._byEvent);

  final Map<String, EventMobility?> _byEvent;
  final requested = <String>[];

  @override
  Future<EventMobility?> fetchForEvent(
    String eventId, {
    int limit = EventMobilityApi.defaultLimit,
  }) async {
    requested.add(eventId);
    return _byEvent[eventId];
  }
}

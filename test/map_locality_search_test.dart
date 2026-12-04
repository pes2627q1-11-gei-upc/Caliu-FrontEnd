import 'support/localized_test_app.dart';

import 'dart:convert';

import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/locality_catalog.dart';
import 'package:caliu/data/map_location.dart';
import 'package:caliu/l10n/app_localizations_ca.dart';
import 'package:caliu/map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLocation {
  MapLocationService get service => MapLocationService(
    isServiceEnabled: () async => true,
    checkPermission: () async => LocationPermission.deniedForever,
    requestPermission: () async => LocationPermission.deniedForever,
    currentPosition: () async => const LatLng(41.4, 2.1),
    openAppSettings: () async => true,
    wasPermissionRequested: () async => true,
    markPermissionRequested: () async {},
  );
}

EventsApi _api(List<Uri> requests, {bool withEvent = false}) {
  return EventsApi(
    client: MockClient((request) async {
      requests.add(request.url);
      if (request.url.path.endsWith('/events/locations')) {
        return http.Response(
          jsonEncode({
            'locations': [
              {
                'comarca': 'Barcelonès',
                'municipality': "l'Hospitalet de Llobregat",
              },
              {'comarca': 'Garrotxa', 'municipality': 'Olot'},
            ],
          }),
          200,
        );
      }
      final municipality = request.url.queryParameters['municipality'];
      if (withEvent && municipality == 'Olot') {
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'e1',
                'title': 'Fira',
                'municipality': 'Olot',
                'comarca': 'Garrotxa',
                'location': {
                  'type': 'Point',
                  'coordinates': [2.48, 42.18],
                },
              },
            ],
            'page': 1,
            'limit': 250,
            'total': 1,
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({'items': [], 'page': 1, 'limit': 250, 'total': 0}),
        200,
      );
    }),
    baseUrl: 'http://127.0.0.1:3000',
  );
}

Future<void> _openMap(WidgetTester tester, EventsApi api) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: MapView(eventsApi: api, locationService: _FakeLocation().service),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  expect(find.byKey(const ValueKey('map-manual-place-search')), findsOneWidget);
  expect(find.byKey(const ValueKey('map-locality-field')), findsOneWidget);
}

Future<void> _pick(WidgetTester tester, String typed, String label) async {
  await tester.enterText(
    find.byKey(const ValueKey('map-locality-field')),
    typed,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(find.text(label, skipOffstage: false).last);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => LocalityCatalog.load());

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('sense ubicació, triar un municipi amb esdeveniments filtra', (
    tester,
  ) async {
    final requests = <Uri>[];
    await _openMap(tester, _api(requests, withEvent: true));
    await _pick(tester, 'olot', 'Olot · Garrotxa');

    expect(
      requests.any(
        (uri) =>
            uri.path.endsWith('/events') &&
            uri.queryParameters['municipality'] == 'Olot' &&
            uri.queryParameters['comarca'] == 'Garrotxa',
      ),
      isTrue,
    );
    expect(find.byKey(const ValueKey('map-locality-empty')), findsNothing);
  });

  testWidgets('una localitat sense esdeveniments mostra l\'estat buit', (
    tester,
  ) async {
    final requests = <Uri>[];
    await _openMap(tester, _api(requests));
    await _pick(tester, 'abella', 'Abella de la Conca · Pallars Jussà');

    expect(
      requests.any(
        (uri) =>
            uri.queryParameters['municipality'] == 'Abella de la Conca' &&
            uri.queryParameters['comarca'] == 'Pallars Jussà',
      ),
      isTrue,
    );
    expect(find.byKey(const ValueKey('map-locality-empty')), findsOneWidget);
    expect(find.text(AppLocalizationsCa().mapNoEventsForPlace), findsOneWidget);
  });

  testWidgets(
    'l\'article del catàleg es consulta amb el nom dels esdeveniments',
    (tester) async {
      final requests = <Uri>[];
      await _openMap(tester, _api(requests));
      await _pick(
        tester,
        'hospitalet',
        "Hospitalet de Llobregat, l' · Barcelonès",
      );

      expect(
        requests.any(
          (uri) =>
              uri.queryParameters['municipality'] ==
                  "l'Hospitalet de Llobregat" &&
              uri.queryParameters['comarca'] == 'Barcelonès',
        ),
        isTrue,
      );
    },
  );
}

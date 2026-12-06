import 'support/localized_test_app.dart';

import 'dart:convert';

import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/locality_catalog.dart';
import 'package:caliu/data/location_preference.dart';
import 'package:caliu/data/map_location.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_localizations_ca.dart';
import 'package:caliu/map_view.dart';
import 'package:caliu/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLocation {
  _FakeLocation({
    this.preference,
    this.permission = LocationPermission.deniedForever,
  });

  final LocationPreference? preference;
  final LocationPermission permission;
  int requestCalls = 0;
  int positionCalls = 0;

  MapLocationService get service => MapLocationService(
    preference: preference,
    isServiceEnabled: () async => true,
    checkPermission: () async => permission,
    requestPermission: () async {
      requestCalls++;
      return permission;
    },
    currentPosition: () async {
      positionCalls++;
      return const LatLng(41.4, 2.1);
    },
    openAppSettings: () async => true,
    wasPermissionRequested: () async => true,
    markPermissionRequested: () async {},
  );
}

EventsApi _api(
  List<Uri> requests, {
  bool withEvent = false,
  bool withCoordinates = true,
}) {
  return EventsApi(
    client: MockClient((request) async {
      requests.add(request.url);
      if (request.url.path.endsWith('/events/categories')) {
        return http.Response('{"categories":[]}', 200);
      }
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
                if (withCoordinates)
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

Future<void> _openMap(
  WidgetTester tester,
  EventsApi api, {
  _FakeLocation? fake,
  Locale locale = const Locale('ca'),
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      home: MapView(
        eventsApi: api,
        locationService: (fake ?? _FakeLocation()).service,
      ),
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

  testWidgets('suggereix a partir de 2 lletres i filtra mentre s\'escriu', (
    tester,
  ) async {
    await _openMap(tester, _api([]));
    final field = find.byKey(const ValueKey('map-locality-field'));
    await tester.enterText(field, 'a');
    await tester.pump();
    expect(find.text('Abella de la Conca · Pallars Jussà'), findsNothing);
    expect(find.byType(ListView), findsNothing);

    await tester.enterText(field, 'ab');
    await tester.pump();
    expect(find.text('Abella de la Conca · Pallars Jussà'), findsOneWidget);
    expect(find.text('Abrera · Baix Llobregat'), findsOneWidget);

    await tester.enterText(field, 'abr');
    await tester.pump();
    expect(find.text('Abella de la Conca · Pallars Jussà'), findsNothing);
    expect(find.text('Abrera · Baix Llobregat'), findsOneWidget);

    await tester.enterText(field, 'gar');
    await tester.pump();
    expect(find.text('Garrotxa'), findsOneWidget);
    expect(find.text('Abrera · Baix Llobregat'), findsNothing);
  });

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
    expect(
      tester.widget<GoogleMap>(find.byType(GoogleMap)).markers,
      hasLength(1),
    );

    requests.clear();
    await tester.tap(find.byTooltip(AppLocalizationsCa().mapSearch));
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
    final query = requests
        .singleWhere((uri) => uri.path.endsWith('/events'))
        .queryParameters;
    expect(query['municipality'], 'Olot');
    expect(query['comarca'], 'Garrotxa');
    expect(find.text('Fira'), findsOneWidget);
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
    expect(tester.widget<GoogleMap>(find.byType(GoogleMap)).markers, isEmpty);

    requests.clear();
    await tester.tap(find.byTooltip(AppLocalizationsCa().mapSearch));
    await tester.pumpAndSettle();
    expect(
      requests.any(
        (uri) => uri.queryParameters['municipality'] == 'Abella de la Conca',
      ),
      isTrue,
    );
    expect(find.text(AppLocalizationsCa().searchEmpty), findsOneWidget);
  });

  testWidgets(
    'sense tria al mapa el llistat continua sense filtre de localitat',
    (tester) async {
      final requests = <Uri>[];
      await _openMap(tester, _api(requests));
      requests.clear();
      await tester.tap(find.byTooltip(AppLocalizationsCa().mapSearch));
      await tester.pumpAndSettle();
      final query = requests
          .singleWhere((uri) => uri.path.endsWith('/events'))
          .queryParameters;
      expect(query, isNot(contains('comarca')));
      expect(query, isNot(contains('municipality')));
      expect(
        tester.widget<SearchScreen>(find.byType(SearchScreen)).initialLocation,
        isNull,
      );
    },
  );

  for (final disabledByUser in [false, true]) {
    testWidgets('cerca sense GPS (preferència desactivada: $disabledByUser)', (
      tester,
    ) async {
      final preference = LocationPreference(
        preferences: await SharedPreferences.getInstance(),
      );
      await preference.setEnabled(!disabledByUser);
      addTearDown(preference.dispose);
      final fake = _FakeLocation(
        preference: preference,
        permission: disabledByUser
            ? LocationPermission.whileInUse
            : LocationPermission.denied,
      );
      final requests = <Uri>[];
      await _openMap(tester, _api(requests, withEvent: true), fake: fake);
      await _pick(tester, 'olot', 'Olot · Garrotxa');
      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      expect(map.myLocationEnabled, isFalse);
      expect(map.markers, hasLength(1));
      expect(fake.requestCalls, 0);
      expect(fake.positionCalls, 0);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final locale in ['ca', 'es', 'en']) {
    testWidgets('estat buit i falta de coordenades en $locale', (tester) async {
      await _openMap(tester, _api([]), locale: Locale(locale));
      await _pick(tester, 'olot', 'Olot · Garrotxa');
      final strings = AppLocalizations.of(tester.element(find.byType(MapView)));
      final emptyMessage = tester
          .widget<Text>(find.byKey(const ValueKey('map-locality-empty')))
          .data;
      expect(emptyMessage, strings.mapNoEventsForPlace);

      await tester.pumpWidget(const SizedBox.shrink());
      await _openMap(
        tester,
        _api([], withEvent: true, withCoordinates: false),
        locale: Locale(locale),
      );
      await _pick(tester, 'olot', 'Olot · Garrotxa');
      final noCoordinatesMessage = tester
          .widget<Text>(find.byKey(const ValueKey('map-locality-empty')))
          .data;
      expect(noCoordinatesMessage, strings.mapNoCoordinatesForPlace);

      await tester.tap(find.byTooltip(strings.mapSearch));
      await tester.pumpAndSettle();
      expect(find.text('Fira'), findsOneWidget);
    });
  }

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

  testWidgets('editar el text sense la X treu el filtre de localitat', (
    tester,
  ) async {
    final requests = <Uri>[];
    await _openMap(tester, _api(requests, withEvent: true));
    await _pick(tester, 'olot', 'Olot · Garrotxa');
    expect(
      requests.any(
        (uri) =>
            uri.path.endsWith('/events') &&
            uri.queryParameters['municipality'] == 'Olot',
      ),
      isTrue,
    );

    await tester.enterText(
      find.byKey(const ValueKey('map-locality-field')),
      'Olot · Garrotxa i més',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    requests.clear();
    await tester.tap(find.byTooltip(AppLocalizationsCa().mapSearch));
    await tester.pumpAndSettle();
    final query = requests
        .singleWhere((uri) => uri.path.endsWith('/events'))
        .queryParameters;
    expect(query, isNot(contains('comarca')));
    expect(query, isNot(contains('municipality')));
    expect(
      tester.widget<SearchScreen>(find.byType(SearchScreen)).initialLocation,
      isNull,
    );
  });
}

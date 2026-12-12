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
import 'package:caliu/theme/caliu_colors.dart';
import 'package:caliu/widgets/caliu_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  testWidgets('el camp del mapa comparteix l\'aspecte del cercador d\'Inici', (
    tester,
  ) async {
    await _openMap(tester, _api([]));
    final mapField = tester.widget<TextField>(
      find.byKey(const ValueKey('map-locality-field')),
    );
    final decoration = mapField.decoration!;
    final mapFieldHeight = tester
        .getSize(find.byKey(const ValueKey('map-locality-field')))
        .height;
    expect(decoration.hintText, AppLocalizationsCa().mapLocalityHint);
    expect(
      tester
          .widget<Material>(
            find.byKey(const ValueKey('map-manual-place-search')),
          )
          .color,
      CaliuColors.maroonDeep,
    );
    final separator =
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byKey(
                          const ValueKey('map-manual-place-search'),
                        ),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(separator.border!.bottom, const BorderSide(color: CaliuColors.red));

    await tester.pumpWidget(
      LocalizedTestApp(
        home: SearchScreen(api: _api([]), homeHeader: const SizedBox.shrink()),
      ),
    );
    await tester.pumpAndSettle();
    final homeBar = tester.widget<SearchBar>(find.byType(SearchBar));
    expect(decoration.fillColor, homeBar.backgroundColor!.resolve({}));
    expect(mapField.style, homeBar.textStyle!.resolve({}));
    expect(decoration.hintStyle, homeBar.hintStyle!.resolve({}));
    final hintColor = decoration.hintStyle!.color!;
    final textColor = mapField.style!.color!;
    expect(hintColor.withValues(alpha: 1), textColor);
    expect(hintColor.a, greaterThan(0));
    expect(hintColor.a, lessThan(textColor.a));
    expect(decoration.prefixIcon, same(homeBar.leading));
    final border = decoration.enabledBorder! as OutlineInputBorder;
    expect(border.borderSide, homeBar.side!.resolve({}));
    expect(
      border.borderRadius,
      (homeBar.shape!.resolve({})! as RoundedRectangleBorder).borderRadius,
    );
    expect(decoration.focusedBorder, border);
    expect(mapFieldHeight, tester.getSize(find.byType(SearchBar)).height);
  });

  for (final width in [320.0, 800.0]) {
    testWidgets('suggeriments arrodonits amb amplada del camp a $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _openMap(tester, _api([]));
      final field = find.byKey(const ValueKey('map-locality-field'));
      await tester.enterText(field, 'ab');
      await tester.pumpAndSettle();
      final suggestions = find.byType(CaliuSearchSuggestions<LocalityOption>);
      final panel = find.descendant(
        of: suggestions,
        matching: find.byType(Material),
      );
      expect(tester.getSize(panel).width, tester.getSize(field).width);
      expect(tester.getTopLeft(panel).dx, tester.getTopLeft(field).dx);
      final material = tester.widget<Material>(panel);
      expect(material.color, CaliuColors.beige);
      expect(
        material.borderRadius,
        const BorderRadius.all(Radius.circular(16)),
      );
      expect(material.clipBehavior, Clip.antiAlias);
      expect(
        tester.widget<Text>(find.text('Abrera · Baix Llobregat')).style!.color,
        CaliuColors.maroonDeep,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(AutocompleteHighlightedOption.of(tester.element(suggestions)), 1);
      final clear = tester.widget<IconButton>(
        find.descendant(of: field, matching: find.byType(IconButton)),
      );
      expect(clear.color, CaliuColors.beige);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(field).controller!.text,
        'Abrera · Baix Llobregat',
      );
      expect(suggestions, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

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

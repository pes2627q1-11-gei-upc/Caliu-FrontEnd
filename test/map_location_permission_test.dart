import 'support/localized_test_app.dart';

import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/initial_permissions.dart';
import 'package:caliu/data/location_preference.dart';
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

/// Controls permissions / GPS without a native channel.
class _FakeLocation {
  _FakeLocation({
    this.permission = LocationPermission.denied,
    this.requestResult = LocationPermission.whileInUse,
    this.wasAsked = false,
    this.isWeb = false,
    this.settingsOpen = true,
    this.preference,
  });

  /// As in the browser: there are no system settings to open.
  final bool isWeb;

  /// What the system returns when opening the settings.
  final bool settingsOpen;
  final LocationPreference? preference;

  bool serviceEnabled = true;
  LocationPermission permission;
  LocationPermission requestResult;
  bool wasAsked;
  LatLng position = const LatLng(41.4, 2.1);
  int openSettingsCalls = 0;
  int requestCalls = 0;
  int positionCalls = 0;
  final requestedMethods = <String>[];

  MapLocationService get service => MapLocationService(
    preference: preference,
    isServiceEnabled: () async {
      requestedMethods.add('isServiceEnabled');
      return serviceEnabled;
    },
    checkPermission: () async {
      requestedMethods.add('checkPermission');
      return permission;
    },
    requestPermission: () async {
      requestedMethods.add('requestPermission');
      requestCalls++;
      permission = requestResult;
      return requestResult;
    },
    currentPosition: () async {
      requestedMethods.add('currentPosition');
      positionCalls++;
      return position;
    },
    openAppSettings: () async {
      requestedMethods.add('openAppSettings');
      openSettingsCalls++;
      return settingsOpen;
    },
    isWeb: isWeb,
    wasPermissionRequested: () async => wasAsked,
    markPermissionRequested: () async {
      requestedMethods.add('markPermissionRequested');
      wasAsked = true;
    },
  );
}

class _Session implements AuthSessionStore {
  _Session(this.token);

  String? token;

  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> saveToken(String value) async => token = value;
  @override
  Future<void> clear() async => token = null;
}

EventsApi _api({List<Map<String, dynamic>> locations = const []}) {
  return EventsApi(
    client: MockClient((request) async {
      if (request.url.path.endsWith('/events/locations')) {
        return http.Response(jsonEncode({'locations': locations}), 200);
      }
      return http.Response(
        jsonEncode({'items': [], 'page': 1, 'limit': 250, 'total': 0}),
        200,
      );
    }),
    baseUrl: 'http://127.0.0.1:3000',
  );
}

Future<void> _pumpMap(
  WidgetTester tester, {
  required _FakeLocation fake,
  EventsApi? api,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: MapView(eventsApi: api ?? _api(), locationService: fake.service),
    ),
  );
  // Lets the bootstrap finish (check + possible dialog).
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => LocalityCatalog.load());

  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final token in [null, 'session']) {
    testWidgets('en obrir el mapa ${token == null ? 'sense' : 'amb'} sessió', (
      tester,
    ) async {
      final fake = _FakeLocation(requestResult: LocationPermission.denied);
      final session = _Session(token);
      final api = _api();
      Widget map(bool active) => LocalizedTestApp(
        home: MapView(
          isActive: active,
          requestPermissionOnStart: false,
          authSession: session,
          eventsApi: api,
          locationService: fake.service,
        ),
      );
      final rationale = find.byKey(const ValueKey('map-location-rationale'));
      await tester.pumpWidget(map(false));
      await tester.pumpAndSettle();
      expect(rationale, findsNothing);
      expect(fake.requestCalls, 0);

      await tester.pumpWidget(map(true));
      // The location keeps loading while the rationale waits for an answer.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      if (token != null) {
        expect(rationale, findsNothing);
        expect(fake.requestCalls, 0);
        return;
      }

      expect(rationale, findsOneWidget);
      expect(fake.requestCalls, 0);
      await tester.tap(find.text(AppLocalizationsCa().mapRationaleContinue));
      await tester.pumpAndSettle();
      expect(fake.requestCalls, 1);
      expect(fake.wasAsked, isTrue);

      // Reopening the map after denying does not show the rationale again.
      await tester.pumpWidget(map(false));
      await tester.pumpAndSettle();
      await tester.pumpWidget(map(true));
      await tester.pumpAndSettle();
      expect(rationale, findsNothing);
      expect(fake.requestCalls, 1);

      // A later login asks for push, but does not repeat the location.
      await session.saveToken('new-session');
      var pushRequests = 0;
      final initial = InitialPermissions(
        session: session,
        enablePush: () async => pushRequests++,
        location: fake.service,
        preferences: await SharedPreferences.getInstance(),
      );
      await tester.runAsync(() => initial.requestOnce(canRequest: () => true));
      expect(pushRequests, 1);
      expect(fake.requestCalls, 1);
    });
  }

  testWidgets('sense sessió respecta la preferència d’ubicació desactivada', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final preference = LocationPreference(preferences: prefs);
    addTearDown(preference.dispose);
    await preference.setEnabled(false);
    final fake = _FakeLocation(preference: preference);
    await tester.pumpWidget(
      LocalizedTestApp(
        home: MapView(
          requestPermissionOnStart: false,
          authSession: _Session(null),
          eventsApi: _api(),
          locationService: fake.service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('map-location-rationale')), findsNothing);
    expect(fake.requestCalls, 0);
    expect(fake.positionCalls, 0);
    expect(
      find.text(AppLocalizationsCa().mapBannerDisabledByUser),
      findsOneWidget,
    );
  });

  testWidgets('a la principal el mapa ocult no demana permisos', (
    tester,
  ) async {
    final fake = _FakeLocation();
    final api = _api();
    Widget map(bool active) => LocalizedTestApp(
      home: MapView(
        isActive: active,
        requestPermissionOnStart: false,
        authSession: _Session('session'),
        eventsApi: api,
        locationService: fake.service,
      ),
    );
    await tester.pumpWidget(map(false));
    await tester.pumpAndSettle();
    expect(fake.requestCalls, 0);
    expect(find.byKey(const ValueKey('map-location-rationale')), findsNothing);

    // The initial flow granted location while the map was hidden.
    fake.permission = LocationPermission.whileInUse;
    await tester.pumpWidget(map(true));
    await tester.pumpAndSettle();
    expect(fake.requestCalls, 0);
    expect(fake.positionCalls, 1);
    expect(
      tester.widget<GoogleMap>(find.byType(GoogleMap)).myLocationEnabled,
      isTrue,
    );
  });

  testWidgets(
    'granted: sense banner de denegació, amb ubicació i sense demanar de nou',
    (tester) async {
      final fake = _FakeLocation(
        permission: LocationPermission.whileInUse,
        wasAsked: true,
      );
      await _pumpMap(tester, fake: fake);

      expect(
        find.byKey(const ValueKey('map-location-rationale')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('map-location-banner')), findsNothing);
      expect(
        find.byKey(const ValueKey('map-manual-place-search')),
        findsNothing,
      );
      expect(fake.requestCalls, 0);
      expect(fake.positionCalls, 1);

      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      expect(map.myLocationEnabled, isTrue);
    },
  );

  testWidgets(
    'denied ja demanat: mode sense ubicació, cerca manual, sense request',
    (tester) async {
      final fake = _FakeLocation(
        permission: LocationPermission.denied,
        wasAsked: true,
      );
      await _pumpMap(
        tester,
        fake: fake,
        api: _api(
          locations: const [
            {'comarca': 'Garrotxa', 'municipality': 'Olot'},
            {'comarca': 'Barcelonès', 'municipality': 'Barcelona'},
          ],
        ),
      );
      await tester.pump(); // catalog
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.byKey(const ValueKey('map-location-rationale')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('map-location-banner')), findsOneWidget);
      expect(find.text(AppLocalizationsCa().mapBannerDenied), findsOneWidget);
      expect(
        find.byKey(const ValueKey('map-manual-place-search')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('map-locality-field')), findsOneWidget);
      expect(find.byKey(const ValueKey('map-location-settings')), findsNothing);
      expect(fake.requestCalls, 0);
      expect(fake.positionCalls, 0);

      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      expect(map.myLocationEnabled, isFalse);

      // Rebuild: it does not ask again.
      await tester.pumpWidget(
        LocalizedTestApp(
          home: MapView(
            eventsApi: _api(
              locations: const [
                {'comarca': 'Garrotxa', 'municipality': 'Olot'},
              ],
            ),
            locationService: fake.service,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(fake.requestCalls, 0);
    },
  );

  testWidgets('permanently denied: banner + Configuració obre settings', (
    tester,
  ) async {
    final fake = _FakeLocation(
      permission: LocationPermission.deniedForever,
      wasAsked: true,
    );
    await _pumpMap(tester, fake: fake);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.text(AppLocalizationsCa().mapBannerDeniedForever),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('map-location-settings')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('map-manual-place-search')),
      findsOneWidget,
    );

    final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
    expect(map.myLocationEnabled, isFalse);

    await tester.tap(find.byKey(const ValueKey('map-location-settings')));
    await tester.pump();
    expect(fake.openSettingsCalls, 1);
    expect(fake.requestCalls, 0);
  });

  testWidgets('primer cop: mostra raó abans de requestPermission', (
    tester,
  ) async {
    final fake = _FakeLocation(
      permission: LocationPermission.denied,
      requestResult: LocationPermission.whileInUse,
      wasAsked: false,
    );
    await _pumpMap(tester, fake: fake);

    expect(
      find.byKey(const ValueKey('map-location-rationale')),
      findsOneWidget,
    );
    expect(fake.requestCalls, 0);

    await tester.tap(find.text(AppLocalizationsCa().mapRationaleContinue));
    await tester.pumpAndSettle();

    expect(fake.requestCalls, 1);
    expect(fake.wasAsked, isTrue);
    expect(fake.positionCalls, 1);
    expect(find.byKey(const ValueKey('map-location-rationale')), findsNothing);
    expect(find.byKey(const ValueKey('map-location-banner')), findsNothing);

    final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
    expect(map.myLocationEnabled, isTrue);
  });

  testWidgets('primer cop: cancel·lar la raó no crida requestPermission', (
    tester,
  ) async {
    final fake = _FakeLocation(
      permission: LocationPermission.denied,
      wasAsked: false,
    );
    await _pumpMap(tester, fake: fake);

    expect(
      find.byKey(const ValueKey('map-location-rationale')),
      findsOneWidget,
    );
    await tester.tap(find.text(AppLocalizationsCa().mapRationaleNotNow));
    await tester.pumpAndSettle();

    expect(fake.requestCalls, 0);
    // «Ara no» also marks it as requested: the rationale is not shown again.
    expect(fake.wasAsked, isTrue);
    expect(
      find.byKey(const ValueKey('map-manual-place-search')),
      findsOneWidget,
    );
    expect(find.text(AppLocalizationsCa().mapBannerDenied), findsOneWidget);
  });

  testWidgets(
    'en tornar de configuració (resumed) recomprova ubicació sense demanar',
    (tester) async {
      final fake = _FakeLocation(
        permission: LocationPermission.deniedForever,
        wasAsked: true,
      );
      await _pumpMap(tester, fake: fake);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const ValueKey('map-location-banner')), findsOneWidget);
      expect(
        tester.widget<GoogleMap>(find.byType(GoogleMap)).myLocationEnabled,
        isFalse,
      );

      // The user has enabled the permission in Settings.
      fake.permission = LocationPermission.whileInUse;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(fake.requestCalls, 0);
      expect(fake.positionCalls, 1);
      expect(find.byKey(const ValueKey('map-location-banner')), findsNothing);
      expect(
        tester.widget<GoogleMap>(find.byType(GoogleMap)).myLocationEnabled,
        isTrue,
      );
    },
  );

  testWidgets('resumed amb permís encara denegat manté el filtre de lloc', (
    tester,
  ) async {
    final fake = _FakeLocation(
      permission: LocationPermission.deniedForever,
      wasAsked: true,
    );
    await _pumpMap(
      tester,
      fake: fake,
      api: _api(
        locations: const [
          {'comarca': 'Garrotxa', 'municipality': 'Olot'},
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('map-locality-field')),
      'garr',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Garrotxa').hitTestable().last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('map-locality-field')))
          .controller
          ?.text,
      'Garrotxa',
    );
    expect(
      find.text(AppLocalizationsCa().mapBannerDeniedForever),
      findsOneWidget,
    );

    // Still without location (e.g. normal denial after settings).
    fake.permission = LocationPermission.denied;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fake.requestCalls, 0);
    expect(fake.positionCalls, 0);
    expect(
      tester.widget<GoogleMap>(find.byType(GoogleMap)).myLocationEnabled,
      isFalse,
    );
    expect(find.text(AppLocalizationsCa().mapBannerDenied), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('map-locality-field')))
          .controller
          ?.text,
      'Garrotxa',
    );
  });

  group('Configuració de la ubicació des del navegador', () {
    final help = find.byKey(const ValueKey('location-settings-help'));

    testWidgets('al navegador, el botó del bàner explica com activar-la', (
      tester,
    ) async {
      final fake = _FakeLocation(
        permission: LocationPermission.deniedForever,
        wasAsked: true,
        isWeb: true,
      );
      await _pumpMap(tester, fake: fake);

      await tester.tap(find.byKey(const ValueKey('map-location-settings')));
      await tester.pumpAndSettle();

      expect(help, findsOneWidget);
      expect(find.text(AppLocalizationsCa().locationHelpBody), findsOneWidget);
      expect(find.textContaining('Configuració del lloc web'), findsOneWidget);
      expect(fake.openSettingsCalls, 0);

      await tester.tap(find.text(AppLocalizationsCa().locationHelpOk));
      await tester.pumpAndSettle();
      expect(help, findsNothing);
    });

    testWidgets('si el sistema no obre la configuració, també s\'explica', (
      tester,
    ) async {
      final fake = _FakeLocation(
        permission: LocationPermission.deniedForever,
        wasAsked: true,
        settingsOpen: false,
      );
      await _pumpMap(tester, fake: fake);

      await tester.tap(find.byKey(const ValueKey('map-location-settings')));
      await tester.pumpAndSettle();

      expect(fake.openSettingsCalls, 1);
      expect(help, findsOneWidget);
      expect(find.text(AppLocalizationsCa().locationAppBody), findsOneWidget);
      expect(find.text(AppLocalizationsCa().locationHelpBody), findsNothing);
    });

    testWidgets(
      'al navegador, el botó del mapa no ofereix obrir la configuració',
      (tester) async {
        final fake = _FakeLocation(
          permission: LocationPermission.deniedForever,
          requestResult: LocationPermission.deniedForever,
          wasAsked: true,
          isWeb: true,
        );
        await _pumpMap(tester, fake: fake);

        await tester.tap(
          find.byTooltip(AppLocalizationsCa().mapEnableLocation),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(AppLocalizationsCa().mapOpenSettingsTitle),
          findsNothing,
        );
        expect(help, findsOneWidget);
        expect(fake.openSettingsCalls, 0);
      },
    );

    testWidgets(
      'al mòbil, el botó del mapa demana confirmació i obre la configuració',
      (tester) async {
        final fake = _FakeLocation(
          permission: LocationPermission.deniedForever,
          requestResult: LocationPermission.deniedForever,
          wasAsked: true,
        );
        await _pumpMap(tester, fake: fake);

        await tester.tap(
          find.byTooltip(AppLocalizationsCa().mapEnableLocation),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(AppLocalizationsCa().mapOpenSettingsTitle),
          findsOneWidget,
        );

        await tester.tap(
          find.text(AppLocalizationsCa().mapOpenSettingsConfirm),
        );
        await tester.pumpAndSettle();

        expect(fake.openSettingsCalls, 1);
        expect(help, findsNothing);
      },
    );
  });

  group('MapLocationService.openAppSettings', () {
    test('al navegador retorna false sense cridar el sistema', () async {
      var calls = 0;
      final service = MapLocationService(
        isWeb: true,
        openAppSettings: () async {
          calls++;
          return true;
        },
      );
      expect(service.canOpenSettings, isFalse);
      expect(await service.openAppSettings(), isFalse);
      expect(calls, 0);
    });

    test('si el sistema falla retorna false', () async {
      final service = MapLocationService(
        isWeb: false,
        openAppSettings: () async => throw Exception('sense configuració'),
      );
      expect(service.canOpenSettings, isTrue);
      expect(await service.openAppSettings(), isFalse);
    });
  });
}

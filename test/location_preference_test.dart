import 'dart:convert';

import 'package:caliu/data/activity_api.dart';
import 'package:caliu/data/attended_api.dart';
import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/avatar_api.dart';
import 'package:caliu/data/avatar_controller.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/data/location_preference.dart';
import 'package:caliu/data/map_location.dart';
import 'package:caliu/l10n/app_localizations_ca.dart';
import 'package:caliu/l10n/app_localizations_en.dart';
import 'package:caliu/l10n/app_localizations_es.dart';
import 'package:caliu/map_view.dart';
import 'package:caliu/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/favorites_mocks.dart';
import 'support/localized_test_app.dart';

class _FakeLocation {
  _FakeLocation(this.preference);

  final LocationPreference preference;
  int serviceCalls = 0;
  int permissionChecks = 0;
  int requestCalls = 0;
  int positionCalls = 0;
  int openSettingsCalls = 0;
  bool settingsOpen = true;

  MapLocationService get service => MapLocationService(
    preference: preference,
    isServiceEnabled: () async {
      serviceCalls++;
      return true;
    },
    checkPermission: () async {
      permissionChecks++;
      return LocationPermission.whileInUse;
    },
    requestPermission: () async {
      requestCalls++;
      return LocationPermission.whileInUse;
    },
    currentPosition: () async {
      positionCalls++;
      return const LatLng(41.4, 2.1);
    },
    openAppSettings: () async {
      openSettingsCalls++;
      return settingsOpen;
    },
    wasPermissionRequested: () async => true,
    markPermissionRequested: () async {},
  );
}

Future<LocationPreference> _preference({
  Map<String, Object> initial = const {},
}) async {
  SharedPreferences.setMockInitialValues(initial);
  final preference = LocationPreference(
    preferences: await SharedPreferences.getInstance(),
  );
  addTearDown(preference.dispose);
  return preference;
}

EventsApi _eventsApi() {
  return EventsApi(
    client: MockClient((request) async {
      if (request.url.path.endsWith('/events/locations')) {
        return http.Response(jsonEncode({'locations': []}), 200);
      }
      return http.Response(
        jsonEncode({'items': [], 'page': 1, 'limit': 250, 'total': 0}),
        200,
      );
    }),
    baseUrl: 'http://127.0.0.1:3000',
  );
}

Future<void> _pumpMap(WidgetTester tester, _FakeLocation fake) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: MapView(eventsApi: _eventsApi(), locationService: fake.service),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

class _MemorySession implements AuthSessionStore {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> saveToken(String value) async {}

  @override
  Future<void> clear() async {}
}

Future<void> _pumpProfile(
  WidgetTester tester,
  _FakeLocation fake, {
  Locale locale = const Locale('ca'),
}) async {
  final client = MockClient((request) async {
    if (request.url.path == '/health') {
      return http.Response('{"status":"ok","service":"test"}', 200);
    }
    if (request.url.path == '/health/chatbot') {
      return http.Response('{"status":"ok","service":"python-service"}', 200);
    }
    throw StateError('Crida inesperada: ${request.url}');
  });
  final favorites = FavoritesController(
    MockFavoritesApi(seed: const [], latency: Duration.zero),
  );
  final avatar = AvatarController(MockAvatarApi(latency: Duration.zero));
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    client.close();
    favorites.dispose();
    avatar.dispose();
  });
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      home: ProfileScreen(
        locationService: fake.service,
        authSession: _MemorySession(),
        authApi: AuthApi(client: client, baseUrl: 'http://localhost:3000'),
        eventsApi: EventsApi(client: client, baseUrl: 'http://localhost:3000'),
        favorites: favorites,
        avatar: avatar,
        activityApi: MockActivityApi(seed: const [], latency: Duration.zero),
        attendedApi: MockAttendedApi(seed: const [], latency: Duration.zero),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _showLocationSetting(WidgetTester tester) async {
  final toggle = find.byKey(const Key('toggle-location'));
  await tester.ensureVisible(toggle);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocationPreference', () {
    test('per defecte està activada', () async {
      final preference = await _preference();
      await preference.load();
      expect(preference.enabled, isTrue);
    });

    test('desa el valor i el recupera', () async {
      final preference = await _preference();
      await preference.setEnabled(false);
      expect(preference.enabled, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(LocationPreference.preferenceKey), isFalse);

      final reloaded = LocationPreference(preferences: prefs);
      addTearDown(reloaded.dispose);
      await reloaded.load();
      expect(reloaded.enabled, isFalse);
    });

    test('avisa els oients en canviar', () async {
      final preference = await _preference();
      var notified = 0;
      preference.addListener(() => notified++);
      await preference.setEnabled(false);
      await preference.setEnabled(false);
      await preference.setEnabled(true);
      expect(notified, 2);
    });
  });

  group('MapLocationService', () {
    test('desactivada: no demana permís ni llegeix la posició', () async {
      final preference = await _preference();
      await preference.setEnabled(false);
      final fake = _FakeLocation(preference);
      final service = fake.service;

      expect(await service.isLocationAllowed(), isFalse);
      expect(await service.requestPermission(), LocationPermission.denied);
      await expectLater(service.currentPosition(), throwsStateError);
      expect(fake.requestCalls, 0);
      expect(fake.positionCalls, 0);
    });

    test('activada: delega en el GPS', () async {
      final preference = await _preference();
      final fake = _FakeLocation(preference);
      final service = fake.service;

      expect(await service.requestPermission(), LocationPermission.whileInUse);
      expect(await service.currentPosition(), const LatLng(41.4, 2.1));
      expect(fake.requestCalls, 1);
      expect(fake.positionCalls, 1);
    });
  });

  group('Mapa', () {
    testWidgets('desactivada: mode sense ubicació i cap lectura de GPS', (
      tester,
    ) async {
      final preference = await _preference(
        initial: {LocationPreference.preferenceKey: false},
      );
      final fake = _FakeLocation(preference);
      await _pumpMap(tester, fake);

      expect(
        find.text(AppLocalizationsCa().mapBannerDisabledByUser),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('map-location-settings')), findsNothing);
      expect(
        find.byKey(const ValueKey('map-manual-place-search')),
        findsOneWidget,
      );
      expect(
        tester.widget<GoogleMap>(find.byType(GoogleMap)).myLocationEnabled,
        isFalse,
      );
      expect(fake.serviceCalls, 0);
      expect(fake.permissionChecks, 0);
      expect(fake.requestCalls, 0);
      expect(fake.positionCalls, 0);
    });

    testWidgets('en desactivar-la amb el mapa obert passa a sense ubicació', (
      tester,
    ) async {
      final preference = await _preference();
      final fake = _FakeLocation(preference);
      await _pumpMap(tester, fake);

      expect(find.byKey(const ValueKey('map-location-banner')), findsNothing);
      expect(fake.positionCalls, 1);

      await preference.setEnabled(false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.text(AppLocalizationsCa().mapBannerDisabledByUser),
        findsOneWidget,
      );
      expect(
        tester.widget<GoogleMap>(find.byType(GoogleMap)).myLocationEnabled,
        isFalse,
      );
      expect(fake.positionCalls, 1);
    });

    testWidgets('en tornar-la a activar recupera la ubicació', (tester) async {
      final preference = await _preference(
        initial: {LocationPreference.preferenceKey: false},
      );
      final fake = _FakeLocation(preference);
      await _pumpMap(tester, fake);
      expect(fake.positionCalls, 0);

      await preference.setEnabled(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(fake.positionCalls, 1);
      expect(find.byKey(const ValueKey('map-location-banner')), findsNothing);
      expect(
        tester.widget<GoogleMap>(find.byType(GoogleMap)).myLocationEnabled,
        isTrue,
      );
    });
  });

  group('Perfil', () {
    testWidgets('mostra l\'interruptor activat per defecte', (tester) async {
      final preference = await _preference();
      final fake = _FakeLocation(preference);
      await _pumpProfile(tester, fake);
      await _showLocationSetting(tester);

      expect(find.text(AppLocalizationsCa().locationPrefTitle), findsOneWidget);
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('toggle-location')))
            .value,
        isTrue,
      );
      expect(
        find.text(AppLocalizationsCa().locationPrefOnSubtitle),
        findsOneWidget,
      );
    });

    testWidgets('desactivar-lo desa la preferència', (tester) async {
      final preference = await _preference();
      final fake = _FakeLocation(preference);
      await _pumpProfile(tester, fake);
      await _showLocationSetting(tester);

      await tester.tap(find.byKey(const Key('toggle-location')));
      await tester.pumpAndSettle();

      expect(preference.enabled, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(LocationPreference.preferenceKey), isFalse);
      expect(
        find.text(AppLocalizationsCa().locationPrefOffSubtitle),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('toggle-location')));
      await tester.pumpAndSettle();
      expect(preference.enabled, isTrue);
    });

    testWidgets('llegeix la preferència desada', (tester) async {
      final preference = await _preference(
        initial: {LocationPreference.preferenceKey: false},
      );
      final fake = _FakeLocation(preference);
      await _pumpProfile(tester, fake);
      await _showLocationSetting(tester);

      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('toggle-location')))
            .value,
        isFalse,
      );
    });

    testWidgets('el botó obre la configuració del sistema', (tester) async {
      final preference = await _preference();
      final fake = _FakeLocation(preference);
      await _pumpProfile(tester, fake);
      await _showLocationSetting(tester);

      expect(
        find.text(AppLocalizationsCa().locationPrefOsNote),
        findsOneWidget,
      );
      final button = find.byKey(const Key('open-location-settings'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();

      expect(fake.openSettingsCalls, 1);
      expect(fake.requestCalls, 0);
      expect(fake.positionCalls, 0);
    });

    testWidgets('si no es pot obrir la configuració, explica com fer-ho', (
      tester,
    ) async {
      final preference = await _preference();
      final fake = _FakeLocation(preference)..settingsOpen = false;
      await _pumpProfile(tester, fake);
      await _showLocationSetting(tester);

      final button = find.byKey(const Key('open-location-settings'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(fake.openSettingsCalls, 1);
      expect(
        find.byKey(const ValueKey('location-settings-help')),
        findsOneWidget,
      );
      expect(find.text(AppLocalizationsCa().locationHelpTitle), findsOneWidget);
    });

    testWidgets('textos en castellà', (tester) async {
      final preference = await _preference();
      await _pumpProfile(
        tester,
        _FakeLocation(preference),
        locale: const Locale('es'),
      );
      await _showLocationSetting(tester);

      expect(find.text(AppLocalizationsEs().locationPrefTitle), findsOneWidget);
      expect(
        find.text(AppLocalizationsEs().locationPrefOpenSettings),
        findsOneWidget,
      );
    });

    testWidgets('textos en anglès', (tester) async {
      final preference = await _preference();
      await _pumpProfile(
        tester,
        _FakeLocation(preference),
        locale: const Locale('en'),
      );
      await _showLocationSetting(tester);

      expect(find.text(AppLocalizationsEn().locationPrefTitle), findsOneWidget);
      expect(
        find.text(AppLocalizationsEn().locationPrefOpenSettings),
        findsOneWidget,
      );
    });
  });
}

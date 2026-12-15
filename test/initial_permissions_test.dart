import 'dart:async';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/initial_permissions.dart';
import 'package:caliu/data/location_preference.dart';
import 'package:caliu/data/map_location.dart';
import 'package:caliu/widgets/initial_permissions_prompt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Session implements AuthSessionStore {
  String? token = 'session';

  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> saveToken(String token) async => this.token = token;
  @override
  Future<void> clear() async => token = null;
}

class _Setup {
  _Setup(this.prefs) {
    preference = LocationPreference(preferences: prefs);
    addTearDown(preference.dispose);
    location = MapLocationService(
      preference: preference,
      checkPermission: () async => permission,
      requestPermission: () async {
        calls.add('location');
        return permission = result;
      },
      markPermissionRequested: () async => mapAsked = true,
      wasPermissionRequested: () async => mapAsked,
    );
    controller = createController();
  }

  final SharedPreferences prefs;
  final session = _Session();
  final calls = <String>[];
  late final LocationPreference preference;
  late final MapLocationService location;
  late final InitialPermissions controller;
  LocationPermission permission = LocationPermission.denied;
  LocationPermission result = LocationPermission.whileInUse;
  Completer<void>? pushDialog;
  bool failPush = false;
  bool visible = true;
  bool mapAsked = false;

  InitialPermissions createController() => InitialPermissions(
    session: session,
    preferences: prefs,
    location: location,
    enablePush: () async {
      // The flag must already be persisted while the dialog is open.
      expect(prefs.getBool(InitialPermissions.preferenceKey), isTrue);
      calls.add('push');
      await pushDialog?.future;
      if (failPush) throw StateError('push unavailable');
    },
  );

  Future<void> request() => controller.requestOnce(canRequest: () => visible);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<_Setup> setup({Map<String, Object> initial = const {}}) async {
    SharedPreferences.setMockInitialValues(initial);
    return _Setup(await SharedPreferences.getInstance());
  }

  test(
    'sessió desada: notificacions abans d’ubicació, sense solapament',
    () async {
      final s = await setup();
      s.pushDialog = Completer<void>();
      final first = s.request();
      await pumpEventQueue();
      expect(s.calls, ['push']);
      final second = s.request();
      s.pushDialog!.complete();
      await Future.wait([first, second]);
      expect(s.calls, ['push', 'location']);
      expect(s.mapAsked, isTrue);
    },
  );

  test(
    'sense sessió no demana res ni desa el flag; després del login sí',
    () async {
      final s = await setup();
      s.session.token = null;
      await s.request();
      expect(s.calls, isEmpty);
      expect(s.prefs.containsKey(InitialPermissions.preferenceKey), isFalse);
      s.session.token = 'new-session';
      await s.request();
      expect(s.calls, ['push', 'location']);
    },
  );

  test('sota una altra pantalla no consumeix el primer intent', () async {
    final s = await setup();
    s.visible = false;
    await s.request();
    expect(s.calls, isEmpty);
    expect(s.prefs.containsKey(InitialPermissions.preferenceKey), isFalse);
    s.visible = true;
    await s.request();
    expect(s.calls, ['push', 'location']);
  });

  test(
    'denegació: no insisteix en reconstruir, reiniciar o canviar de compte',
    () async {
      final s = await setup();
      s.result = LocationPermission.denied;
      await s.request();
      await s.request();
      s.session.token = 'other-account';
      await s.createController().requestOnce(canRequest: () => true);
      expect(s.calls, ['push', 'location']);
    },
  );

  test('flag desat: no demana cap permís', () async {
    final s = await setup(initial: {InitialPermissions.preferenceKey: true});
    await s.request();
    expect(s.calls, isEmpty);
  });

  test(
    'ubicació demanada abans del login: no repeteix una denegació',
    () async {
      final s = await setup();
      s.mapAsked = true;
      s.permission = LocationPermission.denied;
      await s.request();
      expect(s.calls, ['push']);
    },
  );

  test('preferència d’ubicació desactivada: només notificacions', () async {
    final s = await setup(initial: {LocationPreference.preferenceKey: false});
    await s.request();
    expect(s.calls, ['push']);
    expect(s.mapAsked, isFalse);
  });

  for (final permission in [
    LocationPermission.whileInUse,
    LocationPermission.always,
    LocationPermission.deniedForever,
  ]) {
    test('$permission: no demana ubicació ni obre configuració', () async {
      final s = await setup();
      s.permission = permission;
      await s.request();
      expect(s.calls, ['push']);
    });
  }

  test(
    'un error de notificacions no bloqueja la ubicació ni es reintenta',
    () async {
      final s = await setup();
      s.failPush = true;
      await expectLater(s.request(), completes);
      await s.request();
      expect(s.calls, ['push', 'location']);
    },
  );

  for (final logout in [true, false]) {
    test(
      'si ${logout ? 'surt de la sessió' : 'obre login'} durant push, s’atura',
      () async {
        final s = await setup();
        s.pushDialog = Completer<void>();
        final pending = s.request();
        await pumpEventQueue();
        if (logout) {
          s.session.token = null;
        } else {
          s.visible = false;
        }
        s.pushDialog!.complete();
        await pending;
        expect(s.calls, ['push']);
      },
    );
  }

  for (final entry in ['login', 'registre']) {
    testWidgets('$entry: espera el retorn a la pantalla principal', (
      tester,
    ) async {
      final s = await setup();
      s.session.token = null;
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          navigatorObservers: [initialPermissionsRouteObserver],
          home: InitialPermissionsPrompt(
            controller: s.controller,
            child: const Scaffold(body: Text('main')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(s.calls, isEmpty);
      unawaited(
        navigator.currentState!.push<void>(
          MaterialPageRoute(builder: (_) => Scaffold(body: Text(entry))),
        ),
      );
      await tester.pumpAndSettle();
      await s.session.saveToken('new-session');
      await tester.pump();
      expect(s.calls, isEmpty);
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(s.calls, ['push', 'location']);
      expect(find.text('main'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets(
    'sessió desada: demana els permisos al primer frame de la principal',
    (tester) async {
      final s = await setup();
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [initialPermissionsRouteObserver],
          home: InitialPermissionsPrompt(
            controller: s.controller,
            child: const Scaffold(body: Text('main')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(s.calls, ['push', 'location']);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

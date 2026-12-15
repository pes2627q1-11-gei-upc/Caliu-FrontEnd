import 'dart:async';
import 'dart:convert';

import 'package:caliu/app_navigator.dart';
import 'package:caliu/data/approx_location_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/device_tokens_api.dart';
import 'package:caliu/data/location_preference.dart';
import 'package:caliu/data/nearby_location_sync.dart';
import 'package:caliu/data/push_notifications.dart';
import 'package:caliu/data/recommendations_location.dart';
import 'package:caliu/data/user_data_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

// #401: approximate location for nearby event notifications, and opening the
// detail when tapping its notification.

class _Session implements AuthSessionStore {
  String? token = 'jwt-test';

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

class _Api implements ApproxLocationApi {
  final calls = <String>[];
  Object? error;
  Completer<void>? gate;
  Completer<void>? removeGate;

  @override
  Future<void> save({
    required String authToken,
    required double lat,
    required double lng,
  }) async {
    calls.add('PUT $authToken $lat,$lng');
    await gate?.future;
    if (error != null) throw error!;
  }

  @override
  Future<void> remove({required String authToken}) async {
    calls.add('DELETE $authToken');
    await removeGate?.future;
    if (error != null) throw error!;
  }
}

void main() {
  group('HttpApproxLocationApi', () {
    test('PUT envia la ubicació amb el token, i DELETE sense cos', () async {
      final requests = <http.Request>[];
      final api = HttpApproxLocationApi(
        client: MockClient((request) async {
          requests.add(request);
          return http.Response('', 204);
        }),
        baseUrl: 'https://api.test',
      );

      await api.save(authToken: 'jwt', lat: 41.39, lng: 2.17);
      await api.remove(authToken: 'jwt');

      expect(requests.map((r) => '${r.method} ${r.url}'), [
        'PUT https://api.test/users/me/location',
        'DELETE https://api.test/users/me/location',
      ]);
      expect(requests.first.headers['authorization'], 'Bearer jwt');
      expect(requests.first.headers['content-type'], 'application/json');
      expect(jsonDecode(requests.first.body), {'lat': 41.39, 'lng': 2.17});
      expect(requests.last.body, isEmpty);
    });

    test('un error HTTP o de xarxa llança sense la ubicació', () async {
      final rejected = HttpApproxLocationApi(
        client: MockClient((_) async => http.Response('', 400)),
      );
      await expectLater(
        rejected.save(authToken: 'jwt', lat: 41.39, lng: 2.17),
        throwsA(
          isA<ApproxLocationException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => '$e', 'text', isNot(contains('41'))),
        ),
      );
      final offline = HttpApproxLocationApi(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      await expectLater(
        offline.remove(authToken: 'jwt'),
        throwsA(
          isA<ApproxLocationException>().having(
            (e) => e.statusCode,
            'statusCode',
            isNull,
          ),
        ),
      );
    });

    test('sense client injectat, en crea i en tanca un', () async {
      // The address does not exist: it only checks that the error is
      // translated.
      final api = HttpApproxLocationApi(baseUrl: 'http://127.0.0.1:9');
      await expectLater(
        api.remove(authToken: 'jwt'),
        throwsA(isA<ApproxLocationException>()),
      );
    });
  });

  group('NearbyLocationSync', () {
    late _Api api;
    late _Session session;
    late LocationPreference preference;
    late SharedPreferences prefs;
    late DateTime now;
    RecommendationsLocation? location;
    var reads = 0;

    NearbyLocationSync build({
      DevicePlatform? platform = DevicePlatform.android,
    }) => NearbyLocationSync(
      api: api,
      session: session,
      preference: preference,
      platform: platform,
      read: (_) async {
        reads++;
        return location;
      },
      preferences: () async => prefs,
      clock: () => now,
    );

    // Lets the calls that are not awaited finish (preference changes).
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      api = _Api();
      session = _Session();
      preference = LocationPreference(preferences: prefs);
      now = DateTime.utc(2026, 12, 14, 12);
      location = (lat: 41.387054, lng: 2.170047);
      reads = 0;
    });

    test('envia la ubicació arrodonida a uns 1 km i la recorda', () async {
      await build().load();

      expect(api.calls, ['PUT jwt-test 41.39,2.17']);
      expect(
        prefs.getString(NearbyLocationSync.sentKey),
        startsWith('41.39,2.17,'),
      );
      expect(NearbyLocationSync.approximate(-0.005), -0.01);
    });

    test(
      'no la torna a enviar si no ha canviat, fins passades 12 hores',
      () async {
        final sync = build();
        await sync.load();
        location = (lat: 41.3899, lng: 2.1701); // the same km
        now = now.add(const Duration(hours: 11));
        await sync.load();
        expect(api.calls, hasLength(1));

        now = now.add(const Duration(hours: 2));
        await sync.load();
        expect(api.calls, hasLength(2));

        location = (lat: 41.5, lng: 2.17); // has moved
        await sync.load();
        expect(api.calls.last, 'PUT jwt-test 41.5,2.17');
      },
    );

    test('un registre desat malmès es torna a enviar', () async {
      await prefs.setString(NearbyLocationSync.sentKey, 'no,vàlid');
      await build().load();
      expect(api.calls, hasLength(1));
    });

    test('sense sessió, sense ubicació o al web no envia res', () async {
      session.token = null;
      await build().load();
      session.token = '';
      await build().load();
      session.token = 'jwt-test';
      location = null;
      await build().load();
      location = (lat: 41.39, lng: 2.17);
      await build(platform: null).load();

      expect(api.calls, isEmpty);
      expect(reads, 1); // no session or web: the GPS is not even read
    });

    test('dues càrregues alhora fan un sol enviament', () async {
      final sync = build();
      api.gate = Completer<void>();
      final first = sync.load();
      final second = sync.load();
      api.gate!.complete();
      await Future.wait([first, second]);
      expect(api.calls, hasLength(1));
    });

    test('un error no llança i no recorda la ubicació', () async {
      api.error = const ApproxLocationException(statusCode: 500);
      await build().load();
      expect(prefs.getString(NearbyLocationSync.sentKey), isNull);
    });

    test('desactivar la ubicació l’esborra del backend i tornar-la a activar '
        'l’envia', () async {
      build();
      await build().load();
      api.calls.clear();

      await preference.setEnabled(false);
      await settle();
      // Both instances listen to the preference.
      expect(api.calls, ['DELETE jwt-test', 'DELETE jwt-test']);
      expect(prefs.getString(NearbyLocationSync.sentKey), isNull);

      api.calls.clear();
      await preference.setEnabled(true);
      await settle();
      expect(api.calls, everyElement(startsWith('PUT')));
      expect(api.calls, isNotEmpty);
    });

    test(
      'si la preferència desada era desactivada, l’esborra en carregar-la',
      () async {
        SharedPreferences.setMockInitialValues({
          LocationPreference.preferenceKey: false,
        });
        prefs = await SharedPreferences.getInstance();
        preference = LocationPreference(preferences: prefs);
        build();

        await preference.load();
        await settle();

        expect(api.calls, ['DELETE jwt-test']);
      },
    );

    test('desactivar-la sense sessió, al web o amb error no llança', () async {
      session.token = null;
      build();
      build(platform: null);
      await preference.setEnabled(false);
      await settle();
      expect(api.calls, isEmpty);

      // With a session but with a backend error. A new preference, so
      // the previous instances do not listen to it.
      session.token = 'jwt-test';
      api.error = const ApproxLocationException();
      preference = LocationPreference(preferences: prefs);
      await preference.setEnabled(true);
      build();
      await preference.setEnabled(false);
      await settle();
      expect(api.calls, ['DELETE jwt-test']);
    });

    test(
      'clear oblida la ubicació enviada, i el compte següent l’envia',
      () async {
        final sync = build();
        await sync.load();
        sync.clear();
        await settle();
        expect(prefs.getString(NearbyLocationSync.sentKey), isNull);

        session.token = 'jwt-altre';
        await sync.load();
        expect(api.calls.last, 'PUT jwt-altre 41.39,2.17');
      },
    );
  });

  // Review of PR #151: order between reads, sends and deletions.
  group('NearbyLocationSync: desactivar o tancar sessió amb feina en curs', () {
    late _Api api;
    late _Session session;
    late LocationPreference preference;
    late SharedPreferences prefs;
    late Completer<void> reading;

    NearbyLocationSync build() => NearbyLocationSync(
      api: api,
      session: session,
      preference: preference,
      platform: DevicePlatform.android,
      read: (_) async {
        await reading.future;
        return (lat: 41.39, lng: 2.17);
      },
      preferences: () async => prefs,
    );

    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    bool removalPending() =>
        prefs.getBool(NearbyLocationSync.pendingRemovalKey) ?? false;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      api = _Api();
      session = _Session();
      preference = LocationPreference(preferences: prefs);
      reading = Completer<void>();
    });

    test('lectura pendent → desactivar → DELETE → acaba la lectura: no hi ha '
        'PUT', () async {
      final sync = build();
      final load = sync.load();
      await settle();

      await preference.setEnabled(false);
      await settle();
      reading.complete();
      await load;
      await settle();

      expect(api.calls, ['DELETE jwt-test']);
      expect(prefs.getString(NearbyLocationSync.sentKey), isNull);
      expect(removalPending(), isFalse);
    });

    test('un PUT que ja ha sortit arriba abans que el DELETE', () async {
      reading.complete();
      api.gate = Completer<void>();
      final sync = build();
      final load = sync.load();
      await settle();
      expect(api.calls, ['PUT jwt-test 41.39,2.17']);

      await preference.setEnabled(false);
      await settle();
      expect(api.calls, hasLength(1)); // the DELETE waits for the PUT
      api.gate!.complete();
      await load;
      await settle();

      expect(api.calls, ['PUT jwt-test 41.39,2.17', 'DELETE jwt-test']);
      expect(prefs.getString(NearbyLocationSync.sentKey), isNull);
    });

    test(
      'tornar-la a activar amb el DELETE en curs envia el PUT després',
      () async {
        reading.complete();
        final sync = build();
        await sync.load();
        api.calls.clear();
        api.removeGate = Completer<void>();

        await preference.setEnabled(false);
        await settle();
        await preference.setEnabled(true);
        await settle();
        expect(api.calls, ['DELETE jwt-test']);
        api.removeGate!.complete();
        await settle();

        expect(api.calls, ['DELETE jwt-test', 'PUT jwt-test 41.39,2.17']);
        expect(removalPending(), isFalse);
      },
    );

    test('canviar de compte durant una càrrega: la d’abans no escriu res i el '
        'compte nou envia la seva', () async {
      final sync = build();
      final before = sync.load();
      await settle();

      sync.clear();
      session.token = 'jwt-altre';
      final after = sync.load();
      expect(identical(before, after), isFalse);
      reading.complete();
      await Future.wait([before, after]);

      expect(api.calls, ['PUT jwt-altre 41.39,2.17']);
      expect(
        prefs.getString(NearbyLocationSync.sentKey),
        startsWith('41.39,2.17,'),
      );
    });

    test('un esborrament fallit es reintenta en la càrrega següent', () async {
      reading.complete();
      final sync = build();
      api.error = const ApproxLocationException();
      await preference.setEnabled(false);
      await settle();
      expect(api.calls, ['DELETE jwt-test']);
      expect(removalPending(), isTrue);

      api.error = null; // the connection comes back
      await sync.load();
      expect(api.calls, ['DELETE jwt-test', 'DELETE jwt-test']);
      expect(removalPending(), isFalse);

      await sync.load(); // nothing is pending anymore
      expect(api.calls, hasLength(2));
    });

    test(
      'sense sessió, l’esborrament queda pendent fins que n’hi ha',
      () async {
        final sync = build();
        session.token = null;
        await preference.setEnabled(false);
        await settle();
        expect(api.calls, isEmpty);
        expect(removalPending(), isTrue);

        session.token = 'jwt-test';
        await sync.load();
        expect(api.calls, ['DELETE jwt-test']);
        expect(removalPending(), isFalse);
      },
    );
  });

  group('UserDataSync', () {
    test('envia la ubicació en carregar i l’oblida en tancar la sessió', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final api = _Api();
      final nearby = NearbyLocationSync(
        api: api,
        session: _Session(),
        preference: LocationPreference(preferences: prefs),
        platform: DevicePlatform.android,
        read: (_) async => (lat: 41.39, lng: 2.17),
        preferences: () async => prefs,
      );
      final sync = UserDataSync(nearby: nearby);

      await sync.load();
      // load() does not await the send: it is left to finish without calling it
      // again.
      for (var i = 0; i < 20 && api.calls.isEmpty; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(api.calls, ['PUT jwt-test 41.39,2.17']);

      sync.clear();
      await Future<void>.delayed(Duration.zero);
      expect(prefs.getString(NearbyLocationSync.sentKey), isNull);
    });

    test('la instància de l’app inclou la ubicació', () {
      expect(UserDataSync.shared.nearby, same(NearbyLocationSync.shared));
    });
  });

  group('avís d’esdeveniments propers', () {
    test('nearbyEventId llegeix només els avisos del seu tipus', () {
      expect(nearbyEventId({'type': nearbyEventType, 'eventId': 'e1'}), 'e1');
      expect(nearbyEventId({'type': nearbyEventType, 'eventId': ''}), isNull);
      expect(nearbyEventId({'type': eventChatType, 'eventId': 'e1'}), isNull);
    });

    testWidgets('tocar-lo obre la fitxa de l’esdeveniment', (tester) async {
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: key, home: const Text('inici')),
      );

      openNotification(
        {'type': nearbyEventType, 'eventId': 'evt-5'},
        navigatorKey: key,
        builder: (id) => Text('fitxa $id'),
        chatBuilder: (id) => Text('xat $id'),
      );
      await tester.pumpAndSettle();

      expect(find.text('fitxa evt-5'), findsOneWidget);
      expect(find.textContaining('xat'), findsNothing);
    });
  });
}

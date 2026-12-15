import 'dart:async';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/device_tokens_api.dart';
import 'package:caliu/data/push_notifications.dart';
import 'package:caliu/data/user_data_sync.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemorySession implements AuthSessionStore {
  _MemorySession([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

/// Fake FCM: no call reaches Firebase.
class _FakeMessaging implements PushMessaging {
  _FakeMessaging({
    this.configured = true,
    this.granted = true,
    this.alreadyGranted = true,
    this.token,
  });

  bool configured;

  /// User's answer to the permission dialog.
  bool granted;

  /// Whether the permission had already been granted before (no dialog needed).
  bool alreadyGranted;
  String? token;

  /// If not null, the permission dialog does not answer until it is completed.
  Completer<bool>? permissionDialog;
  Completer<void>? deletion;
  Map<String, String>? initial;

  /// Plugin errors to test that the service never throws.
  bool failInitial = false;
  bool failDeletion = false;

  int initializations = 0;
  int permissionRequests = 0;
  int tokenRequests = 0;
  int deletions = 0;
  final List<String> calls = [];

  final refreshes = StreamController<String>.broadcast();
  final opened = StreamController<Map<String, String>>.broadcast();

  @override
  Future<void> initialize() async {
    initializations++;
    if (!configured) throw StateError('Sense google-services.json');
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    final answer = await (permissionDialog?.future ?? Future.value(granted));
    alreadyGranted = answer;
    return answer;
  }

  @override
  Future<bool> hasPermission() async => alreadyGranted;

  @override
  Future<String?> getToken() async {
    tokenRequests++;
    calls.add('getToken');
    return token;
  }

  @override
  Stream<String> get onTokenRefresh => refreshes.stream;

  @override
  Future<void> deleteToken() async {
    deletions++;
    await deletion?.future;
    if (failDeletion) throw StateError('FCM no respon');
    calls.add('deleteToken');
  }

  @override
  Future<Map<String, String>?> initialNotification() async {
    if (failInitial) throw StateError('FCM no respon');
    return initial;
  }

  @override
  Stream<Map<String, String>> get onNotificationOpened => opened.stream;
}

class _Registration {
  const _Registration(this.authToken, this.deviceToken, this.platform);

  final String authToken;
  final String deviceToken;
  final DevicePlatform platform;
}

class _FakeDeviceTokensApi implements DeviceTokensApi {
  final List<_Registration> registrations = [];
  Object? error;

  @override
  Future<void> register({
    required String authToken,
    required String deviceToken,
    required DevicePlatform platform,
  }) async {
    final failure = error;
    if (failure != null) throw failure;
    registrations.add(_Registration(authToken, deviceToken, platform));
  }
}

class _Setup {
  _Setup({
    String? session = 'jwt-anna',
    bool configured = true,
    bool granted = true,
    bool alreadyGranted = true,
    String? token = 'fcm-1',
    DevicePlatform? platform = DevicePlatform.android,
  }) : session = _MemorySession(session),
       messaging = _FakeMessaging(
         configured: configured,
         granted: granted,
         alreadyGranted: alreadyGranted,
         token: token,
       ) {
    service = PushNotificationService(
      messaging: messaging,
      api: api,
      session: this.session,
      platform: platform,
    );
  }

  final _MemorySession session;
  final _FakeMessaging messaging;
  final api = _FakeDeviceTokensApi();
  late final PushNotificationService service;

  List<String> get sentTokens => [
    for (final r in api.registrations) r.deviceToken,
  ];
}

void main() {
  group('PushNotificationService.load', () {
    test('amb el permís ja donat registra el token sense preguntar', () async {
      final setup = _Setup();

      await setup.service.load();

      expect(setup.messaging.permissionRequests, 0);
      expect(setup.api.registrations, hasLength(1));
      final registration = setup.api.registrations.single;
      expect(registration.authToken, 'jwt-anna');
      expect(registration.deviceToken, 'fcm-1');
      expect(registration.platform, DevicePlatform.android);
    });

    test('sense sessió no demana permís ni registra res', () async {
      final setup = _Setup(session: null);

      await setup.service.load();

      expect(setup.messaging.permissionRequests, 0);
      expect(setup.messaging.tokenRequests, 0);
      expect(setup.api.registrations, isEmpty);
    });

    test('sense configuració de Firebase no falla i no ho reintenta', () async {
      final setup = _Setup(configured: false);

      await setup.service.load();
      await setup.service.load();

      expect(setup.messaging.initializations, 1);
      expect(setup.messaging.permissionRequests, 0);
      expect(setup.api.registrations, isEmpty);
    });

    test(
      'en plataformes sense push (web, escriptori) no toca Firebase',
      () async {
        final setup = _Setup(platform: null);

        await setup.service.load();

        expect(setup.messaging.initializations, 0);
        expect(setup.api.registrations, isEmpty);
      },
    );

    test('sense permís no mostra el diàleg ni registra res', () async {
      final setup = _Setup(alreadyGranted: false);

      await setup.service.load();

      expect(setup.messaging.permissionRequests, 0);
      expect(setup.messaging.tokenRequests, 0);
      expect(setup.api.registrations, isEmpty);
    });

    test('si el backend falla, load no llança', () async {
      final setup = _Setup();
      setup.api.error = const DeviceTokensException(statusCode: 500);

      await expectLater(setup.service.load(), completes);
      expect(setup.api.registrations, isEmpty);
    });

    test('sense token encara (APNs), el registra quan FCM l\'emet', () async {
      final setup = _Setup(token: null);

      await setup.service.load();
      expect(setup.api.registrations, isEmpty);

      setup.messaging.refreshes.add('fcm-tard');
      await pumpEventQueue();

      expect(setup.sentTokens, ['fcm-tard']);
    });

    test('torna a enviar el token quan FCM el renova', () async {
      final setup = _Setup();
      await setup.service.load();

      setup.messaging.refreshes.add('fcm-2');
      await pumpEventQueue();

      expect(setup.sentTokens, ['fcm-1', 'fcm-2']);
      expect(setup.api.registrations.last.authToken, 'jwt-anna');
    });

    test('si falla l\'enviament del token renovat, no llança', () async {
      final setup = _Setup();
      await setup.service.load();
      setup.api.error = const DeviceTokensException(statusCode: 500);

      setup.messaging.refreshes.add('fcm-2');
      await pumpEventQueue();

      setup.api.error = null;
      setup.messaging.refreshes.add('fcm-3');
      await pumpEventQueue();
      expect(setup.sentTokens, ['fcm-1', 'fcm-3']);
    });

    test('les crides repetides no dupliquen l\'escolta del token', () async {
      final setup = _Setup();
      await setup.service.load();
      await setup.service.load();

      setup.messaging.refreshes.add('fcm-2');
      await pumpEventQueue();

      expect(setup.sentTokens, ['fcm-1', 'fcm-1', 'fcm-2']);
    });
  });

  group('PushNotificationService.enable (en marcar «Hi aniré»)', () {
    test('demana el permís i registra el token', () async {
      final setup = _Setup(alreadyGranted: false);

      await setup.service.enable();

      expect(setup.messaging.permissionRequests, 1);
      expect(setup.sentTokens, ['fcm-1']);

      // From now on, when opening the app it registers without asking again.
      await setup.service.load();
      expect(setup.messaging.permissionRequests, 1);
      expect(setup.sentTokens, ['fcm-1', 'fcm-1']);
    });

    test('si es denega el permís no obté ni registra el token', () async {
      final setup = _Setup(alreadyGranted: false, granted: false);

      await setup.service.enable();

      expect(setup.messaging.permissionRequests, 1);
      expect(setup.messaging.tokenRequests, 0);
      expect(setup.api.registrations, isEmpty);
    });

    test('dues crides amb el diàleg obert comparteixen el permís', () async {
      final setup = _Setup(alreadyGranted: false);
      final dialog = setup.messaging.permissionDialog = Completer<bool>();

      final first = setup.service.enable();
      await pumpEventQueue();
      final second = setup.service.enable();
      await pumpEventQueue();
      dialog.complete(true);
      await Future.wait([first, second]);

      expect(setup.messaging.permissionRequests, 1);
      expect(setup.sentTokens, ['fcm-1']);
    });

    test(
      'load durant el diàleg espera el permís i registra el token',
      () async {
        final setup = _Setup(alreadyGranted: false);
        final dialog = setup.messaging.permissionDialog = Completer<bool>();
        final enabling = setup.service.enable();
        await pumpEventQueue();
        final loading = setup.service.load();
        await pumpEventQueue();
        expect(setup.sentTokens, isEmpty);
        dialog.complete(true);
        await Future.wait([enabling, loading]);
        expect(setup.messaging.permissionRequests, 1);
        expect(setup.sentTokens, ['fcm-1']);
      },
    );
  });

  group('PushNotificationService.clear', () {
    test('si es tanca la sessió amb el diàleg obert, no registra', () async {
      final setup = _Setup(alreadyGranted: false);
      final dialog = setup.messaging.permissionDialog = Completer<bool>();

      final loading = setup.service.enable();
      await pumpEventQueue();
      setup.service.clear();
      dialog.complete(true);
      await loading;

      expect(setup.messaging.tokenRequests, 0);
      expect(setup.api.registrations, isEmpty);
    });

    test('deixa d\'escoltar les renovacions del token', () async {
      final setup = _Setup();
      await setup.service.load();

      setup.service.clear();
      setup.messaging.refreshes.add('fcm-2');
      await pumpEventQueue();

      expect(setup.sentTokens, ['fcm-1']);
    });

    test('invalida el token FCM del compte que surt', () async {
      final setup = _Setup();
      await setup.service.load();

      setup.service.clear();
      await pumpEventQueue();

      expect(setup.messaging.deletions, 1);
    });

    test(
      'si no es pot invalidar el token, el login següent continua',
      () async {
        final setup = _Setup();
        await setup.service.load();
        setup.messaging.failDeletion = true;

        setup.service.clear();
        await pumpEventQueue();
        setup.messaging.failDeletion = false;
        await setup.service.load();
        await pumpEventQueue();

        expect(setup.messaging.deletions, 1);
        expect(setup.sentTokens, ['fcm-1', 'fcm-1']);
      },
    );

    test('sense token obtingut, no crida Firebase', () async {
      final setup = _Setup(session: null);
      await setup.service.load();

      setup.service.clear();
      await pumpEventQueue();

      expect(setup.messaging.deletions, 0);
    });

    test('el login següent espera que s\'invalidi el token anterior', () async {
      final setup = _Setup();
      await setup.service.load();
      final deletion = setup.messaging.deletion = Completer<void>();

      setup.service.clear();
      setup.session.token = 'jwt-bernat';
      setup.messaging.token = 'fcm-nou';
      final loading = setup.service.load();
      await pumpEventQueue();
      expect(setup.sentTokens, ['fcm-1']);

      deletion.complete();
      await loading;

      expect(setup.messaging.calls, ['getToken', 'deleteToken', 'getToken']);
      expect(setup.api.registrations.last.authToken, 'jwt-bernat');
      expect(setup.api.registrations.last.deviceToken, 'fcm-nou');
    });
  });

  group('notificacions obertes (punt d\'entrada de #273)', () {
    test('el handler rep la que ha obert l\'app i les següents', () async {
      final setup = _Setup();
      setup.messaging.initial = {'type': 'event_reminder', 'eventId': 'evt-1'};
      final received = <Map<String, String>>[];

      setup.service.setOpenedHandler(received.add);
      await pumpEventQueue();
      setup.messaging.opened.add({'type': 'event_reminder', 'eventId': 'e2'});
      await pumpEventQueue();

      expect(received.map(eventReminderId), ['evt-1', 'e2']);
    });

    test('canviar de handler no torna a escoltar', () async {
      final setup = _Setup();
      final first = <Map<String, String>>[];
      final second = <Map<String, String>>[];

      setup.service.setOpenedHandler(first.add);
      await pumpEventQueue();
      setup.service.setOpenedHandler(second.add);
      await pumpEventQueue();
      setup.messaging.opened.add({'type': 'altre'});
      await pumpEventQueue();

      expect(first, isEmpty);
      expect(second, hasLength(1));
    });

    test('si FCM falla en llegir la inicial, les següents arriben', () async {
      final setup = _Setup();
      setup.messaging.failInitial = true;
      final received = <Map<String, String>>[];

      setup.service.setOpenedHandler(received.add);
      await pumpEventQueue();
      setup.messaging.opened.add({'type': 'event_reminder', 'eventId': 'e2'});
      await pumpEventQueue();

      expect(received.map(eventReminderId), ['e2']);
    });

    test('sense Firebase configurat no es crida mai', () async {
      final setup = _Setup(configured: false);
      setup.messaging.initial = {'type': 'event_reminder', 'eventId': 'e'};
      final received = <Map<String, String>>[];

      setup.service.setOpenedHandler(received.add);
      await pumpEventQueue();

      expect(received, isEmpty);
    });
  });

  test('eventReminderId només reconeix els recordatoris amb id', () {
    expect(eventReminderId({'type': 'event_reminder', 'eventId': 'e1'}), 'e1');
    expect(eventReminderId({'type': 'event_reminder', 'eventId': ''}), isNull);
    expect(eventReminderId({'type': 'event_reminder'}), isNull);
    expect(eventReminderId({'type': 'altre', 'eventId': 'e1'}), isNull);
  });

  test('currentDevicePlatform: Android i iOS, la resta sense push', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final expected = {
      TargetPlatform.android: DevicePlatform.android,
      TargetPlatform.iOS: DevicePlatform.ios,
      TargetPlatform.macOS: null,
      TargetPlatform.windows: null,
      TargetPlatform.linux: null,
    };
    for (final entry in expected.entries) {
      debugDefaultTargetPlatformOverride = entry.key;
      expect(currentDevicePlatform(), entry.value, reason: '${entry.key}');
    }
  });

  group('UserDataSync', () {
    test('en carregar registra el dispositiu si ja hi ha permís', () async {
      final setup = _Setup();
      final sync = UserDataSync(push: setup.service);

      await sync.load();
      await pumpEventQueue();

      expect(setup.sentTokens, ['fcm-1']);
    });

    test('en obrir l\'app no surt el diàleg del permís', () async {
      final setup = _Setup(alreadyGranted: false);
      final sync = UserDataSync(push: setup.service);

      await sync.load();
      await pumpEventQueue();

      expect(setup.messaging.permissionRequests, 0);
      expect(setup.api.registrations, isEmpty);
    });

    test('reload() torna a registrar-lo amb el compte nou', () async {
      final setup = _Setup();
      final sync = UserDataSync(push: setup.service);
      await sync.load();
      await pumpEventQueue();

      setup.session.token = 'jwt-bernat';
      await sync.reload();
      await pumpEventQueue();

      expect(setup.api.registrations.last.authToken, 'jwt-bernat');
    });

    test('clear() deixa de rebre notificacions al dispositiu', () async {
      final setup = _Setup();
      final sync = UserDataSync(push: setup.service);
      await sync.load();
      await pumpEventQueue();

      sync.clear();
      await pumpEventQueue();

      expect(setup.messaging.deletions, 1);
    });

    test('of() només registra el dispositiu amb la instància de l\'app', () {
      expect(UserDataSync.of().push, same(PushNotificationService.shared));
    });
  });
}

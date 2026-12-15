import 'package:caliu/data/firebase_push_messaging.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Task #272 (H.U #20): the Firebase Cloud Messaging adapter, with the mocked
// native channel. No call reaches Firebase.

const _channel = MethodChannel('plugins.flutter.io/firebase_messaging');

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  late Map<String, Object?> answers;

  /// Simulates a notification arriving from the native side.
  Future<void> fromNative(String method, Object? arguments) =>
      messenger.handlePlatformMessage(
        _channel.name,
        _channel.codec.encodeMethodCall(MethodCall(method, arguments)),
        (_) {},
      );

  Iterable<String> methods() => calls.map((call) => call.method);

  setUp(() {
    setupFirebaseCoreMocks();
    calls.clear();
    answers = {};
    messenger.setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      return answers[call.method];
    });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(_channel, null);
  });

  test('a iOS mostra les notificacions amb l\'app oberta', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await FirebasePushMessaging().initialize();

    final options = calls.singleWhere(
      (call) =>
          call.method ==
          'Messaging#setForegroundNotificationPresentationOptions',
    );
    expect(
      options.arguments,
      allOf(
        containsPair('alert', true),
        containsPair('badge', true),
        containsPair('sound', true),
      ),
    );
  });

  test('a Android no cal configurar-ho', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await FirebasePushMessaging().initialize();
    expect(
      methods(),
      isNot(contains('Messaging#setForegroundNotificationPresentationOptions')),
    );
  });

  // Native side codes: -1 not determined, 0 denied, 1 authorized,
  // 2 provisional.
  for (final (status, granted) in [
    (-1, false),
    (0, false),
    (1, true),
    (2, true),
  ]) {
    test('el permís amb estat $status és $granted', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      answers['Messaging#requestPermission'] = {'authorizationStatus': status};
      final messaging = FirebasePushMessaging();
      await messaging.initialize();
      expect(await messaging.requestPermission(), granted);
    });

    test('sense diàleg, el permís amb estat $status és $granted', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      answers['Messaging#getNotificationSettings'] = {
        'authorizationStatus': status,
      };
      final messaging = FirebasePushMessaging();
      await messaging.initialize();
      expect(await messaging.hasPermission(), granted);
      expect(methods(), isNot(contains('Messaging#requestPermission')));
    });
  }

  test('obté, renova i invalida el token de registre', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    answers['Messaging#getToken'] = {'token': 'token-fcm'};
    final messaging = FirebasePushMessaging();
    await messaging.initialize();

    expect(await messaging.getToken(), 'token-fcm');

    final renewed = messaging.onTokenRefresh.first;
    await fromNative('Messaging#onTokenRefresh', 'token-nou');
    expect(await renewed, 'token-nou');

    await messaging.deleteToken();
    expect(methods(), contains('Messaging#deleteToken'));
  });

  test('retorna les dades de la notificació que ha obert l\'app', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final messaging = FirebasePushMessaging();
    await messaging.initialize();
    expect(await messaging.initialNotification(), isNull);

    answers['Messaging#getInitialMessage'] = {
      'data': {'type': 'event_reminder', 'eventId': 'evt-1'},
    };
    expect(await messaging.initialNotification(), {
      'type': 'event_reminder',
      'eventId': 'evt-1',
    });
  });

  test('avisa de les notificacions tocades amb l\'app en segon pla', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final messaging = FirebasePushMessaging();
    await messaging.initialize();

    final opened = messaging.onNotificationOpened.first;
    await fromNative('Messaging#onMessageOpenedApp', {
      'data': {'type': 'event_reminder', 'eventId': 'evt-2'},
    });
    expect(await opened, {'type': 'event_reminder', 'eventId': 'evt-2'});
  });
}

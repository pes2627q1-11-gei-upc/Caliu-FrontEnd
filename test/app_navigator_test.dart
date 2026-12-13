import 'dart:async';

import 'package:caliu/app_navigator.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/device_tokens_api.dart';
import 'package:caliu/data/push_notifications.dart';
import 'package:caliu/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _fakeDetail(String eventId) => Text('fitxa $eventId');

/// FCM fals: només les notificacions tocades.
class _TappedNotifications implements PushMessaging {
  final opened = StreamController<Map<String, String>>.broadcast();
  Map<String, String>? initial;

  @override
  Future<void> initialize() async {}

  @override
  Future<Map<String, String>?> initialNotification() async => initial;

  @override
  Stream<Map<String, String>> get onNotificationOpened => opened.stream;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<String?> getToken() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Future<void> deleteToken() async {}
}

class _NoDevices implements DeviceTokensApi {
  @override
  Future<void> register({
    required String authToken,
    required String deviceToken,
    required DevicePlatform platform,
  }) async {}
}

class _NoSession implements AuthSessionStore {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> saveToken(String value) async {}

  @override
  Future<void> clear() async {}
}

Future<GlobalKey<NavigatorState>> _pumpApp(WidgetTester tester) async {
  final key = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MaterialApp(navigatorKey: key, home: const Text('inici')),
  );
  return key;
}

void main() {
  group('Obrir la fitxa en tocar la notificació (tasca #273)', () {
    testWidgets('un recordatori obre la fitxa de l\'esdeveniment', (
      tester,
    ) async {
      final key = await _pumpApp(tester);

      openNotification(
        {'type': eventReminderType, 'eventId': 'evt-1'},
        navigatorKey: key,
        builder: _fakeDetail,
      );
      await tester.pumpAndSettle();

      expect(find.text('fitxa evt-1'), findsOneWidget);
      // Enrere torna a la pantalla on era l'usuari.
      key.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('inici'), findsOneWidget);
    });

    testWidgets('les altres notificacions no obren res', (tester) async {
      final key = await _pumpApp(tester);

      for (final data in [
        {'type': 'altre', 'eventId': 'evt-1'},
        {'type': eventReminderType},
        {'type': eventReminderType, 'eventId': ''},
      ]) {
        openNotification(data, navigatorKey: key, builder: _fakeDetail);
      }
      await tester.pumpAndSettle();

      expect(find.textContaining('fitxa'), findsNothing);
      expect(find.text('inici'), findsOneWidget);
    });

    test('sense cap navegador muntat no falla', () {
      expect(
        openEventDetail(
          'evt-1',
          navigatorKey: GlobalKey<NavigatorState>(),
          builder: _fakeDetail,
        ),
        isFalse,
      );
    });

    testWidgets('MyApp fa servir el navegador de l\'app', (tester) async {
      await tester.pumpWidget(const MyApp(home: Text('inici')));

      expect(openEventDetail('evt-9', builder: _fakeDetail), isTrue);
      await tester.pumpAndSettle();

      expect(find.text('fitxa evt-9'), findsOneWidget);
    });

    testWidgets('MyApp obre la fitxa del recordatori que ha obert l\'app', (
      tester,
    ) async {
      final messaging = _TappedNotifications()
        ..initial = {'type': eventReminderType, 'eventId': 'evt-7'};
      final push = PushNotificationService(
        messaging: messaging,
        api: _NoDevices(),
        session: _NoSession(),
        platform: DevicePlatform.android,
      );

      await tester.pumpWidget(
        MyApp(home: const Text('inici'), push: push, eventScreen: _fakeDetail),
      );
      await tester.pumpAndSettle();
      expect(find.text('fitxa evt-7'), findsOneWidget);

      // I les que es toquen amb l'app oberta.
      messaging.opened.add({'type': eventReminderType, 'eventId': 'evt-8'});
      await tester.pumpAndSettle();
      expect(find.text('fitxa evt-8'), findsOneWidget);
    });
  });
}

import 'dart:async';

import 'package:caliu/app_navigator.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/device_tokens_api.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/data/push_notifications.dart';
import 'package:caliu/event_detail_screen.dart';
import 'package:caliu/main.dart';
import 'package:caliu/widgets/event_chat_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

// #401: when tapping the notification of a new message, the app opens the event
// chat.

Widget _fakeDetail(String eventId) => Text('fitxa $eventId');
Widget _fakeChat(String eventId) => Text('xat $eventId');

const _membersOnly = ValueKey('event-chat-members-only');

/// Fake FCM: only tapped notifications.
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

class _Session implements AuthSessionStore {
  @override
  Future<String?> readToken() async => 'jwt-test';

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
  group('eventChatId', () {
    test('llegeix l’esdeveniment dels avisos de xat', () {
      expect(eventChatId({'type': eventChatType, 'eventId': 'evt-1'}), 'evt-1');
      expect(eventChatId({'type': eventChatType}), isNull);
      expect(eventChatId({'type': eventChatType, 'eventId': ''}), isNull);
      expect(eventChatId({'type': eventReminderType, 'eventId': 'e'}), isNull);
      expect(eventReminderId({'type': eventChatType, 'eventId': 'e'}), isNull);
    });
  });

  group('openNotification', () {
    testWidgets('un avís de xat obre el xat i enrere torna on era', (
      tester,
    ) async {
      final key = await _pumpApp(tester);

      openNotification(
        {'type': eventChatType, 'eventId': 'evt-1'},
        navigatorKey: key,
        builder: _fakeDetail,
        chatBuilder: _fakeChat,
      );
      await tester.pumpAndSettle();

      expect(find.text('xat evt-1'), findsOneWidget);
      key.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('inici'), findsOneWidget);
    });

    testWidgets('un recordatori continua obrint la fitxa', (tester) async {
      final key = await _pumpApp(tester);

      openNotification(
        {'type': eventReminderType, 'eventId': 'evt-2'},
        navigatorKey: key,
        builder: _fakeDetail,
        chatBuilder: _fakeChat,
      );
      await tester.pumpAndSettle();

      expect(find.text('fitxa evt-2'), findsOneWidget);
      expect(find.textContaining('xat'), findsNothing);
    });

    testWidgets('un avís de xat sense esdeveniment no obre res', (
      tester,
    ) async {
      final key = await _pumpApp(tester);

      openNotification(
        {'type': eventChatType},
        navigatorKey: key,
        builder: _fakeDetail,
        chatBuilder: _fakeChat,
      );
      await tester.pumpAndSettle();

      expect(find.text('inici'), findsOneWidget);
    });

    test('per defecte, obre la fitxa amb el xat', () {
      final screen = eventChatDetailScreen('evt-3') as EventDetailScreen;
      expect(screen.eventId, 'evt-3');
      expect(screen.openChat, isTrue);
      expect(
        (eventDetailScreen('evt-3') as EventDetailScreen).openChat,
        isFalse,
      );
    });

    testWidgets('MyApp obre el xat de l’avís que ha obert l’app i dels que '
        'es toquen amb l’app oberta', (tester) async {
      final messaging = _TappedNotifications()
        ..initial = {'type': eventChatType, 'eventId': 'evt-7'};
      final push = PushNotificationService(
        messaging: messaging,
        api: _NoDevices(),
        session: _NoSession(),
        platform: DevicePlatform.android,
      );

      await tester.pumpWidget(
        MyApp(
          home: const Text('inici'),
          push: push,
          eventScreen: _fakeDetail,
          chatScreen: _fakeChat,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('xat evt-7'), findsOneWidget);

      messaging.opened.add({'type': eventChatType, 'eventId': 'evt-8'});
      await tester.pumpAndSettle();
      expect(find.text('xat evt-8'), findsOneWidget);
    });
  });

  group('EventChatButton(autoOpen)', () {
    const event = Event(id: 'e1', title: 'Concert de jazz');

    Future<List<EventChatRoom>> pump(
      WidgetTester tester,
      EventChatApi api, {
      bool autoOpen = true,
    }) async {
      final opened = <EventChatRoom>[];
      Widget button() => LocalizedTestApp(
        home: Scaffold(
          body: EventChatButton(
            event: event,
            api: api,
            autoOpen: autoOpen,
            openChat: (context, event, room) async => opened.add(room),
          ),
        ),
      );
      await tester.pumpWidget(button());
      await tester.pumpAndSettle();
      // Rebuilding the button does not enter it again.
      await tester.pumpWidget(button());
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('un membre entra al xat sense tocar el botó, un sol cop', (
      tester,
    ) async {
      final opened = await pump(
        tester,
        MockEventChatApi(session: _Session(), memberOf: {'e1'}),
      );
      expect(opened.map((room) => room.eventId), ['e1']);
    });

    testWidgets('si ja no és membre, se li explica com al botó', (
      tester,
    ) async {
      final opened = await pump(
        tester,
        MockEventChatApi(session: _Session(), memberOf: {}),
      );
      expect(opened, isEmpty);
      expect(find.byKey(_membersOnly), findsOneWidget);
    });

    testWidgets('sense autoOpen no hi entra fins que es toca', (tester) async {
      final opened = await pump(
        tester,
        MockEventChatApi(session: _Session(), memberOf: {'e1'}),
        autoOpen: false,
      );
      expect(opened, isEmpty);
    });
  });

  testWidgets('la fitxa amb openChat entra al xat un cop carregada', (
    tester,
  ) async {
    // Whoever is not a member sees the room notice: it proves entering was
    // attempted without opening the real chat screen.
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          LocalizedTestApp(
            home: EventDetailScreen(
              eventId: 'e1',
              openChat: true,
              chatApi: MockEventChatApi(session: _Session(), memberOf: {}),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(_membersOnly), findsOneWidget);

        await tester.tap(find.text('D’acord'));
        await tester.pumpAndSettle();
        expect(find.byKey(_membersOnly), findsNothing);
        expect(find.byType(EventChatButton), findsOneWidget);
      },
      () => MockClient(
        (_) async => http.Response('{"id":"e1","title":"Concert"}', 200),
      ),
    );
  });

  testWidgets('el xat s’obre un sol cop encara que el botó es torni a crear', (
    tester,
  ) async {
    // When the check-in window closes, the «Xat» button changes position and
    // is recreated: it must not enter the chat again.
    final start = DateTime.utc(2026, 12, 5, 18);
    final body =
        '{"id":"e1","title":"Concert",'
        '"startDate":"${start.toIso8601String()}",'
        '"endDate":"${start.add(const Duration(hours: 2)).toIso8601String()}"}';
    final api = MockEventChatApi(session: _Session(), memberOf: {});
    Widget detail(DateTime now) => LocalizedTestApp(
      home: EventDetailScreen(
        eventId: 'e1',
        openChat: true,
        chatApi: api,
        now: now,
      ),
    );
    await http.runWithClient(() async {
      await tester.pumpWidget(detail(start.add(const Duration(hours: 1))));
      await tester.pumpAndSettle();
      expect(find.byKey(_membersOnly), findsOneWidget);
      await tester.tap(find.text('D’acord'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(detail(start.add(const Duration(days: 1))));
      await tester.pumpAndSettle();
      expect(find.byKey(_membersOnly), findsNothing);
    }, () => MockClient((_) async => http.Response(body, 200)));
  });
}

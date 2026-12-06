import 'dart:async';

import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/data/event_chat_controller.dart';
import 'package:caliu/data/event_chat_socket.dart';
import 'package:caliu/event_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/event_chat_fakes.dart';
import 'support/localized_test_app.dart';
import 'support/realtime_fakes.dart';

EventChatSocket _socket(FakeRealtimeConnector connector) => EventChatSocket(
  session: FakeRealtimeSession(),
  connector: connector.call,
  uri: Uri.parse('ws://api.test/ws'),
);

Future<void> _connect(FakeRealtimeConnector connector) async {
  connector.last.serverSends({'type': 'auth_ok', 'userId': 'me'});
  await pumpEventQueue();
}

void main() {
  test('el retard de reconnexió creix fins a 30 s', () {
    final delays = [
      for (var i = 0; i < 7; i++) EventChatController.defaultReconnectDelay(i),
    ];
    expect(delays.map((d) => d.inSeconds), [1, 2, 4, 8, 16, 30, 30]);
  });

  test('es reconnecta i recarrega el que s’ha perdut', () async {
    final connector = FakeRealtimeConnector();
    final api = MockEventChatApi(
      userId: 'me',
      seed: {
        'e1': [chatMessage('m1', at: DateTime(2026, 12, 6, 18))],
      },
    );
    final attempts = <int>[];
    final chat = EventChatController(
      eventId: 'e1',
      api: api,
      socket: _socket(connector),
      reconnectDelay: (attempt) {
        attempts.add(attempt);
        return Duration.zero;
      },
    );
    addTearDown(chat.dispose);

    await chat.load();
    await chat.startRealtime();
    await _connect(connector);
    expect(chat.isRealtimeConnected, isTrue);

    // Es perd la connexió i, mentrestant, algú escriu.
    await connector.last.serverCloses(1006);
    await pumpEventQueue();
    expect(chat.isRealtimeConnected, isFalse);
    expect(chat.isReconnecting, isTrue);
    api.addMessage(chatMessage('m2', at: DateTime(2026, 12, 6, 18, 10)));

    // El temporitzador (0 s) torna a obrir la connexió.
    await Future<void>.delayed(Duration.zero);
    await pumpEventQueue();
    expect(connector.channels, hasLength(2));
    await _connect(connector);
    await pumpEventQueue();

    expect(attempts, [0]);
    expect(chat.isReconnecting, isFalse);
    expect(chat.messages.map((m) => m.id), ['m1', 'm2']);
  });

  test('si no es pot connectar, ho torna a provar amb més retard', () async {
    final connector = FakeRealtimeConnector()..failNext = true;
    final attempts = <int>[];
    final chat = EventChatController(
      eventId: 'e1',
      api: MockEventChatApi(),
      socket: _socket(connector),
      reconnectDelay: (attempt) {
        attempts.add(attempt);
        return Duration.zero;
      },
    );
    addTearDown(chat.dispose);

    await chat.startRealtime();
    await pumpEventQueue();
    await Future<void>.delayed(Duration.zero);
    await pumpEventQueue();

    expect(attempts, [0]);
    expect(connector.channels, hasLength(1));
    await _connect(connector);
    expect(chat.isRealtimeConnected, isTrue);
  });

  test('amb el token caducat no es reconnecta', () async {
    final connector = FakeRealtimeConnector();
    final chat = EventChatController(
      eventId: 'e1',
      api: MockEventChatApi(),
      socket: _socket(connector),
      reconnectDelay: (_) => Duration.zero,
    );
    addTearDown(chat.dispose);

    await chat.startRealtime();
    await _connect(connector);
    await connector.last.serverCloses(4003);
    await pumpEventQueue();
    await Future<void>.delayed(Duration.zero);

    expect(chat.sessionExpired, isTrue);
    expect(chat.isReconnecting, isFalse);
    expect(connector.channels, hasLength(1));
  });

  test('en tornar a l’app es reconnecta de seguida', () async {
    final connector = FakeRealtimeConnector();
    final chat = EventChatController(
      eventId: 'e1',
      api: MockEventChatApi(),
      socket: _socket(connector),
      reconnectDelay: (_) => const Duration(hours: 1),
    );
    addTearDown(chat.dispose);

    await chat.load();
    await chat.startRealtime();
    await _connect(connector);
    await connector.last.serverCloses(1006);
    await pumpEventQueue();

    await chat.resume();
    expect(connector.channels, hasLength(2));
    await _connect(connector);
    expect(chat.isRealtimeConnected, isTrue);
  });

  testWidgets('avisa mentre es reconnecta', (tester) async {
    final connector = FakeRealtimeConnector();
    await tester.pumpWidget(
      LocalizedTestApp(
        home: EventChatScreen(
          eventId: 'e1',
          eventTitle: 'Jazz',
          api: MockEventChatApi(),
          socket: _socket(connector),
        ),
      ),
    );
    await tester.pumpAndSettle();
    connector.last.serverSends({'type': 'auth_ok', 'userId': 'me'});
    await tester.pump();

    unawaited(connector.last.serverCloses(1006));
    // La barra de progrés és indeterminada: no es pot fer pumpAndSettle.
    await tester.pump();
    await tester.pump();

    expect(
      find.byKey(const ValueKey('event-chat-reconnecting')),
      findsOneWidget,
    );
    expect(
      find.text('S’ha perdut la connexió. Reconnectant…'),
      findsOneWidget,
    );
  });
}

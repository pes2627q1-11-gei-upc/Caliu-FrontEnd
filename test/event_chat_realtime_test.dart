import 'dart:async';

import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/data/event_chat_controller.dart';
import 'package:caliu/data/event_chat_socket.dart';
import 'package:caliu/data/realtime/realtime_channel.dart';
import 'package:caliu/event_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';
import 'support/realtime_fakes.dart';

Map<String, Object?> _messageJson(
  String id, {
  String eventId = 'e1',
  String senderId = 'u1',
  String text = 'Hola!',
  String? avatarUrl,
}) => {
  'id': id,
  'eventId': eventId,
  'sender': {'id': senderId, 'username': 'anna', 'avatarUrl': avatarUrl},
  'text': text,
  'createdAt': '2026-12-06T18:05:00.000Z',
  'deletedAt': null,
};

EventChatSocket _socket(
  FakeRealtimeConnector connector, {
  FakeRealtimeSession? session,
}) => EventChatSocket(
  session: session ?? FakeRealtimeSession(),
  connector: connector.call,
  uri: Uri.parse('ws://api.test/ws'),
);

void main() {
  test('realtimeUri passa de http a ws i de https a wss', () {
    expect(
      realtimeUri('http://10.0.2.2:3000').toString(),
      'ws://10.0.2.2:3000/ws',
    );
    expect(
      realtimeUri('https://caliu-api.onrender.com/').toString(),
      'wss://caliu-api.onrender.com/ws',
    );
  });

  group('EventChatSocket', () {
    test('s’autentica amb el primer missatge i espera auth_ok', () async {
      final connector = FakeRealtimeConnector();
      final socket = _socket(connector);
      addTearDown(socket.close);
      final events = <EventChatSocketEvent>[];
      socket.events.listen(events.add);

      await socket.connect();
      expect(connector.uris.single.toString(), 'ws://api.test/ws');
      expect(connector.last.sentJson.single, {
        'type': 'auth',
        'token': 'jwt-test',
      });
      expect(socket.isConnected, isFalse);

      connector.last.serverSends({'type': 'auth_ok', 'userId': 'me'});
      await pumpEventQueue();

      expect(socket.isConnected, isTrue);
      expect(
        events.single,
        isA<EventChatSocketConnected>().having((e) => e.userId, 'userId', 'me'),
      );
    });

    test('emet els missatges nous i ignora la resta', () async {
      final connector = FakeRealtimeConnector();
      final socket = _socket(connector);
      addTearDown(socket.close);
      final events = <EventChatSocketEvent>[];
      socket.events.listen(events.add);

      await socket.connect();
      connector.last
        ..serverSends({'type': 'auth_ok', 'userId': 'me'})
        ..serverSends({'type': 'message', 'message': _messageJson('m1')})
        ..serverSends({'type': 'message', 'message': 'trencat'})
        ..serverSends({'type': 'pong'});
      await pumpEventQueue();

      final messages = events.whereType<EventChatSocketMessage>().toList();
      expect(messages.single.message.id, 'm1');
    });

    test('sense sessió no es connecta', () async {
      final connector = FakeRealtimeConnector();
      final socket = _socket(
        connector,
        session: FakeRealtimeSession(null),
      );
      addTearDown(socket.close);
      final events = <EventChatSocketEvent>[];
      socket.events.listen(events.add);

      await socket.connect();
      await pumpEventQueue();

      expect(connector.uris, isEmpty);
      expect(
        events.single,
        isA<EventChatSocketDisconnected>().having(
          (e) => e.isAuthFailure,
          'isAuthFailure',
          isTrue,
        ),
      );
    });

    test('informa del codi quan el servidor tanca', () async {
      final connector = FakeRealtimeConnector();
      final socket = _socket(connector);
      addTearDown(socket.close);
      final events = <EventChatSocketEvent>[];
      socket.events.listen(events.add);

      await socket.connect();
      connector.last.serverSends({'type': 'auth_ok'});
      await pumpEventQueue();
      await connector.last.serverCloses(4003);
      await pumpEventQueue();

      expect(socket.isConnected, isFalse);
      expect(
        events.last,
        isA<EventChatSocketDisconnected>().having((e) => e.code, 'code', 4003),
      );
    });

    test('si no arriba auth_ok a temps, tanca la connexió', () async {
      final connector = FakeRealtimeConnector();
      final socket = EventChatSocket(
        session: FakeRealtimeSession(),
        connector: connector.call,
        uri: Uri.parse('ws://api.test/ws'),
        authTimeout: const Duration(milliseconds: 10),
      );
      addTearDown(socket.close);

      await socket.connect();
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(connector.last.closed, isTrue);
      expect(socket.isActive, isFalse);
    });
  });

  group('EventChatController en temps real', () {
    test('afegeix els missatges nous de la sala', () async {
      final connector = FakeRealtimeConnector();
      final chat = EventChatController(
        eventId: 'e1',
        api: MockEventChatApi(userId: 'me'),
        socket: _socket(connector),
      );
      addTearDown(chat.dispose);

      await chat.load();
      await chat.startRealtime();
      connector.last
        ..serverSends({'type': 'auth_ok', 'userId': 'me'})
        ..serverSends({'type': 'message', 'message': _messageJson('m1')})
        ..serverSends({
          'type': 'message',
          'message': _messageJson('altre', eventId: 'e2'),
        });
      await pumpEventQueue();

      expect(chat.isRealtimeConnected, isTrue);
      expect(chat.messages.map((m) => m.id), ['m1']);
    });

    test('el propi rebut pel WebSocket substitueix el pendent', () async {
      final connector = FakeRealtimeConnector();
      final gate = Completer<void>();
      final api = _SlowApi(gate.future);
      final chat = EventChatController(
        eventId: 'e1',
        api: api,
        socket: _socket(connector),
      );
      addTearDown(chat.dispose);

      await chat.load();
      await chat.startRealtime();
      connector.last.serverSends({'type': 'auth_ok', 'userId': 'me'});
      await pumpEventQueue();

      final sending = chat.send('Hola!');
      expect(chat.pending, hasLength(1));

      connector.last.serverSends({
        'type': 'message',
        'message': _messageJson('m9', senderId: 'me'),
      });
      await pumpEventQueue();
      expect(chat.pending, isEmpty);
      expect(chat.messages.single.id, 'm9');

      gate.complete();
      await sending;
      expect(chat.messages.single.id, 'm9');
    });
  });

  testWidgets('la pantalla mostra els missatges que arriben', (tester) async {
    final connector = FakeRealtimeConnector();
    await tester.pumpWidget(
      LocalizedTestApp(
        home: EventChatScreen(
          eventId: 'e1',
          eventTitle: 'Jazz',
          api: MockEventChatApi(userId: 'me'),
          socket: _socket(connector),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('event-chat-empty')), findsOneWidget);

    connector.last
      ..serverSends({'type': 'auth_ok', 'userId': 'me'})
      ..serverSends({
        'type': 'message',
        'message': _messageJson('m1', text: 'Algú ve amb tren?'),
      });
    await tester.pumpAndSettle();

    expect(find.text('Algú ve amb tren?'), findsOneWidget);
    expect(find.byKey(const ValueKey('event-chat-avatar-m1')), findsOneWidget);
  });
}

/// Repositori on el POST tarda fins que el test ho diu.
class _SlowApi extends MockEventChatApi {
  _SlowApi(this._gate) : super(userId: 'me');

  final Future<void> _gate;

  @override
  Future<EventChatMessage> sendMessage(String eventId, String text) async {
    await _gate;
    return EventChatMessage(
      id: 'm9',
      eventId: eventId,
      sender: const EventChatSender(id: 'me', username: 'jo'),
      text: text,
      createdAt: DateTime.utc(2026, 12, 6, 18, 5).toLocal(),
    );
  }
}

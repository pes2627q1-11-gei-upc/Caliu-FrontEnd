import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/data/event_chat_controller.dart';
import 'package:caliu/data/event_chat_socket.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/event_chat_fakes.dart';
import 'support/realtime_fakes.dart';

class _BrokenSession implements AuthSessionStore {
  @override
  Future<String?> readToken() async =>
      throw Exception('Keystore no disponible');

  @override
  Future<void> saveToken(String token) async {}

  @override
  Future<void> clear() async {}
}

EventChatSocket _socket(
  FakeRealtimeConnector connector, {
  AuthSessionStore? session,
}) => EventChatSocket(
  session: session ?? FakeRealtimeSession(),
  connector: connector.call,
  uri: Uri.parse('ws://api.test/ws'),
);

void main() {
  group('EventChatSocket', () {
    test('si no es pot connectar avisa sense codi d’autenticació', () async {
      final connector = FakeRealtimeConnector()..failNext = true;
      final socket = _socket(connector);
      addTearDown(socket.close);
      final events = <EventChatSocketEvent>[];
      socket.events.listen(events.add);

      await socket.connect();
      await pumpEventQueue();

      expect(socket.isActive, isFalse);
      expect(
        events.single,
        isA<EventChatSocketDisconnected>()
            .having((e) => e.code, 'code', isNull)
            .having((e) => e.isAuthFailure, 'isAuthFailure', isFalse),
      );
    });

    test('si no es pot llegir la sessió no es connecta', () async {
      final connector = FakeRealtimeConnector();
      final socket = _socket(connector, session: _BrokenSession());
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

    test('ignora els missatges que no són JSON o no tenen format', () async {
      final connector = FakeRealtimeConnector();
      final socket = _socket(connector);
      addTearDown(socket.close);
      final events = <EventChatSocketEvent>[];
      socket.events.listen(events.add);

      await socket.connect();
      connector.last
        ..serverSendsRaw('no és json')
        ..serverSendsRaw('[1, 2, 3]')
        ..serverSends({'type': 'auth_ok', 'userId': 42});
      await pumpEventQueue();

      expect(
        events.single,
        isA<EventChatSocketConnected>().having((e) => e.userId, 'userId', null),
      );
    });

    test('no obre una segona connexió si ja n’hi ha una', () async {
      final connector = FakeRealtimeConnector();
      final socket = _socket(connector);
      addTearDown(socket.close);

      await socket.connect();
      await socket.connect();

      expect(connector.channels, hasLength(1));
      expect(socket.isActive, isTrue);
    });

    test('un cop tancat no es torna a connectar ni emet res', () async {
      final connector = FakeRealtimeConnector();
      final socket = _socket(connector);
      final events = <EventChatSocketEvent>[];
      var closed = false;
      socket.events.listen(events.add, onDone: () => closed = true);

      await socket.connect();
      final channel = connector.last;
      await socket.close();
      await socket.close();
      await socket.connect();
      await pumpEventQueue();

      expect(closed, isTrue);
      expect(channel.closed, isTrue);
      expect(connector.channels, hasLength(1));
      expect(events, isEmpty);
    });
  });

  test(
    'en connectar-se recupera els missatges enviats mentre es connectava',
    () async {
      final connector = FakeRealtimeConnector();
      final api = MockEventChatApi(
        userId: 'me',
        seed: {
          'e1': [chatMessage('m1', at: DateTime(2026, 12, 6, 18))],
        },
      );
      final chat = EventChatController(
        eventId: 'e1',
        api: api,
        socket: _socket(connector),
      );
      addTearDown(chat.dispose);

      await chat.load();
      expect(chat.messages.map((m) => m.id), ['m1']);

      // Someone writes after the history GET but before auth_ok:
      // it is neither in the received history nor arrives through the
      // WebSocket.
      api.addMessage(chatMessage('m2', at: DateTime(2026, 12, 6, 18, 1)));
      await chat.startRealtime();
      connector.last.serverSends({'type': 'auth_ok', 'userId': 'me'});
      await pumpEventQueue();

      expect(chat.isRealtimeConnected, isTrue);
      expect(chat.messages.map((m) => m.id), ['m1', 'm2']);
    },
  );
}

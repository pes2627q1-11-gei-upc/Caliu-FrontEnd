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

void main() {
  testWidgets('l’historial mostra els esborrats com a retirats', (
    tester,
  ) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: EventChatScreen(
          eventId: 'e1',
          eventTitle: 'Jazz',
          api: MockEventChatApi(
            seed: {
              'e1': [
                chatMessage('m1', text: 'Hola'),
                chatMessage(
                  'm2',
                  at: DateTime(2026, 12, 6, 18, 1),
                  deletedAt: DateTime(2026, 12, 6, 18, 2),
                ),
              ],
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hola'), findsOneWidget);
    expect(find.byKey(const ValueKey('event-chat-removed-m2')), findsOneWidget);
    expect(find.text('Missatge retirat per l’autor'), findsOneWidget);
  });

  test('el socket llegeix message_deleted', () async {
    final connector = FakeRealtimeConnector();
    final socket = _socket(connector);
    addTearDown(socket.close);
    final events = <EventChatSocketEvent>[];
    socket.events.listen(events.add);

    await socket.connect();
    connector.last
      ..serverSends({'type': 'auth_ok'})
      ..serverSends({
        'type': 'message_deleted',
        'eventId': 'e1',
        'messageId': 'm1',
        'deletedAt': '2026-12-06T18:10:00.000Z',
      })
      ..serverSends({'type': 'message_deleted', 'eventId': 'e1'});
    await pumpEventQueue();

    final deleted = events.whereType<EventChatSocketDeleted>().single;
    expect(deleted.eventId, 'e1');
    expect(deleted.messageId, 'm1');
    expect(deleted.deletedAt.isUtc, isFalse);
  });

  testWidgets('un esborrat en temps real es mostra a l’instant', (
    tester,
  ) async {
    final connector = FakeRealtimeConnector();
    await tester.pumpWidget(
      LocalizedTestApp(
        home: EventChatScreen(
          eventId: 'e1',
          eventTitle: 'Jazz',
          api: MockEventChatApi(
            seed: {
              'e1': [chatMessage('m1', text: 'Ups, número equivocat')],
            },
          ),
          socket: _socket(connector),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ups, número equivocat'), findsOneWidget);

    connector.last
      ..serverSends({'type': 'auth_ok', 'userId': 'me'})
      ..serverSends({
        'type': 'message_deleted',
        'eventId': 'e1',
        'messageId': 'm1',
        'deletedAt': '2026-12-06T18:10:00.000Z',
      });
    await tester.pumpAndSettle();

    expect(find.text('Ups, número equivocat'), findsNothing);
    expect(find.text('Missatge retirat per l’autor'), findsOneWidget);
  });

  test('markDeleted ignora els d’altres sales i els desconeguts', () async {
    final chat = EventChatController(eventId: 'e1', api: MockEventChatApi());
    addTearDown(chat.dispose);
    chat.merge([chatMessage('m1')]);

    chat.markDeleted('no-existeix', DateTime(2026, 12, 6));
    expect(chat.messages.single.isDeleted, isFalse);

    chat.markDeleted('m1', DateTime(2026, 12, 6));
    expect(chat.messages.single.isDeleted, isTrue);
    expect(chat.messages.single.text, isNull);
  });
}

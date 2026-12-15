import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/data/event_chat_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/event_chat_fakes.dart';

void main() {
  test('carrega els més recents i sap quins són propis', () async {
    final api = MockEventChatApi(
      userId: 'me',
      seed: {
        'e1': [
          chatMessage('m1', senderId: 'u1'),
          chatMessage('m2', senderId: 'me', at: DateTime(2026, 12, 6, 18, 1)),
        ],
      },
    );
    final chat = EventChatController(eventId: 'e1', api: api);
    addTearDown(chat.dispose);

    await chat.load();

    expect(chat.isLoaded, isTrue);
    expect(chat.messages.map((m) => m.id), ['m1', 'm2']);
    expect(chat.isMine(chat.messages.first), isFalse);
    expect(chat.isMine(chat.messages.last), isTrue);
    expect(chat.hasOlder, isFalse);
  });

  test('pagina cap enrere sense perdre l’ordre cronològic', () async {
    final api = MockEventChatApi(
      seed: {'e1': chatHistory(eventChatPageSize + 5)},
    );
    final chat = EventChatController(eventId: 'e1', api: api);
    addTearDown(chat.dispose);

    await chat.load();
    expect(chat.messages, hasLength(eventChatPageSize));
    expect(chat.hasOlder, isTrue);

    await chat.loadOlder();
    expect(chat.messages, hasLength(eventChatPageSize + 5));
    expect(chat.messages.first.id, 'm0');
    expect(chat.hasOlder, isFalse);
  });

  test('merge no duplica i ignora altres sales', () async {
    final chat = EventChatController(eventId: 'e1', api: MockEventChatApi());
    addTearDown(chat.dispose);

    chat.merge([chatMessage('m2', at: DateTime(2026, 12, 6, 19))]);
    chat.merge([
      chatMessage('m1', at: DateTime(2026, 12, 6, 18)),
      chatMessage('m2', at: DateTime(2026, 12, 6, 19)),
      chatMessage('x', eventId: 'e2'),
    ]);

    expect(chat.messages.map((m) => m.id), ['m1', 'm2']);
  });

  test('un missatge esborrat no torna a aparèixer amb text', () async {
    final chat = EventChatController(eventId: 'e1', api: MockEventChatApi());
    addTearDown(chat.dispose);

    chat.merge([chatMessage('m1', deletedAt: DateTime(2026, 12, 6, 19))]);
    chat.merge([chatMessage('m1')]);

    expect(chat.messages.single.isDeleted, isTrue);
  });

  test('sense «Hi aniré» guarda l’error', () async {
    final chat = EventChatController(
      eventId: 'e1',
      api: MockEventChatApi(memberOf: {}),
    );
    addTearDown(chat.dispose);

    await chat.load();

    expect(chat.error?.failure, EventChatFailure.notMember);
    expect(chat.messages, isEmpty);
  });
}

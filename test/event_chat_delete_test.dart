import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/data/event_chat_controller.dart';
import 'package:caliu/event_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/event_chat_fakes.dart';
import 'support/localized_test_app.dart';

MockEventChatApi _api() => MockEventChatApi(
  userId: 'me',
  seed: {
    'e1': [
      chatMessage('m1', senderId: 'u1', text: 'Algú hi va?'),
      chatMessage(
        'm2',
        senderId: 'me',
        username: 'jo',
        text: 'Número equivocat',
        at: DateTime(2026, 12, 6, 18, 1),
      ),
    ],
  },
);

Future<MockEventChatApi> _pump(WidgetTester tester) async {
  final api = _api();
  await tester.pumpWidget(
    LocalizedTestApp(
      home: EventChatScreen(eventId: 'e1', eventTitle: 'Jazz', api: api),
    ),
  );
  await tester.pumpAndSettle();
  return api;
}

void main() {
  group('EventChatController.delete', () {
    test('esborra un missatge propi', () async {
      final chat = EventChatController(eventId: 'e1', api: _api());
      addTearDown(chat.dispose);
      await chat.load();
      final mine = chat.messageById('m2')!;

      expect(chat.canDelete(mine), isTrue);
      expect(await chat.delete('m2'), isNull);

      expect(chat.messageById('m2')!.isDeleted, isTrue);
      expect(chat.canDelete(chat.messageById('m2')!), isFalse);
    });

    test('no deixa esborrar els dels altres', () async {
      final chat = EventChatController(eventId: 'e1', api: _api());
      addTearDown(chat.dispose);
      await chat.load();

      expect(chat.canDelete(chat.messageById('m1')!), isFalse);
      expect(await chat.delete('m1'), isNull);
      expect(chat.messageById('m1')!.isDeleted, isFalse);
    });

    test('si el servidor falla, no el marca i retorna l’error', () async {
      final chat = EventChatController(eventId: 'e1', api: _FailingApi());
      addTearDown(chat.dispose);
      await chat.load();

      final error = await chat.delete('m2');

      expect(error?.failure, EventChatFailure.network);
      expect(chat.messageById('m2')!.isDeleted, isFalse);
    });
  });

  testWidgets('mantenint premut un missatge propi es pot esborrar', (
    tester,
  ) async {
    final api = await _pump(tester);

    await tester.longPress(find.text('Número equivocat'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('event-chat-delete-option')));
    await tester.pumpAndSettle();

    expect(find.text('Vols esborrar el missatge?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('event-chat-delete-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Número equivocat'), findsNothing);
    expect(find.text('Missatge retirat per l’autor'), findsOneWidget);
    final page = await api.fetchMessages('e1');
    expect(page.items.last.isDeleted, isTrue);
  });

  testWidgets('si es cancel·la no s’esborra', (tester) async {
    await _pump(tester);

    await tester.longPress(find.text('Número equivocat'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('event-chat-delete-option')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel·lar'));
    await tester.pumpAndSettle();

    expect(find.text('Número equivocat'), findsOneWidget);
  });

  testWidgets('els missatges dels altres no tenen l’opció', (tester) async {
    await _pump(tester);

    await tester.longPress(find.text('Algú hi va?'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('event-chat-delete-option')),
      findsNothing,
    );
  });
}

class _FailingApi extends MockEventChatApi {
  _FailingApi()
    : super(
        userId: 'me',
        seed: {
          'e1': [chatMessage('m2', senderId: 'me')],
        },
      );

  @override
  Future<void> deleteMessage(String eventId, String messageId) async =>
      throw const EventChatException(EventChatFailure.network);
}

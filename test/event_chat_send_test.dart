import 'dart:async';

import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/data/event_chat_controller.dart';
import 'package:caliu/event_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/event_chat_fakes.dart';
import 'support/localized_test_app.dart';

/// Repository that lets the test control when (and how) each send finishes.
class _ControlledApi extends MockEventChatApi {
  _ControlledApi() : super(userId: 'me');

  final List<Completer<void>> gates = [];
  EventChatException? failWith;

  @override
  Future<EventChatMessage> sendMessage(String eventId, String text) async {
    final gate = Completer<void>();
    gates.add(gate);
    await gate.future;
    final error = failWith;
    if (error != null) throw error;
    return super.sendMessage(eventId, text);
  }
}

const _input = ValueKey('event-chat-input');
const _send = ValueKey('event-chat-send');

Future<void> _pump(WidgetTester tester, EventChatApi api) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: EventChatScreen(eventId: 'e1', eventTitle: 'Jazz', api: api),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('EventChatController.send', () {
    test('mostra el missatge com a pendent i després l’afegeix', () async {
      final api = _ControlledApi();
      final chat = EventChatController(eventId: 'e1', api: api);
      addTearDown(chat.dispose);
      await chat.load();

      final sending = chat.send('  Hola!  ');
      expect(chat.pending.single.text, 'Hola!');
      expect(chat.pending.single.failed, isFalse);

      api.gates.single.complete();
      expect(await sending, isNull);
      expect(chat.pending, isEmpty);
      expect(chat.messages.single.text, 'Hola!');
      expect(chat.isMine(chat.messages.single), isTrue);
    });

    test('si falla queda marcat i es pot tornar a provar', () async {
      final api = _ControlledApi()
        ..failWith = const EventChatException(EventChatFailure.network);
      final chat = EventChatController(eventId: 'e1', api: api);
      addTearDown(chat.dispose);
      await chat.load();

      final sending = chat.send('Hola');
      api.gates.single.complete();
      expect((await sending)?.failure, EventChatFailure.network);
      expect(chat.pending.single.failed, isTrue);
      expect(chat.messages, isEmpty);

      api.failWith = null;
      final retrying = chat.retry(chat.pending.single.localId);
      expect(chat.pending.single.failed, isFalse);
      api.gates.last.complete();
      expect(await retrying, isNull);
      expect(chat.pending, isEmpty);
      expect(chat.messages.single.text, 'Hola');
    });

    test('no envia textos buits ni massa llargs', () async {
      final api = _ControlledApi();
      final chat = EventChatController(eventId: 'e1', api: api);
      addTearDown(chat.dispose);

      expect(await chat.send('   '), isNull);
      expect(
        (await chat.send('a' * (maxEventChatMessageLength + 1)))?.failure,
        EventChatFailure.invalidText,
      );
      expect(chat.pending, isEmpty);
      expect(api.gates, isEmpty);
    });

    test('es pot descartar un missatge que ha fallat', () async {
      final api = _ControlledApi()
        ..failWith = const EventChatException(EventChatFailure.rateLimited);
      final chat = EventChatController(eventId: 'e1', api: api);
      addTearDown(chat.dispose);

      final sending = chat.send('Hola');
      api.gates.single.complete();
      await sending;
      chat.discard(chat.pending.single.localId);

      expect(chat.pending, isEmpty);
    });
  });

  group('Camp de text', () {
    testWidgets('envia amb el botó i buida el camp', (tester) async {
      final api = MockEventChatApi(
        userId: 'me',
        seed: {
          'e1': [chatMessage('m1', text: 'Algú hi va?')],
        },
      );
      await _pump(tester, api);

      final button = tester.widget<IconButton>(find.byKey(_send));
      expect(button.onPressed, isNull);

      await tester.enterText(find.byKey(_input), 'Jo hi vaig!');
      await tester.pump();
      await tester.tap(find.byKey(_send));
      await tester.pumpAndSettle();

      expect(find.text('Jo hi vaig!'), findsOneWidget);
      final field = tester.widget<TextField>(find.byKey(_input));
      expect(field.controller!.text, isEmpty);
      final page = await api.fetchMessages('e1');
      expect(page.items.last.text, 'Jo hi vaig!');
    });

    testWidgets('si falla mostra l’error i l’opció de tornar a provar', (
      tester,
    ) async {
      final api = _ControlledApi()
        ..failWith = const EventChatException(EventChatFailure.rateLimited);
      await _pump(tester, api);

      await tester.enterText(find.byKey(_input), 'Hola');
      await tester.pump();
      await tester.tap(find.byKey(_send));
      await tester.pump();
      expect(find.text('Enviant…'), findsOneWidget);

      api.gates.single.complete();
      await tester.pumpAndSettle();

      expect(find.text('No enviat · Tornar a provar'), findsOneWidget);
      expect(
        find.text(
          'Has enviat massa missatges seguits. Espera un moment i torna-ho a '
          'provar.',
        ),
        findsOneWidget,
      );

      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();
      api.failWith = null;
      await tester.tap(find.text('No enviat · Tornar a provar'));
      await tester.pump();
      api.gates.last.complete();
      await tester.pumpAndSettle();

      expect(find.text('No enviat · Tornar a provar'), findsNothing);
      expect(find.text('Hola'), findsOneWidget);
    });
  });
}

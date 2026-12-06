import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/event_chat_screen.dart';
import 'package:caliu/widgets/event_chat/event_chat_message_tile.dart';
import 'package:caliu/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/event_chat_fakes.dart';
import 'support/localized_test_app.dart';

final _now = DateTime(2026, 12, 6, 20);

Future<void> _pump(WidgetTester tester, EventChatApi api) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: EventChatScreen(
        eventId: 'e1',
        eventTitle: 'Concert de jazz',
        api: api,
        now: _now,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mostra autor, foto de perfil i hora de cada missatge', (
    tester,
  ) async {
    await _pump(
      tester,
      MockEventChatApi(
        userId: 'me',
        seed: {
          'e1': [
            chatMessage(
              'm1',
              senderId: 'u1',
              username: 'anna',
              avatarUrl: 'https://img.test/anna.png',
              text: 'Hola a tothom!',
              at: DateTime(2026, 12, 6, 18, 5),
            ),
            chatMessage(
              'm2',
              senderId: 'u2',
              username: 'pau',
              text: 'Ens veiem allà',
              at: DateTime(2026, 12, 6, 18, 30),
            ),
            chatMessage(
              'm3',
              senderId: 'me',
              username: 'jo',
              text: 'Perfecte!',
              at: DateTime(2026, 12, 6, 18, 31),
            ),
          ],
        },
      ),
    );

    expect(find.text('Hola a tothom!'), findsOneWidget);
    expect(find.text('anna'), findsOneWidget);
    expect(find.text('pau'), findsOneWidget);
    expect(find.text('18:05'), findsOneWidget);
    expect(find.text('18:31'), findsOneWidget);
    expect(find.text('Avui'), findsOneWidget);

    final avatar = tester.widget<UserAvatar>(
      find.byKey(const ValueKey('event-chat-avatar-m1')),
    );
    expect(avatar.avatarUrl, 'https://img.test/anna.png');
    expect(avatar.username, 'anna');
    expect(find.byKey(const ValueKey('event-chat-avatar-m2')), findsOneWidget);
    // Els missatges propis van sense foto ni nom.
    expect(find.byKey(const ValueKey('event-chat-avatar-m3')), findsNothing);
    expect(find.byKey(const ValueKey('event-chat-author-m3')), findsNothing);
  });

  testWidgets('agrupa els missatges seguits d’una mateixa persona', (
    tester,
  ) async {
    await _pump(
      tester,
      MockEventChatApi(seed: {'e1': chatHistory(3)}),
    );

    // Nom al primer, foto a l'últim.
    expect(find.byKey(const ValueKey('event-chat-author-m0')), findsOneWidget);
    expect(find.byKey(const ValueKey('event-chat-author-m1')), findsNothing);
    expect(find.byKey(const ValueKey('event-chat-avatar-m0')), findsNothing);
    expect(find.byKey(const ValueKey('event-chat-avatar-m2')), findsOneWidget);
  });

  testWidgets('un autor sense compte surt com a usuari eliminat', (
    tester,
  ) async {
    await _pump(
      tester,
      MockEventChatApi(
        seed: {
          'e1': [chatMessage('m1', username: null)],
        },
      ),
    );

    expect(find.text('Usuari eliminat'), findsOneWidget);
    final avatar = tester.widget<UserAvatar>(
      find.byKey(const ValueKey('event-chat-avatar-m1')),
    );
    expect(avatar.openProfileOnTap, isFalse);
  });

  testWidgets('sense accés mostra l’error i es pot reintentar', (tester) async {
    final api = MockEventChatApi(memberOf: {});
    await _pump(tester, api);

    expect(find.byKey(const ValueKey('event-chat-error')), findsOneWidget);

    api.setMember('e1', member: true);
    await tester.tap(find.text('Tornar a provar'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('event-chat-empty')), findsOneWidget);
  });

  test('separadors de dia i agrupació', () {
    final rows = buildEventChatRows([
      chatMessage('a', at: DateTime(2026, 12, 5, 23, 58)),
      chatMessage('b', at: DateTime(2026, 12, 6, 0, 1)),
      chatMessage('c', at: DateTime(2026, 12, 6, 0, 2)),
      chatMessage('d', senderId: 'u2', at: DateTime(2026, 12, 6, 0, 3)),
    ]);

    expect(rows.whereType<EventChatDayRow>(), hasLength(2));
    final messages = rows.whereType<EventChatMessageRow>().toList();
    expect(messages.map((r) => (r.showAuthor, r.showAvatar)), [
      (true, true),
      (true, false),
      (false, true),
      (true, true),
    ]);
  });
}

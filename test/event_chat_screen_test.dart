import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/event_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

void main() {
  testWidgets('mostra el títol, els participants i l’estat buit', (
    tester,
  ) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: EventChatScreen(
          eventId: 'e1',
          eventTitle: 'Concert de jazz',
          room: const EventChatRoom(id: 'r1', eventId: 'e1', memberCount: 12),
          api: MockEventChatApi(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Concert de jazz'), findsOneWidget);
    expect(find.text('Participants: 12'), findsOneWidget);
    expect(find.byKey(const ValueKey('event-chat-empty')), findsOneWidget);
    expect(find.text('Encara no hi ha missatges'), findsOneWidget);
  });

  testWidgets('sense sala mostra el nom genèric del xat', (tester) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('en'),
        home: EventChatScreen(
          eventId: 'e1',
          eventTitle: 'Jazz',
          api: MockEventChatApi(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Event chat'), findsOneWidget);
    expect(find.text('No messages yet'), findsOneWidget);
  });
}

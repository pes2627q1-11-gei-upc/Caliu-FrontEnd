import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/widgets/event_chat_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

class _Session implements AuthSessionStore {
  _Session([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

const _event = Event(id: 'e1', title: 'Concert de jazz');
const _button = ValueKey('event-chat-button');

Future<List<EventChatRoom>> _pump(
  WidgetTester tester,
  EventChatApi api, {
  WidgetBuilder? loginBuilder,
}) async {
  final opened = <EventChatRoom>[];
  await tester.pumpWidget(
    LocalizedTestApp(
      home: Scaffold(
        body: EventChatButton(
          event: _event,
          api: api,
          loginBuilder: loginBuilder,
          openChat: (context, event, room) async => opened.add(room),
        ),
      ),
    ),
  );
  return opened;
}

void main() {
  testWidgets('un membre entra a la sala', (tester) async {
    final opened = await _pump(
      tester,
      MockEventChatApi(memberOf: {'e1'}, memberCount: 7),
    );

    expect(find.text('Xat'), findsOneWidget);
    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();

    expect(opened.single.eventId, 'e1');
    expect(opened.single.memberCount, 7);
  });

  testWidgets('sense «Hi aniré» no hi entra i se li explica', (tester) async {
    final opened = await _pump(tester, MockEventChatApi(memberOf: {}));

    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
    expect(
      find.byKey(const ValueKey('event-chat-members-only')),
      findsOneWidget,
    );
    expect(find.text('Xat només per a assistents'), findsOneWidget);

    await tester.tap(find.text('D’acord'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('event-chat-members-only')), findsNothing);
  });

  testWidgets('sense sessió demana login i després entra', (tester) async {
    final session = _Session();
    final opened = await _pump(
      tester,
      MockEventChatApi(session: session, memberOf: {'e1'}),
      loginBuilder: (context) => Scaffold(
        body: TextButton(
          onPressed: () {
            session.token = 'jwt-test';
            Navigator.of(context).pop(true);
          },
          child: const Text('fer login'),
        ),
      ),
    );

    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();
    expect(find.text('Vols entrar al xat?'), findsOneWidget);

    await tester.tap(find.text('Inicia sessió').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('fer login'));
    await tester.pumpAndSettle();

    expect(opened.single.eventId, 'e1');
  });

  testWidgets('si no vol iniciar sessió no obre res', (tester) async {
    final opened = await _pump(
      tester,
      MockEventChatApi(session: _Session(), memberOf: {'e1'}),
    );

    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ara no'));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
  });
}

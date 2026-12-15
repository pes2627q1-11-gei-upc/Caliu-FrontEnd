import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/event_chat_screen.dart';
import 'package:caliu/widgets/event_chat/event_chat_message_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/event_chat_fakes.dart';
import 'support/localized_test_app.dart';

/// Repository where the first loads of earlier messages fail.
class _FlakyOlderApi extends MockEventChatApi {
  _FlakyOlderApi(List<EventChatMessage> history, {this.failures = 1})
    : super(seed: {'e1': history});

  int failures;
  int olderCalls = 0;

  @override
  Future<EventChatPage> fetchMessages(
    String eventId, {
    String? before,
    int limit = eventChatPageSize,
  }) async {
    if (before != null) {
      olderCalls++;
      if (failures > 0) {
        failures--;
        throw const EventChatException(EventChatFailure.network);
      }
    }
    return super.fetchMessages(eventId, before: before, limit: limit);
  }
}

final _list = find.descendant(
  of: find.byKey(const ValueKey('event-chat-list')),
  matching: find.byType(Scrollable),
);
const _retry = ValueKey('event-chat-older-retry');

Future<void> _pump(WidgetTester tester, EventChatApi api) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: EventChatScreen(eventId: 'e1', eventTitle: 'Jazz', api: api),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('en pujar carrega la pàgina anterior', (tester) async {
    final api = _FlakyOlderApi(chatHistory(eventChatPageSize + 5), failures: 0);
    await _pump(tester, api);

    // Only the most recent page has been loaded.
    expect(find.text('Missatge m0', skipOffstage: false), findsNothing);
    expect(api.olderCalls, 0);

    await tester.scrollUntilVisible(
      find.text('Missatge m0'),
      300,
      scrollable: _list,
    );
    await tester.pumpAndSettle();

    expect(api.olderCalls, 1);
    expect(find.text('Missatge m0'), findsOneWidget);
    // There are no more left: neither the indicator nor the retry is shown.
    expect(
      find.byKey(const ValueKey('event-chat-loading-older')),
      findsNothing,
    );
    expect(find.byKey(_retry), findsNothing);
  });

  testWidgets('si falla la pàgina anterior es pot tornar a provar', (
    tester,
  ) async {
    final api = _FlakyOlderApi(chatHistory(eventChatPageSize + 5));
    await _pump(tester, api);

    await tester.scrollUntilVisible(find.byKey(_retry), 300, scrollable: _list);
    await tester.pumpAndSettle();

    // It does not retry by itself: it waits for the user to ask.
    expect(api.olderCalls, 1);
    expect(find.text('Missatge m0', skipOffstage: false), findsNothing);

    await tester.tap(find.byKey(_retry));
    await tester.pumpAndSettle();

    expect(api.olderCalls, 2);
    expect(find.byKey(_retry), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Missatge m0'),
      300,
      scrollable: _list,
    );
    expect(find.text('Missatge m0'), findsOneWidget);
  });

  group('Separador de dia', () {
    Future<String> label(
      WidgetTester tester,
      DateTime day,
      DateTime now,
    ) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: EventChatDaySeparator(day: day, now: now),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.widget<Text>(find.byType(Text)).data!;
    }

    testWidgets('avui, ahir i la data', (tester) async {
      final now = DateTime(2026, 12, 8, 20);
      expect(await label(tester, DateTime(2026, 12, 8, 0, 5), now), 'Avui');
      expect(await label(tester, DateTime(2026, 12, 7, 23, 59), now), 'Ahir');
      expect(
        await label(tester, DateTime(2026, 12, 6, 12), now),
        isNot(anyOf('Avui', 'Ahir')),
      );
    });

    testWidgets('el canvi a l’horari d’estiu no confon «Ahir»', (tester) async {
      // In Europe, 28 March 2027 only has 23 hours: from midnight
      // of the 28th to that of the 29th there are 23 and `difference().inDays`
      // gave 0, so «ahir» appeared as «Avui» (with the phone's zone).
      final now = DateTime(2027, 3, 29, 10);
      expect(await label(tester, DateTime(2027, 3, 28, 10), now), 'Ahir');
      expect(await label(tester, DateTime(2027, 3, 29, 0, 10), now), 'Avui');

      // Nor the winter time day, which has 25.
      final autumn = DateTime(2027, 11, 1, 0, 30);
      expect(await label(tester, DateTime(2027, 10, 31, 1), autumn), 'Ahir');
    });
  });
}

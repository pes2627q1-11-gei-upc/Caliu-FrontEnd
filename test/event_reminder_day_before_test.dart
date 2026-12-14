import 'package:caliu/app_navigator.dart';
import 'package:caliu/data/push_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// #404: el recordatori «Hi aniré» del dia abans obre la fitxa de l'esdeveniment,
// com el del mateix dia.

void main() {
  test('eventReminderId llegeix els dos recordatoris i res més', () {
    expect(
      eventReminderId({'type': eventReminderDayBeforeType, 'eventId': 'e1'}),
      'e1',
    );
    expect(eventReminderId({'type': eventReminderType, 'eventId': 'e2'}), 'e2');
    expect(
      eventReminderId({'type': eventReminderDayBeforeType, 'eventId': ''}),
      isNull,
    );
    expect(eventReminderId({'type': eventReminderDayBeforeType}), isNull);
    expect(eventReminderId({'type': eventChatType, 'eventId': 'e3'}), isNull);
    expect(eventReminderDayBeforeType, 'event_reminder_day_before');
  });

  testWidgets('tocar l’avís del dia abans obre la fitxa', (tester) async {
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: key, home: const Text('inici')),
    );

    openNotification(
      {'type': eventReminderDayBeforeType, 'eventId': 'evt-4'},
      navigatorKey: key,
      builder: (id) => Text('fitxa $id'),
      chatBuilder: (id) => Text('xat $id'),
    );
    await tester.pumpAndSettle();

    expect(find.text('fitxa evt-4'), findsOneWidget);
    expect(find.textContaining('xat'), findsNothing);
    key.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('inici'), findsOneWidget);
  });
}

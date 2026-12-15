import 'package:flutter/material.dart';

import 'data/push_notifications.dart';
import 'event_detail_screen.dart';

/// App navigator, to open screens from outside the widget tree
/// (e.g. when tapping a push notification, task #273).
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Event detail screen. Tests inject a fake one.
typedef EventScreenBuilder = Widget Function(String eventId);

/// The real event detail.
Widget eventDetailScreen(String eventId) => EventDetailScreen(eventId: eventId);

/// The event detail that opens the chat directly (#401). It goes through the
/// same access check as the «Xat» button (session and «Hi aniré»), and back
/// returns to the detail.
Widget eventChatDetailScreen(String eventId) =>
    EventDetailScreen(eventId: eventId, openChat: true);

/// Opens the detail of event [eventId] on top of the current screen.
/// Returns false if no navigator is mounted yet.
bool openEventDetail(
  String eventId, {
  GlobalKey<NavigatorState>? navigatorKey,
  EventScreenBuilder builder = eventDetailScreen,
}) {
  final navigator = (navigatorKey ?? appNavigatorKey).currentState;
  if (navigator == null) return false;
  navigator.push(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: 'event/$eventId'),
      builder: (context) => builder(eventId),
    ),
  );
  return true;
}

/// Handler of the notifications the user taps (H.U #20): reminders
/// (task #273, and the day-before one, #404) and nearby events (#401)
/// open the detail of
/// the event, and new messages, the chat (#401). The rest are ignored.
void openNotification(
  Map<String, String> data, {
  GlobalKey<NavigatorState>? navigatorKey,
  EventScreenBuilder builder = eventDetailScreen,
  EventScreenBuilder chatBuilder = eventChatDetailScreen,
}) {
  final detail = eventReminderId(data) ?? nearbyEventId(data);
  final chat = eventChatId(data);
  if (detail != null) {
    openEventDetail(detail, navigatorKey: navigatorKey, builder: builder);
  } else if (chat != null) {
    openEventDetail(chat, navigatorKey: navigatorKey, builder: chatBuilder);
  }
}

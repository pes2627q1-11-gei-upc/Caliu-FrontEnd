import 'package:flutter/material.dart';

import 'data/push_notifications.dart';
import 'event_detail_screen.dart';

/// Navegador de l'app, per obrir pantalles des de fora de l'arbre de widgets
/// (p. ex., en tocar una notificació push, tasca #273).
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Pantalla de la fitxa d'un esdeveniment. Els tests n'injecten una de falsa.
typedef EventScreenBuilder = Widget Function(String eventId);

/// La fitxa real de l'esdeveniment.
Widget eventDetailScreen(String eventId) => EventDetailScreen(eventId: eventId);

/// Obre la fitxa de l'esdeveniment [eventId] damunt de la pantalla actual.
/// Retorna false si encara no hi ha cap navegador muntat.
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

/// Handler de les notificacions que toca l'usuari (H.U #20, tasca #273): els
/// recordatoris obren la fitxa de l'esdeveniment; la resta s'ignoren.
void openNotification(
  Map<String, String> data, {
  GlobalKey<NavigatorState>? navigatorKey,
  EventScreenBuilder builder = eventDetailScreen,
}) {
  final eventId = eventReminderId(data);
  if (eventId == null) return;
  openEventDetail(eventId, navigatorKey: navigatorKey, builder: builder);
}

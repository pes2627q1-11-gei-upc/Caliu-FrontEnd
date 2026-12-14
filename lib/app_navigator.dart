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

/// La fitxa de l'esdeveniment que obre directament el xat (#401). Passa pel
/// mateix control d'accés que el botó «Xat» (sessió i «Hi aniré»), i enrere
/// torna a la fitxa.
Widget eventChatDetailScreen(String eventId) =>
    EventDetailScreen(eventId: eventId, openChat: true);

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

/// Handler de les notificacions que toca l'usuari (H.U #20): els recordatoris
/// (tasca #273, i el del dia abans, #404) i els esdeveniments propers (#401)
/// obren la fitxa de
/// l'esdeveniment, i els missatges nous, el xat (#401). La resta s'ignoren.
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

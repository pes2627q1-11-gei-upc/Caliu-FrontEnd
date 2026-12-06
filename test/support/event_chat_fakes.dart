import 'package:caliu/data/event_chat_api.dart';

/// Missatge de prova del xat d'un esdeveniment.
EventChatMessage chatMessage(
  String id, {
  String eventId = 'e1',
  String senderId = 'u1',
  String? username = 'anna',
  String? avatarUrl,
  String? text,
  DateTime? at,
  DateTime? deletedAt,
}) => EventChatMessage(
  id: id,
  eventId: eventId,
  sender: EventChatSender(
    id: senderId,
    username: username,
    avatarUrl: avatarUrl,
  ),
  text: deletedAt == null ? (text ?? 'Missatge $id') : null,
  createdAt: at ?? DateTime(2026, 12, 6, 18),
  deletedAt: deletedAt,
);

/// Missatges seguits (un per minut) a partir de [start].
List<EventChatMessage> chatHistory(
  int count, {
  String senderId = 'u1',
  String? username = 'anna',
  DateTime? start,
}) => [
  for (var i = 0; i < count; i++)
    chatMessage(
      'm$i',
      senderId: senderId,
      username: username,
      at: (start ?? DateTime(2026, 12, 6, 18)).add(Duration(minutes: i)),
    ),
];

import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import 'data/event_chat_api.dart';
import 'theme/caliu_colors.dart';

/// Sala de xat d'un esdeveniment (H.U #63, tasca #255).
///
/// Només s'hi arriba des del botó «Xat» de la fitxa (tasca #254), que ja ha
/// comprovat que l'usuari és membre de la sala.
class EventChatScreen extends StatelessWidget {
  const EventChatScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
    this.room,
  });

  final String eventId;

  /// Títol de l'esdeveniment (pot ser un codi `i18n.`).
  final String eventTitle;

  /// Sala retornada per `GET /events/{id}/chat`, si ja s'ha consultat.
  final EventChatRoom? room;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: EventChatAppBar(eventTitle: eventTitle, room: room),
      body: const Column(children: [Expanded(child: EventChatEmptyState())]),
    );
  }
}

/// Barra superior: títol de l'esdeveniment i participants de la sala.
class EventChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const EventChatAppBar({super.key, required this.eventTitle, this.room});

  final String eventTitle;
  final EventChatRoom? room;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final room = this.room;
    return AppBar(
      backgroundColor: CaliuColors.maroonDeep,
      foregroundColor: Colors.white,
      toolbarHeight: kToolbarHeight + 8,
      titleSpacing: 0,
      title: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: CaliuColors.red,
            foregroundColor: Colors.white,
            child: Icon(Icons.forum_outlined, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  localizeMessage(strings, eventTitle),
                  key: const ValueKey('event-chat-title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  room == null
                      ? strings.eventChatTitle
                      : strings.eventChatMembers(room.memberCount),
                  key: const ValueKey('event-chat-subtitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Estat buit: la sala encara no té cap missatge.
class EventChatEmptyState extends StatelessWidget {
  const EventChatEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Center(
      key: const ValueKey('event-chat-empty'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: CaliuColors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.forum_outlined,
                size: 40,
                color: CaliuColors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              strings.eventChatEmptyTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: CaliuColors.maroonDeep,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              strings.eventChatEmptyBody,
              textAlign: TextAlign.center,
              style: const TextStyle(color: CaliuColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

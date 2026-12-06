import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import 'data/event_chat_api.dart';
import 'data/event_chat_controller.dart';
import 'theme/caliu_colors.dart';
import 'widgets/event_chat/event_chat_message_tile.dart';

/// Sala de xat d'un esdeveniment (H.U #63 i #64, tasques #255 i #261).
///
/// Només s'hi arriba des del botó «Xat» de la fitxa (tasca #254), que ja ha
/// comprovat que l'usuari és membre de la sala.
class EventChatScreen extends StatefulWidget {
  const EventChatScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
    this.room,
    this.api,
    this.controller,
    this.now,
  });

  final String eventId;

  /// Títol de l'esdeveniment (pot ser un codi `i18n.`).
  final String eventTitle;

  /// Sala retornada per `GET /events/{id}/chat`, si ja s'ha consultat.
  final EventChatRoom? room;

  /// Per defecte, [createEventChatApi].
  final EventChatApi? api;

  /// Per als tests; si es passa, la pantalla no el descarta.
  final EventChatController? controller;

  /// Per als tests (separadors «Avui» / «Ahir»).
  final DateTime? now;

  @override
  State<EventChatScreen> createState() => _EventChatScreenState();
}

class _EventChatScreenState extends State<EventChatScreen> {
  late final EventChatController _chat =
      widget.controller ??
      EventChatController(
        eventId: widget.eventId,
        api: widget.api ?? createEventChatApi(),
        room: widget.room,
      );

  @override
  void initState() {
    super.initState();
    _chat.load();
  }

  @override
  void dispose() {
    if (widget.controller == null) _chat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _chat,
      builder: (context, _) => Scaffold(
        backgroundColor: CaliuColors.beige,
        appBar: EventChatAppBar(
          eventTitle: widget.eventTitle,
          room: _chat.room ?? widget.room,
        ),
        body: Column(children: [Expanded(child: _body())]),
      ),
    );
  }

  Widget _body() {
    final messages = _chat.messages;
    if (messages.isEmpty) {
      if (_chat.isLoading || (!_chat.isLoaded && _chat.error == null)) {
        return const Center(
          child: CircularProgressIndicator(color: CaliuColors.red),
        );
      }
      final error = _chat.error;
      if (error != null) {
        return EventChatErrorState(message: error.message, onRetry: _chat.load);
      }
      return const EventChatEmptyState();
    }
    return EventChatMessageList(chat: _chat, now: widget.now);
  }
}

/// Llista de missatges, del més nou (a baix) al més antic. En pujar fins a
/// dalt es carreguen els anteriors.
class EventChatMessageList extends StatelessWidget {
  const EventChatMessageList({super.key, required this.chat, this.now});

  final EventChatController chat;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final rows = buildEventChatRows(chat.messages).reversed.toList();
    final showOlder = chat.hasOlder || chat.isLoadingOlder;
    return ListView.builder(
      key: const ValueKey('event-chat-list'),
      // El més nou a baix i, en obrir, ja es veu el final de la conversa.
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      itemCount: rows.length + (showOlder ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == rows.length) {
          if (chat.olderFailed) {
            return Center(
              key: const ValueKey('event-chat-older-retry'),
              child: TextButton.icon(
                onPressed: chat.loadOlder,
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(AppLocalizations.of(context).eventChatRetry),
                style: TextButton.styleFrom(foregroundColor: CaliuColors.red),
              ),
            );
          }
          // La fila de dalt de tot només es construeix quan s'hi acosta:
          // llavors es demanen els missatges anteriors.
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => chat.loadOlder(),
          );
          return const Padding(
            key: ValueKey('event-chat-loading-older'),
            padding: EdgeInsets.all(12),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: CaliuColors.red,
                ),
              ),
            ),
          );
        }
        return switch (rows[index]) {
          EventChatDayRow(:final day) => EventChatDaySeparator(
            day: day,
            now: now,
          ),
          EventChatMessageRow(
            :final message,
            :final showAuthor,
            :final showAvatar,
          ) =>
            EventChatMessageTile(
              key: ValueKey('event-chat-message-${message.id}'),
              message: message,
              isMine: chat.isMine(message),
              showAuthor: showAuthor,
              showAvatar: showAvatar,
            ),
        };
      },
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

/// No s'ha pogut carregar l'historial.
class EventChatErrorState extends StatelessWidget {
  const EventChatErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  /// Codi del missatge (`i18n.`).
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Center(
      key: const ValueKey('event-chat-error'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 40, color: CaliuColors.maroon),
            const SizedBox(height: 12),
            Text(
              localizeMessage(strings, message),
              textAlign: TextAlign.center,
              style: const TextStyle(color: CaliuColors.maroonDeep),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
              child: Text(strings.eventChatRetry),
            ),
          ],
        ),
      ),
    );
  }
}

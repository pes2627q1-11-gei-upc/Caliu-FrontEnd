import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/event_chat_api.dart';
import '../../data/event_chat_controller.dart';
import '../../data/gif_api.dart';
import '../../theme/caliu_colors.dart';
import '../user_avatar.dart';

/// Estat d'enviament d'un missatge propi (tasca #260).
enum EventChatSendState { sent, sending, failed }

/// Mida de la foto de perfil al costat dels missatges dels altres.
const eventChatAvatarRadius = 16.0;

/// Un missatge de la sala (tasca #261): foto de perfil i nom de l'autor,
/// bombolla amb el text i hora d'enviament.
///
/// Els missatges seguits d'una mateixa persona s'agrupen: el nom només surt
/// al primer i la foto, a l'últim (com als xats de missatgeria).
class EventChatMessageTile extends StatelessWidget {
  const EventChatMessageTile({
    super.key,
    required this.message,
    required this.isMine,
    this.showAuthor = true,
    this.showAvatar = true,
    this.sendState = EventChatSendState.sent,
    this.onRetry,
    this.onLongPress,
  });

  final EventChatMessage message;

  /// L'ha escrit l'usuari amb sessió: va a la dreta i sense foto.
  final bool isMine;

  /// Mostrar el nom de l'autor (primer missatge del grup).
  final bool showAuthor;

  /// Mostrar la foto de l'autor (últim missatge del grup).
  final bool showAvatar;

  /// Els missatges propis pendents es veuen atenuats i, si fallen, amb
  /// l'opció de tornar-los a enviar.
  final EventChatSendState sendState;
  final VoidCallback? onRetry;

  /// Opcions del missatge (esborrar-lo, tasca #268). Només per als propis.
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final time = DateFormat.Hm(strings.localeName).format(message.createdAt);
    final username = message.sender.username;
    final authorName = username ?? strings.eventChatDeletedUser;

    final failed = sendState == EventChatSendState.failed;
    final bubble = message.isDeleted
        ? _RemovedBubble(messageId: message.id, isMine: isMine)
        : isGifMessage(message.text)
        ? EventChatGifBubble(
            key: ValueKey('event-chat-gif-${message.id}'),
            url: message.text!.trim(),
            isMine: isMine,
            failed: failed,
          )
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isMine ? CaliuColors.maroon : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isMine ? 18 : 4),
                bottomRight: Radius.circular(isMine ? 4 : 18),
              ),
              border: failed
                  ? Border.all(color: CaliuColors.red, width: 1.5)
                  : isMine
                  ? null
                  : Border.all(
                      color: CaliuColors.maroon.withValues(alpha: 0.1),
                    ),
            ),
            child: Text(
              message.text ?? '',
              style: TextStyle(
                color: isMine ? Colors.white : CaliuColors.maroonDeep,
                fontSize: 15,
                height: 1.35,
              ),
            ),
          );

    final content = Column(
      crossAxisAlignment: isMine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (!isMine && showAuthor)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 3),
            child: Text(
              authorName,
              key: ValueKey('event-chat-author-${message.id}'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                fontStyle: username == null ? FontStyle.italic : null,
                color: CaliuColors.maroon,
              ),
            ),
          ),
        Opacity(
          opacity: sendState == EventChatSendState.sending ? 0.6 : 1,
          child: onLongPress == null
              ? bubble
              : Semantics(
                  onLongPressHint: strings.eventChatMessageOptions,
                  child: GestureDetector(
                    key: ValueKey('event-chat-bubble-${message.id}'),
                    onLongPress: onLongPress,
                    child: bubble,
                  ),
                ),
        ),
        switch (sendState) {
          EventChatSendState.sent => Padding(
            padding: const EdgeInsets.only(top: 3, left: 4, right: 4),
            child: Text(
              time,
              key: ValueKey('event-chat-time-${message.id}'),
              semanticsLabel: strings.eventChatSentAt(time),
              style: const TextStyle(
                fontSize: 11,
                color: CaliuColors.textMuted,
              ),
            ),
          ),
          EventChatSendState.sending => Padding(
            padding: const EdgeInsets.only(top: 3, left: 4, right: 4),
            child: Text(
              strings.eventChatSending,
              key: ValueKey('event-chat-sending-${message.id}'),
              style: const TextStyle(
                fontSize: 11,
                color: CaliuColors.textMuted,
              ),
            ),
          ),
          EventChatSendState.failed => TextButton.icon(
            key: ValueKey('event-chat-retry-${message.id}'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 16),
            label: Text(strings.eventChatNotSent),
            style: TextButton.styleFrom(
              foregroundColor: CaliuColors.red,
              visualDensity: VisualDensity.compact,
            ),
          ),
        },
      ],
    );

    final maxWidth = MediaQuery.sizeOf(context).width * 0.75;
    return Padding(
      padding: EdgeInsets.only(top: showAuthor ? 8 : 2, bottom: 2),
      child: Row(
        mainAxisAlignment: isMine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMine) ...[
            // La foto queda a l'altura de l'hora, sota la bombolla.
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: showAvatar
                  ? UserAvatar(
                      key: ValueKey('event-chat-avatar-${message.id}'),
                      username: username ?? '',
                      avatarUrl: message.sender.avatarUrl,
                      radius: eventChatAvatarRadius,
                      openProfileOnTap: username != null,
                    )
                  : const SizedBox(width: eventChatAvatarRadius * 2),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: content,
            ),
          ),
        ],
      ),
    );
  }
}

/// Mida màxima d'un GIF dins del xat.
const eventChatGifMaxWidth = 220.0;
const eventChatGifMaxHeight = 260.0;

/// Missatge que és un GIF de KLIPY (vegeu [isGifMessage]): es mostra la
/// imatge en lloc de l'URL, amb les mateixes cantonades que la bombolla.
class EventChatGifBubble extends StatelessWidget {
  const EventChatGifBubble({
    super.key,
    required this.url,
    required this.isMine,
    this.failed = false,
  });

  final String url;
  final bool isMine;

  /// No s'ha pogut enviar: vora vermella, com la resta de bombolles.
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isMine ? 18 : 4),
      bottomRight: Radius.circular(isMine ? 4 : 18),
    );
    final strings = AppLocalizations.of(context);
    return Semantics(
      image: true,
      label: strings.eventChatGifLabel,
      child: Container(
        foregroundDecoration: failed
            ? BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: CaliuColors.red, width: 1.5),
              )
            : null,
        child: ClipRRect(
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: eventChatGifMaxWidth,
              maxHeight: eventChatGifMaxHeight,
            ),
            child: Image.network(
              url,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const _GifPlaceholder(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: CaliuColors.red,
                        ),
                      ),
                    ),
              errorBuilder: (context, error, stackTrace) => _GifPlaceholder(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.broken_image_outlined,
                      color: CaliuColors.textMuted,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.eventChatGifUnavailable,
                      style: const TextStyle(
                        fontSize: 12,
                        color: CaliuColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Espai del GIF mentre es carrega o si no es pot carregar.
class _GifPlaceholder extends StatelessWidget {
  const _GifPlaceholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 150,
      color: CaliuColors.maroon.withValues(alpha: 0.08),
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// Bombolla d'un missatge esborrat (tasca #269).
class _RemovedBubble extends StatelessWidget {
  const _RemovedBubble({required this.messageId, required this.isMine});

  final String messageId;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('event-chat-removed-$messageId'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isMine ? 18 : 4),
          bottomRight: Radius.circular(isMine ? 4 : 18),
        ),
        border: Border.all(color: CaliuColors.textMuted.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.block, size: 16, color: CaliuColors.textMuted),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              AppLocalizations.of(context).eventChatMessageRemoved,
              style: const TextStyle(
                color: CaliuColors.textMuted,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Separador de dia entre missatges: «Avui», «Ahir» o la data.
class EventChatDaySeparator extends StatelessWidget {
  const EventChatDaySeparator({super.key, required this.day, this.now});

  final DateTime day;

  /// Per als tests; per defecte, l'hora actual.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    // Es comparen dates de calendari i no hores: amb el canvi d'horari
    // d'estiu, d'avui a ahir hi ha 23 o 25 hores i `inDays` s'equivoca.
    final today = DateUtils.dateOnly(now ?? DateTime.now());
    final yesterday = DateUtils.addDaysToDate(today, -1);
    final String label;
    if (DateUtils.isSameDay(day, today)) {
      label = strings.eventChatToday;
    } else if (DateUtils.isSameDay(day, yesterday)) {
      label = strings.eventChatYesterday;
    } else {
      label = DateFormat.yMMMMd(strings.localeName).format(day);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: CaliuColors.maroon.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: CaliuColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Fila de la llista: un separador de dia o un missatge amb l'agrupació.
sealed class EventChatRow {
  const EventChatRow();
}

class EventChatDayRow extends EventChatRow {
  const EventChatDayRow(this.day);

  final DateTime day;
}

class EventChatMessageRow extends EventChatRow {
  const EventChatMessageRow(
    this.message, {
    required this.showAuthor,
    required this.showAvatar,
    this.pending,
  });

  final EventChatMessage message;
  final bool showAuthor;
  final bool showAvatar;

  /// Si és un missatge propi encara no confirmat (tasca #260).
  final EventChatPending? pending;
}

/// Els missatges d'una mateixa persona separats menys d'això s'agrupen.
const _groupGap = Duration(minutes: 5);

/// Files de la llista en ordre cronològic, amb separadors de dia i
/// agrupació dels missatges seguits d'una mateixa persona. Els pendents
/// d'enviar ([pending]) van al final, com a missatges de [myId].
List<EventChatRow> buildEventChatRows(
  List<EventChatMessage> messages, {
  List<EventChatPending> pending = const [],
  String? myId,
}) {
  final pendingById = <String, EventChatPending>{
    for (final p in pending) p.localId: p,
  };
  final all = [
    ...messages,
    for (final p in pending)
      EventChatMessage(
        id: p.localId,
        eventId: messages.isEmpty ? '' : messages.first.eventId,
        sender: EventChatSender(id: myId ?? ''),
        text: p.text,
        createdAt: p.createdAt,
      ),
  ];

  bool sameGroup(EventChatMessage a, EventChatMessage b) =>
      a.sender.id == b.sender.id &&
      DateUtils.isSameDay(a.createdAt, b.createdAt) &&
      b.createdAt.difference(a.createdAt).abs() < _groupGap;

  final rows = <EventChatRow>[];
  for (var i = 0; i < all.length; i++) {
    final message = all[i];
    final previous = i > 0 ? all[i - 1] : null;
    final next = i + 1 < all.length ? all[i + 1] : null;
    if (previous == null ||
        !DateUtils.isSameDay(previous.createdAt, message.createdAt)) {
      rows.add(EventChatDayRow(message.createdAt));
    }
    rows.add(
      EventChatMessageRow(
        message,
        showAuthor: previous == null || !sameGroup(previous, message),
        showAvatar: next == null || !sameGroup(message, next),
        pending: pendingById[message.id],
      ),
    );
  }
  return rows;
}

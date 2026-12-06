import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/event_chat_api.dart';
import '../../theme/caliu_colors.dart';
import '../user_avatar.dart';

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
  });

  final EventChatMessage message;

  /// L'ha escrit l'usuari amb sessió: va a la dreta i sense foto.
  final bool isMine;

  /// Mostrar el nom de l'autor (primer missatge del grup).
  final bool showAuthor;

  /// Mostrar la foto de l'autor (últim missatge del grup).
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final time = DateFormat.Hm(strings.localeName).format(message.createdAt);
    final username = message.sender.username;
    final authorName = username ?? strings.eventChatDeletedUser;

    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMine ? CaliuColors.maroon : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isMine ? 18 : 4),
          bottomRight: Radius.circular(isMine ? 4 : 18),
        ),
        border: isMine
            ? null
            : Border.all(color: CaliuColors.maroon.withValues(alpha: 0.1)),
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
        bubble,
        Padding(
          padding: const EdgeInsets.only(top: 3, left: 4, right: 4),
          child: Text(
            time,
            key: ValueKey('event-chat-time-${message.id}'),
            semanticsLabel: strings.eventChatSentAt(time),
            style: const TextStyle(fontSize: 11, color: CaliuColors.textMuted),
          ),
        ),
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

/// Separador de dia entre missatges: «Avui», «Ahir» o la data.
class EventChatDaySeparator extends StatelessWidget {
  const EventChatDaySeparator({super.key, required this.day, this.now});

  final DateTime day;

  /// Per als tests; per defecte, l'hora actual.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final today = DateUtils.dateOnly(now ?? DateTime.now());
    final date = DateUtils.dateOnly(day);
    final difference = today.difference(date).inDays;
    final label = switch (difference) {
      0 => strings.eventChatToday,
      1 => strings.eventChatYesterday,
      _ => DateFormat.yMMMMd(strings.localeName).format(date),
    };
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
  });

  final EventChatMessage message;
  final bool showAuthor;
  final bool showAvatar;
}

/// Els missatges d'una mateixa persona separats menys d'això s'agrupen.
const _groupGap = Duration(minutes: 5);

/// Files de la llista en ordre cronològic, amb separadors de dia i
/// agrupació dels missatges seguits d'una mateixa persona.
List<EventChatRow> buildEventChatRows(List<EventChatMessage> messages) {
  bool sameGroup(EventChatMessage a, EventChatMessage b) =>
      a.sender.id == b.sender.id &&
      DateUtils.isSameDay(a.createdAt, b.createdAt) &&
      b.createdAt.difference(a.createdAt).abs() < _groupGap;

  final rows = <EventChatRow>[];
  for (var i = 0; i < messages.length; i++) {
    final message = messages[i];
    final previous = i > 0 ? messages[i - 1] : null;
    final next = i + 1 < messages.length ? messages[i + 1] : null;
    if (previous == null ||
        !DateUtils.isSameDay(previous.createdAt, message.createdAt)) {
      rows.add(EventChatDayRow(message.createdAt));
    }
    rows.add(
      EventChatMessageRow(
        message,
        showAuthor: previous == null || !sameGroup(previous, message),
        showAvatar: next == null || !sameGroup(message, next),
      ),
    );
  }
  return rows;
}

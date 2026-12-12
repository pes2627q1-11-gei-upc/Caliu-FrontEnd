import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../data/chat_message.dart';
import '../../data/event.dart';
import '../../theme/caliu_colors.dart';
import 'chat_event_card.dart';
import 'chat_filters_row.dart';
import 'chat_itinerary_card.dart';
import 'chat_markdown.dart';

/// Bombolla d'un missatge. Les respostes de l'assistent es mostren amb
/// format Markdown (issue #385) i poden portar a sota els filtres
/// interpretats (tasca #138), un itinerari (tasca #141) i targetes
/// d'esdeveniment (tasca #134). Els missatges de l'usuari són text pla.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.onOpenEvent,
    this.onRetry,
    this.onOpenRoute,
    this.onOpenLink,
    this.now,
  });

  final ChatMessage message;
  final ValueChanged<Event> onOpenEvent;
  final VoidCallback? onRetry;

  /// Com obrir la ruta d'un itinerari. Per defecte, Google Maps.
  final Future<void> Function(Uri uri)? onOpenRoute;

  /// Com obrir un enllaç de la resposta. Per defecte, fora de l'app.
  final Future<void> Function(Uri uri)? onOpenLink;
  final DateTime? now;

  /// Amb itinerari, el widget ja mostra els passos: de la resposta només
  /// es mostra la introducció (la primera línia).
  String get _text {
    if (message.plan == null) return message.text;
    final intro = message.text.split('\n').first.trim();
    return intro.isEmpty ? message.text : intro;
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isUser ? CaliuColors.maroon : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isUser ? 18 : 4),
          bottomRight: Radius.circular(isUser ? 4 : 18),
        ),
        border: message.failed
            ? Border.all(color: CaliuColors.red, width: 1.5)
            : isUser
            ? null
            : Border.all(color: CaliuColors.maroon.withValues(alpha: 0.1)),
      ),
      child: isUser
          ? SelectableText(
              _text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.35,
              ),
            )
          : ChatMarkdown(
              _text,
              key: ValueKey('chat-markdown-${message.id}'),
              onOpenLink: onOpenLink,
            ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.8,
            ),
            child: bubble,
          ),
          if (message.failed)
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 16),
              label: Text(AppLocalizations.of(context).chatNotSent),
              style: TextButton.styleFrom(foregroundColor: CaliuColors.red),
            ),
          // Resposta alternativa (tasca #144): l'assistent no ha pogut
          // respondre del tot. El botó només surt a l'última resposta.
          if (message.isFallback && !isUser)
            _FallbackNotice(
              key: ValueKey('chat-fallback-${message.id}'),
              onRetry: onRetry,
            ),
          if (message.filters case final filters? when !isUser)
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 24),
              child: ChatFiltersRow(
                key: ValueKey('chat-filters-${message.id}'),
                filters: filters,
                now: now,
              ),
            ),
          if (message.plan case final plan? when !isUser)
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 24),
              child: ChatItineraryCard(
                key: ValueKey('chat-plan-${message.id}'),
                plan: plan,
                now: now,
                onOpenRoute: onOpenRoute,
                onOpenStep: (step) => onOpenEvent(step.toEvent()),
              ),
            ),
          for (final event in message.events)
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 24),
              child: ChatEventCard(
                key: ValueKey('chat-event-${message.id}-${event.id}'),
                event: event,
                now: now,
                onTap: () => onOpenEvent(event),
              ),
            ),
        ],
      ),
    );
  }
}

class _FallbackNotice extends StatelessWidget {
  const _FallbackNotice({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, right: 24),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          const Icon(
            Icons.info_outline,
            size: 16,
            color: CaliuColors.textMuted,
          ),
          Text(
            AppLocalizations.of(context).chatIncompleteReply,
            style: const TextStyle(color: CaliuColors.textMuted, fontSize: 13),
          ),
          if (onRetry != null)
            TextButton.icon(
              key: const ValueKey('chat-fallback-retry'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 16),
              label: Text(AppLocalizations.of(context).chatRetry),
              style: TextButton.styleFrom(foregroundColor: CaliuColors.red),
            ),
        ],
      ),
    );
  }
}

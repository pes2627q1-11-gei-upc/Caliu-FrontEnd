import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/event_label_texts.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';
import 'package:flutter/material.dart';

import '../data/event.dart';
import '../theme/caliu_colors.dart';
import 'caliu_chip.dart';
import 'finished_badge.dart';

/// Card subtitle in the search and recommendations lists: municipality,
/// distance (if any) and first category.
String eventListSubtitle(Event event, {AppLocalizations? strings}) {
  strings ??= defaultAppLocalizations;
  final parts = <String>[
    if (event.municipality != null && event.municipality!.isNotEmpty)
      event.municipality!,
    if (event.distanceMeters != null)
      localizedDistance(event.distanceMeters!, strings),
    if (event.categories.isNotEmpty)
      eventLabel(event.categories.first, strings),
  ];
  return parts.join(' · ');
}

/// Event card for lists (search, favorites…).
class EventListTile extends StatelessWidget {
  const EventListTile({
    super.key,
    required this.event,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    this.finished = false,
    this.muted,
    this.onLongPress,
    this.selected = false,
  });

  final Event event;
  final String subtitle;
  final VoidCallback onTap;

  /// Widget on the right (e.g. the favorites heart).
  final Widget? trailing;

  /// Shows the «Finalitzat» label (task #288).
  final bool finished;

  /// Dims the card (grayscale thumbnail, dimmed background and title). By
  /// default, the same as [finished]. The history disables it because it only
  /// shows past events and there is no need to highlight any.
  final bool? muted;

  /// Long press: in favorites, enters selection mode (#345).
  final VoidCallback? onLongPress;

  /// Marks the card as selected (highlighted border and background).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final labels = eventLabels([
      ...event.categories,
      ...event.tags,
    ], AppLocalizations.of(context)).take(3);
    final dim = muted ?? finished;
    Widget thumbnail = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 64,
        height: 64,
        child: event.imageUrl != null
            ? Image.network(
                event.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const _ThumbPlaceholder(),
              )
            : const _ThumbPlaceholder(),
      ),
    );
    if (dim) {
      thumbnail = Opacity(
        opacity: 0.7,
        child: ColorFiltered(colorFilter: finishedGreyscale, child: thumbnail),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected
            ? CaliuColors.red.withValues(alpha: 0.06)
            : dim
            ? CaliuColors.beigeCard
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected
              ? CaliuColors.red
              : CaliuColors.maroon.withValues(alpha: 0.14),
          width: selected ? 2 : 1,
        ),
        boxShadow: [
          if (!dim)
            BoxShadow(
              color: CaliuColors.maroonDeep.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: Offset.zero,
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                thumbnail,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizeMessage(
                          AppLocalizations.of(context),
                          event.title,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: dim
                              ? CaliuColors.textMuted
                              : CaliuColors.maroonDeep,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: CaliuColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      if (finished || labels.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (finished) const FinishedBadge(),
                              ...labels.map((label) => CaliuChip(label: label)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThumbPlaceholder extends StatelessWidget {
  const _ThumbPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: CaliuColors.maroon,
      child: Icon(Icons.event, color: Colors.white54),
    );
  }
}

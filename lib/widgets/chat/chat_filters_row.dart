import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../data/chat_filters.dart';
import '../../theme/caliu_colors.dart';

/// Filters the assistant understood from the message, under the answer
/// (H.U #12, task #138). This way the user sees whether it interpreted it well.
class ChatFiltersRow extends StatelessWidget {
  const ChatFiltersRow({super.key, required this.filters, this.now});

  final ChatFilters filters;

  /// For tests; by default, `DateTime.now()`.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final labels = filters.labels(
      now ?? DateTime.now(),
      strings: AppLocalizations.of(context),
    );
    if (labels.isEmpty) return const SizedBox.shrink();
    return Semantics(
      label: AppLocalizations.of(context)
          .chatInterpretedFilters(labels.join(', ')),
      child: ExcludeSemantics(
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.tune, size: 14, color: CaliuColors.textMuted),
                const SizedBox(width: 4),
                Text(
                  AppLocalizations.of(context).chatUnderstood,
                  style: const TextStyle(
                    color: CaliuColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            for (final label in labels)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: CaliuColors.filterBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: CaliuColors.filterBorder),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: CaliuColors.filterAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';

/// «Finalitzat» label for events that have already ended (task #288,
/// H.U #55). It is shown in favorites, activity, history and the
/// detail.
class FinishedBadge extends StatelessWidget {
  const FinishedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('finished-badge'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: CaliuColors.textMuted.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: CaliuColors.textMuted.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.event_busy, size: 14, color: CaliuColors.textMuted),
          const SizedBox(width: 4),
          Text(
            AppLocalizations.of(context).eventFinished,
            style: const TextStyle(
              color: CaliuColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Color matrix that turns an image to grayscale, to dim the
/// thumbnails of finished events.
const finishedGreyscale = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0, //
]);

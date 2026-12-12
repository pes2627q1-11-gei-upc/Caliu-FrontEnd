import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';

/// Etiqueta «Finalitzat» per als esdeveniments que ja han acabat (tasca #288,
/// H.U #55). Es mostra als preferits, a l'activitat, a l'historial i a la
/// fitxa.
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

/// Matriu de color que passa una imatge a escala de grisos, per apagar les
/// miniatures dels esdeveniments finalitzats.
const finishedGreyscale = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0, //
]);

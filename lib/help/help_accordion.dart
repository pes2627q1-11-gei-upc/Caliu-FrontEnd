import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';

/// Fila desplegable de les preguntes freqüents. Qui la fa servir
/// decideix quina està oberta, així només n'hi ha una alhora.
class HelpAccordionItem extends StatelessWidget {
  const HelpAccordionItem({
    super.key,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final bool expanded;
  final VoidCallback onToggle;

  /// Contingut que es mostra quan la fila està oberta.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: CaliuColors.filterBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: expanded,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: CaliuColors.maroonDeep,
                        ),
                      ),
                    ),
                    Icon(
                      expanded ? Icons.expand_less : Icons.expand_more,
                      color: CaliuColors.maroon,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded)
            Padding(padding: const EdgeInsets.only(bottom: 16), child: child),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/event.dart';
import 'event_preview_card.dart';

/// Animated preview of the selected marker on the map (H.U #44).
///
/// It also handles the back button: if there is an open card, the first "back"
/// closes it instead of leaving if [active] and [closeOnBack] are true.
class MapEventPreview extends StatelessWidget {
  const MapEventPreview({
    super.key,
    required this.selected,
    required this.onOpen,
    required this.onClose,
    this.active = true,
    this.closeOnBack = true,
    this.now,
  });

  final Event? selected;
  final ValueChanged<Event> onOpen;
  final VoidCallback onClose;
  final bool active;
  final bool closeOnBack;

  /// For tests; by default, `DateTime.now()`.
  final DateTime? now;

  static const animationDuration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final event = selected;
    final interceptBack = event != null && active && closeOnBack;
    return PopScope(
      canPop: !interceptBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && interceptBack) onClose();
      },
      child: AnimatedSwitcher(
        duration: animationDuration,
        transitionBuilder: (child, animation) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
        child: event == null
            ? const SizedBox.shrink(key: ValueKey('none'))
            : EventPreviewCard(
                key: ValueKey(event.id),
                event: event,
                // Each card captures its event: while it disappears,
                // `selected` is already null but the card can still be tapped.
                onOpen: () => onOpen(event),
                onClose: onClose,
                now: now,
              ),
      ),
    );
  }
}

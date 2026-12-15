import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../data/event.dart';
import '../data/favorite_alerts_controller.dart';
import '../data/favorites_api.dart';
import '../data/favorites_controller.dart';
import '../theme/caliu_colors.dart';

/// Bell to mute or enable the alerts of a saved event
/// (task #171, H.U #52). It is only shown if the event is in the
/// favorites; muting it does not remove it from the favorites.
class AlertsToggleButton extends StatelessWidget {
  const AlertsToggleButton({
    super.key,
    required this.event,
    this.alerts,
    this.favorites,
    this.color = CaliuColors.textMuted,
    this.activeColor = CaliuColors.maroon,
    this.size = 24,
  });

  final Event event;

  /// By default, [FavoriteAlertsController.shared].
  final FavoriteAlertsController? alerts;

  /// By default, [FavoritesController.shared].
  final FavoritesController? favorites;

  /// Color of the muted bell.
  final Color color;

  /// Color of the bell with active alerts.
  final Color activeColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final alerts = this.alerts ?? FavoriteAlertsController.shared;
    final favorites = this.favorites ?? FavoritesController.shared;
    return ListenableBuilder(
      listenable: Listenable.merge([alerts, favorites]),
      builder: (context, _) {
        if (!favorites.isFavorite(event.id)) return const SizedBox.shrink();
        final enabled = alerts.alertsEnabled(event.id);
        return IconButton(
          tooltip: enabled
              ? AppLocalizations.of(context).alertsMute
              : AppLocalizations.of(context).alertsEnable,
          iconSize: size,
          onPressed: () => _toggle(context, alerts),
          icon: Icon(
            enabled
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
            color: enabled ? activeColor : color,
          ),
        );
      },
    );
  }

  Future<void> _toggle(
    BuildContext context,
    FavoriteAlertsController alerts,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final strings = AppLocalizations.of(context);
    final willEnable = !alerts.alertsEnabled(event.id);
    try {
      final pending = alerts.toggle(event.id);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              willEnable
                  ? strings.alertsEnabledFor(
                      localizeMessage(
                        AppLocalizations.of(context),
                        event.title,
                      ),
                    )
                  : strings.alertsMutedFor(
                      localizeMessage(
                        AppLocalizations.of(context),
                        event.title,
                      ),
                    ),
            ),
          ),
        );
      await pending;
    } on FavoritesApiException catch (e) {
      _showError(messenger, strings, e.message);
    } catch (_) {
      _showError(messenger, strings, 'i18n.alertsUpdateError');
    }
  }

  /// The error replaces the optimistic notice instead of staying in the queue.
  void _showError(
    ScaffoldMessengerState? messenger,
    AppLocalizations strings,
    String message,
  ) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(localizeMessage(strings, message))),
      );
  }
}

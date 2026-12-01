import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../data/event.dart';
import '../data/favorite_alerts_controller.dart';
import '../data/favorites_api.dart';
import '../data/favorites_controller.dart';
import '../theme/caliu_colors.dart';

/// Campana per silenciar o activar les alertes d'un esdeveniment guardat
/// (tasca #171, H.U #52). Només es mostra si l'esdeveniment és als
/// preferits; silenciar-lo no el treu dels preferits.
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

  /// Per defecte, [FavoriteAlertsController.shared].
  final FavoriteAlertsController? alerts;

  /// Per defecte, [FavoritesController.shared].
  final FavoritesController? favorites;

  /// Color de la campana silenciada.
  final Color color;

  /// Color de la campana amb les alertes actives.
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

  /// L'error substitueix l'avís optimista en lloc de quedar a la cua.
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

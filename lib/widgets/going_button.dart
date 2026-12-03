import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import '../data/event.dart';
import '../data/going_api.dart';
import '../data/going_controller.dart';
import '../data/user_data_sync.dart';
import '../login_screen.dart';
import '../theme/caliu_colors.dart';
import 'login_prompt.dart';

/// Missatge de la pantalla de login quan s'hi arriba des de «Hi aniré».
const goingLoginNotice = 'i18n.goingLoginNotice';

/// Error genèric en marcar o desmarcar.
const _updateError = 'i18n.goingUpdateError';

/// Botó «Hi aniré» de la fitxa (H.U #17, tasca #242).
///
/// Canvia a l'instant (estat optimista) a «Hi aniràs» i, si la petició
/// falla, torna a l'estat anterior i ho explica amb un SnackBar. Sense
/// sessió, demana iniciar-la i, si l'usuari ho fa, el marca.
/// No es mostra si l'esdeveniment ja ha acabat.
class GoingButton extends StatelessWidget {
  const GoingButton({
    super.key,
    required this.event,
    this.controller,
    this.loginBuilder,
    this.now,
  });

  final Event event;

  /// Per defecte, [GoingController.shared].
  final GoingController? controller;

  /// Per als tests; per defecte, la pantalla de login de l'app.
  final WidgetBuilder? loginBuilder;

  /// Per als tests; per defecte, l'hora actual.
  final DateTime? now;

  /// L'esdeveniment ja ha acabat: no té sentit dir que hi aniràs.
  bool get _hasEnded {
    final end = (event.endDate ?? event.startDate)?.toLocal();
    if (end == null) return false;
    final current = now ?? DateTime.now();
    // Sense hora (00:00), l'esdeveniment dura tot el dia.
    final endsAt = end.hour == 0 && end.minute == 0
        ? DateTime(end.year, end.month, end.day + 1)
        : end;
    return !endsAt.isAfter(current);
  }

  @override
  Widget build(BuildContext context) {
    if (_hasEnded) return const SizedBox.shrink();
    final going = controller ?? GoingController.shared;
    return ListenableBuilder(
      listenable: going,
      builder: (context, _) {
        final active = going.isGoing(event.id);
        final icon = AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            active ? Icons.check_circle : Icons.event_available_outlined,
            key: ValueKey(active),
          ),
        );
        final strings = AppLocalizations.of(context);
        final label = Text(
          active ? strings.goingButtonActive : strings.goingButtonInactive,
        );
        void onPressed() => _onPressed(context, going);
        const padding = EdgeInsets.symmetric(vertical: 14);
        final button = active
            ? FilledButton.icon(
                key: const ValueKey('going-button'),
                onPressed: onPressed,
                icon: icon,
                label: label,
                style: FilledButton.styleFrom(
                  backgroundColor: CaliuColors.red,
                  foregroundColor: Colors.white,
                  padding: padding,
                ),
              )
            : OutlinedButton.icon(
                key: const ValueKey('going-button'),
                onPressed: onPressed,
                icon: icon,
                label: label,
                style: OutlinedButton.styleFrom(
                  foregroundColor: CaliuColors.red,
                  side: const BorderSide(color: CaliuColors.red),
                  padding: padding,
                ),
              );
        return Semantics(
          toggled: active,
          child: SizedBox(width: double.infinity, child: button),
        );
      },
    );
  }

  Future<void> _onPressed(BuildContext context, GoingController going) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final strings = AppLocalizations.of(context);
    if (!await going.hasSession()) {
      if (context.mounted) await _loginAndMark(context, going);
      return;
    }
    try {
      await going.toggle(event);
    } on GoingApiException catch (e) {
      if (e.isUnauthorized && context.mounted) {
        // Token caducat: es demana login de nou.
        await _loginAndMark(context, going);
      } else {
        _showError(messenger, strings, e.message);
      }
    } catch (_) {
      _showError(messenger, strings, _updateError);
    }
  }

  /// Demana login i, si va bé, recarrega l'estat del compte i marca
  /// l'esdeveniment (si el compte ja el tenia marcat, el deixa així).
  Future<void> _loginAndMark(
    BuildContext context,
    GoingController going,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final strings = AppLocalizations.of(context);
    final loggedIn = await requestLogin(
      context,
      icon: Icons.event_available,
      title: strings.goingLoginDialogTitle,
      message: strings.goingLoginDialogBody,
      loginBuilder:
          loginBuilder ?? (_) => const LoginScreen(notice: goingLoginNotice),
    );
    if (!loggedIn) return;

    await UserDataSync.reloadGoing(going);
    if (going.isGoing(event.id)) return;
    try {
      await going.toggle(event);
    } on GoingApiException catch (e) {
      _showError(messenger, strings, e.message);
    } catch (_) {
      _showError(messenger, strings, _updateError);
    }
  }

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

import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import '../data/event.dart';
import '../data/event_when.dart';
import '../data/going_api.dart';
import '../data/going_controller.dart';
import '../data/user_data_sync.dart';
import '../login_screen.dart';
import '../theme/caliu_colors.dart';
import 'login_prompt.dart';

/// Login screen message when it is reached from «Hi aniré».
const goingLoginNotice = 'i18n.goingLoginNotice';

/// Generic error when marking or unmarking.
const _updateError = 'i18n.goingUpdateError';

/// «Hi aniré» button of the detail (H.U #17, task #242).
///
/// It changes instantly (optimistic state) to «Hi aniràs» and, if the request
/// fails, goes back to the previous state and explains it with a SnackBar.
/// Without a session, it asks to sign in and, if the user does, marks it.
/// It is not shown if the event has already ended.
class GoingButton extends StatelessWidget {
  const GoingButton({
    super.key,
    required this.event,
    this.controller,
    this.loginBuilder,
    this.now,
  });

  final Event event;

  /// By default, [GoingController.shared].
  final GoingController? controller;

  /// For tests; by default, the app's login screen.
  final WidgetBuilder? loginBuilder;

  /// For tests; by default, the current time.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    // If it has already ended, it makes no sense to say you will go.
    if (eventHasEnded(event, now ?? DateTime.now())) {
      return const SizedBox.shrink();
    }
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
        // Expired token: login is requested again.
        await _loginAndMark(context, going);
      } else {
        _showError(messenger, strings, e.message);
      }
    } catch (_) {
      _showError(messenger, strings, _updateError);
    }
  }

  /// Asks for login and, if it succeeds, reloads the account state and marks
  /// the event (if the account already had it marked, it leaves it that way).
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

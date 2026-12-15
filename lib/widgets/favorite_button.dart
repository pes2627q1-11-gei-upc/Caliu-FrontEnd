import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../data/event.dart';
import '../data/favorites_api.dart';
import '../data/favorites_controller.dart';
import '../data/user_data_sync.dart';
import '../theme/caliu_colors.dart';
import 'favorites_login_prompt.dart';

/// Button to add or remove an event from the favorites (task #189).
///
/// It changes instantly (optimistic state) and, if the request fails, goes back
/// to the previous state and explains it with a SnackBar. Without a session, it
/// asks to sign in and, if the user does, completes the action (task #191).
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.event,
    this.controller,
    this.color = CaliuColors.textMuted,
    this.activeColor = CaliuColors.red,
    this.size = 24,
    this.loginBuilder,
    this.onRemoved,
    this.showBookmark = false,
  });

  final Event event;

  /// By default, [FavoritesController.shared].
  final FavoritesController? controller;

  /// Color of the empty heart.
  final Color color;

  /// Color of the filled heart.
  final Color activeColor;
  final double size;

  /// For tests; by default, the app's login screen.
  final FavoritesLoginBuilder? loginBuilder;

  /// Called when the user removes the event from the favorites, right after
  /// the optimistic change (e.g. to offer "Desfer", task #167).
  final VoidCallback? onRemoved;

  /// Shows the button with the «Desar» / «Desat» label (heart) in the detail
  /// bar.
  final bool showBookmark;

  @override
  Widget build(BuildContext context) {
    final favorites = controller ?? FavoritesController.shared;
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final active = favorites.isFavorite(event.id);
        Future<void> onPressed() => _onPressed(context, favorites);
        if (showBookmark) {
          return OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(active ? Icons.favorite : Icons.favorite_border),
            label: Text(
              active
                  ? AppLocalizations.of(context).favoritesSaved
                  : AppLocalizations.of(context).favoritesSave,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          );
        }
        return IconButton(
          tooltip: active
              ? AppLocalizations.of(context).favoritesRemoveTooltip
              : AppLocalizations.of(context).favoritesAddTooltip,
          onPressed: onPressed,
          iconSize: size,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              active ? Icons.favorite : Icons.favorite_border,
              key: ValueKey(active),
              color: active ? activeColor : color,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onPressed(
    BuildContext context,
    FavoritesController favorites,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final strings = AppLocalizations.of(context);
    if (!await favorites.hasSession()) {
      if (context.mounted) await _loginAndAdd(context, favorites);
      return;
    }

    try {
      final removing =
          favorites.isFavorite(event.id) && !favorites.isPending(event.id);
      final pending = favorites.toggle(event);
      if (removing) onRemoved?.call();
      await pending;
    } on FavoritesApiException catch (e) {
      if (e.isUnauthorized && context.mounted) {
        // Expired token: login is requested again.
        await _loginAndAdd(context, favorites);
      } else {
        _showError(messenger, strings, e.message);
      }
    } catch (_) {
      _showError(messenger, strings, 'i18n.favoritesUpdateError');
    }
  }

  /// Asks for login and, if it succeeds, reloads the account favorites and
  /// adds the event (if the account already had it, it leaves it marked).
  Future<void> _loginAndAdd(
    BuildContext context,
    FavoritesController favorites,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final strings = AppLocalizations.of(context);
    final loggedIn = await requestFavoritesLogin(
      context,
      loginBuilder: loginBuilder,
    );
    if (!loggedIn) return;

    await UserDataSync.reloadFavorites(favorites);
    if (favorites.isFavorite(event.id)) return;
    try {
      await favorites.toggle(event);
      messenger?.showSnackBar(SnackBar(content: Text(strings.favoritesAdded)));
    } on FavoritesApiException catch (e) {
      messenger?.showSnackBar(
        SnackBar(content: Text(localizeMessage(strings, e.message))),
      );
    } catch (_) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(localizeMessage(strings, 'i18n.favoritesUpdateError')),
        ),
      );
    }
  }

  /// The error replaces the current SnackBar (e.g. the "Desfer" notice
  /// shown optimistically) instead of staying in the queue.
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

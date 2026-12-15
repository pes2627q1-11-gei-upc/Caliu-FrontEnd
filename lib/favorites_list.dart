import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/event.dart';
import 'data/event_sharing.dart';
import 'data/locale_controller.dart';
import 'data/event_when.dart';
import 'data/favorites_api.dart';
import 'data/favorite_alerts_controller.dart';
import 'data/favorites_controller.dart';
import 'data/share_links_api.dart';
import 'data/user_data_sync.dart';
import 'event_detail_screen.dart';
import 'login_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/alerts_toggle_button.dart';
import 'widgets/centered_message.dart';
import 'widgets/event_list_tile.dart';
import 'widgets/favorite_button.dart';
import 'widgets/favorites_login_prompt.dart';
import 'widgets/login_prompt.dart';

/// The user's favorites list for the profile's Saved tab
/// (tasks #190 and #152). It has no Scaffold of its own.
///
/// It reloads when shown and on pull-to-refresh. Removing the heart or swiping
/// the card to the left makes it disappear instantly, with the option
/// to undo it (task #167).
///
/// With «Selecciona» or a long press several favorites can be chosen and
/// shared in a single public link (task #345, HU #238).
class FavoritesList extends StatefulWidget {
  const FavoritesList({
    super.key,
    this.favorites,
    this.alerts,
    this.now,
    this.loginBuilder,
    this.shareLinks,
    this.shareText = shareEventText,
  });

  /// If given, each card shows the bell to mute its alerts
  /// (task #171). The profile passes [FavoriteAlertsController.shared].
  final FavoriteAlertsController? alerts;

  /// By default, [FavoritesController.shared].
  final FavoritesController? favorites;

  /// For tests; by default, `DateTime.now()`.
  final DateTime? now;

  /// For tests; by default, the app's login screen.
  final FavoritesLoginBuilder? loginBuilder;

  /// Creates the shared link. By default, its own [ShareLinksApi].
  final ShareLinksApi? shareLinks;

  /// Opens the native share sheet, as in the event detail.
  final ShareEventText shareText;

  @override
  State<FavoritesList> createState() => _FavoritesListState();
}

class _FavoritesListState extends State<FavoritesList> {
  late final FavoritesController _favorites =
      widget.favorites ?? FavoritesController.shared;

  final LocaleController _locales = LocaleController.shared;

  ShareLinksApi? _ownedShareLinks;
  ShareLinksApi get _shareLinks =>
      widget.shareLinks ?? (_ownedShareLinks ??= ShareLinksApi());

  /// Multiple selection mode (#345).
  bool _selecting = false;

  /// Chosen ids. If a favorite disappears from the list, it stops counting.
  final Set<String> _selected = {};

  /// While the link is being created.
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _locales.addListener(_localeChanged);
    _favorites.load();
    widget.alerts?.load();
  }

  @override
  void dispose() {
    _locales.removeListener(_localeChanged);
    _ownedShareLinks?.close();
    super.dispose();
  }

  void _localeChanged() {
    if (!mounted) return;
    _favorites.load();
  }

  /// Selected favorites still in the list, in their order.
  List<Event> get _selectedEvents => [
    for (final event in _favorites.favorites)
      if (_selected.contains(event.id)) event,
  ];

  void _startSelection([Event? event]) {
    if (_sharing) return;
    setState(() {
      _selecting = true;
      if (event != null) _selected.add(event.id);
    });
  }

  void _exitSelection() {
    if (_sharing) return;
    setState(() {
      _selecting = false;
      _selected.clear();
    });
  }

  void _toggleSelected(Event event) {
    if (_sharing) return;
    if (_selected.contains(event.id)) {
      setState(() => _selected.remove(event.id));
      return;
    }
    if (_selectedEvents.length >= shareLinkMaxEvents) {
      _showLimit();
      return;
    }
    setState(() => _selected.add(event.id));
  }

  void _selectAll() {
    if (_sharing) return;
    final favorites = _favorites.favorites;
    setState(() {
      _selected
        ..clear()
        ..addAll(favorites.take(shareLinkMaxEvents).map((e) => e.id));
    });
    if (favorites.length > shareLinkMaxEvents) _showLimit();
  }

  void _showLimit() {
    final strings = AppLocalizations.of(context);
    _showError(
      ScaffoldMessenger.of(context),
      strings,
      strings.favoritesSelectionLimit(shareLinkMaxEvents),
    );
  }

  /// Where the share sheet is anchored (needed on iPad).
  Rect _originOf(BuildContext buttonContext) {
    final box = buttonContext.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      return box.localToGlobal(Offset.zero) & box.size;
    }
    return Rect.zero;
  }

  /// Creates the link with the selected ones and opens the share sheet. Without
  /// a session, it asks to sign in and tries again only once.
  Future<void> _shareSelected(Rect origin, {bool retried = false}) async {
    final ids = [for (final event in _selectedEvents) event.id];
    if (_sharing || ids.isEmpty) return;
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);

    ShareLink? link;
    ShareLinkFailure? failure;
    try {
      link = await _shareLinks.create(ids);
    } on ShareLinkException catch (e) {
      failure = e.failure;
    } catch (_) {
      failure = ShareLinkFailure.unknown;
    }
    if (!mounted) return;

    if (link == null) {
      setState(() => _sharing = false);
      if (failure == ShareLinkFailure.unauthorized && !retried) {
        final loggedIn = await requestLogin(
          context,
          icon: Icons.share,
          title: strings.shareLinkLoginTitle,
          message: strings.shareLinkLoginBody,
          loginBuilder: widget.loginBuilder ?? (_) => const LoginScreen(),
        );
        if (!loggedIn || !mounted) return;
        await UserDataSync.reloadFavorites(_favorites);
        if (mounted) await _shareSelected(origin, retried: true);
        return;
      }
      _showError(
        messenger,
        strings,
        shareLinkErrorMessage(failure ?? ShareLinkFailure.unknown, strings),
      );
      return;
    }

    try {
      await widget.shareText(
        strings.shareLinkText(link.eventIds.length, link.url),
        origin,
      );
    } catch (_) {
      if (mounted) setState(() => _sharing = false);
      _showError(messenger, strings, strings.shareLinkError);
      return;
    }
    if (!mounted) return;
    setState(() {
      _sharing = false;
      _selecting = false;
      _selected.clear();
    });
    // The backend discards those that no longer exist: it warns how many.
    final dropped = ids.length - link.eventIds.length;
    if (dropped > 0) {
      _showError(messenger, strings, strings.shareLinkDropped(dropped));
    }
  }

  /// Without a session: opens the login and, if it succeeds, loads the
  /// favorites (#191).
  Future<void> _login() async {
    final builder = widget.loginBuilder;
    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => builder != null
            ? builder(context)
            : const LoginScreen(notice: favoritesLoginNotice),
      ),
    );
    if (loggedIn == true) await UserDataSync.reloadFavorites(_favorites);
  }

  /// Swiping the card: removes it from the favorites.
  Future<void> _swipeRemove(Event event) async {
    final messenger = ScaffoldMessenger.of(context);
    final strings = AppLocalizations.of(context);
    final pending = _favorites.toggle(event);
    _showUndo(event);
    try {
      await pending;
    } on FavoritesApiException catch (e) {
      _showError(messenger, strings, e.message);
    } catch (_) {
      _showError(messenger, strings, 'i18n.favoritesRemoveError');
    }
  }

  /// "Eliminat de preferits" SnackBar with the undo option.
  void _showUndo(Event event) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).favoritesRemoved(
              localizeMessage(AppLocalizations.of(context), event.title),
            ),
          ),
          action: SnackBarAction(
            label: AppLocalizations.of(context).favoritesUndo,
            textColor: CaliuColors.redSoft,
            onPressed: () => _undo(event),
          ),
        ),
      );
  }

  Future<void> _undo(Event event) async {
    final messenger = ScaffoldMessenger.of(context);
    final strings = AppLocalizations.of(context);
    // If the remove request has not finished yet, it waits before undoing.
    await _favorites.settled(event.id);
    if (_favorites.isFavorite(event.id)) return;
    try {
      await _favorites.toggle(event);
    } on FavoritesApiException catch (e) {
      _showError(messenger, strings, e.message);
    } catch (_) {
      _showError(messenger, strings, 'i18n.favoritesRestoreError');
    }
  }

  void _showError(
    ScaffoldMessengerState messenger,
    AppLocalizations strings,
    String message,
  ) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(localizeMessage(strings, message))),
      );
  }

  void _openDetail(Event event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EventDetailScreen(
          eventId: event.id,
          initialEvent: event,
          favorites: widget.favorites,
          alerts: widget.alerts,
        ),
      ),
    );
  }

  String _subtitle(Event event) {
    final parts = <String>[
      previewWhen(
        event,
        widget.now ?? DateTime.now(),
        strings: AppLocalizations.of(context),
      ),
      if (event.shortPlace.isNotEmpty) event.shortPlace,
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back with the selection open only closes it.
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _exitSelection();
      },
      child: ListenableBuilder(
        listenable: _favorites,
        builder: (context, _) => RefreshIndicator(
          color: CaliuColors.red,
          onRefresh: _favorites.load,
          child: _buildBody(),
        ),
      ),
    );
  }

  /// Bar above the list: «Selecciona» or, in selection mode, the count,
  /// «Selecciona-ho tot», cancel and «Comparteix».
  Widget _selectionBar() {
    final strings = AppLocalizations.of(context);
    if (!_selecting) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
        child: Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            key: const Key('favorites-select'),
            onPressed: () => _startSelection(),
            icon: const Icon(Icons.checklist),
            label: Text(strings.favoritesSelect),
            style: TextButton.styleFrom(foregroundColor: CaliuColors.red),
          ),
        ),
      );
    }
    final count = _selectedEvents.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            key: const Key('favorites-cancel-selection'),
            tooltip: strings.favoritesCancelSelection,
            onPressed: _sharing ? null : _exitSelection,
            icon: const Icon(Icons.close),
          ),
          Expanded(
            child: Text(
              strings.favoritesSelectedCount(count),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: CaliuColors.maroonDeep,
              ),
            ),
          ),
          IconButton(
            key: const Key('favorites-select-all'),
            tooltip: strings.favoritesSelectAll,
            onPressed: _sharing ? null : _selectAll,
            icon: const Icon(Icons.select_all),
          ),
          const SizedBox(width: 4),
          Builder(
            builder: (buttonContext) => FilledButton.icon(
              key: const Key('favorites-share-selected'),
              onPressed: count == 0 || _sharing
                  ? null
                  : () => _shareSelected(_originOf(buttonContext)),
              icon: _sharing
                  ? SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                        semanticsLabel: strings.shareLinkCreating,
                      ),
                    )
                  : const Icon(Icons.share),
              label: Text(strings.favoritesShareSelected),
              style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final favorites = _favorites.favorites;

    if (_favorites.isLoading && favorites.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }

    if (_favorites.error case final error? when favorites.isEmpty) {
      if (error.isUnauthorized) {
        return CenteredMessage(
          icon: Icons.lock_outline,
          title: AppLocalizations.of(context).favoritesLoginTitle,
          action: FilledButton.icon(
            onPressed: _login,
            icon: const Icon(Icons.login),
            label: Text(AppLocalizations.of(context).favoritesSignIn),
            style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          ),
        );
      }
      return CenteredMessage(
        icon: Icons.cloud_off,
        title: localizeMessage(AppLocalizations.of(context), error.message),
        action: FilledButton(
          onPressed: _favorites.load,
          style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          child: Text(AppLocalizations.of(context).favoritesRetry),
        ),
      );
    }

    if (favorites.isEmpty) {
      return CenteredMessage(
        icon: Icons.favorite_border,
        title: AppLocalizations.of(context).favoritesEmpty,
        subtitle: AppLocalizations.of(context).favoritesEmptyBody,
      );
    }

    return Column(
      children: [
        _selectionBar(),
        Expanded(child: _buildList(favorites)),
      ],
    );
  }

  Widget _buildList(List<Event> favorites) {
    // Finished ones (#288) go at the end, dimmed and with the label.
    final now = widget.now ?? DateTime.now();
    final ordered = upcomingFirst(favorites, now);
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: ordered.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final event = ordered[index];
        final finished = eventHasEnded(event, now);
        if (_selecting) {
          final selected = _selected.contains(event.id);
          return EventListTile(
            key: ValueKey('select-${event.id}'),
            event: event,
            subtitle: _subtitle(event),
            finished: finished,
            selected: selected,
            onTap: () => _toggleSelected(event),
            onLongPress: () => _toggleSelected(event),
            trailing: Checkbox(
              value: selected,
              activeColor: CaliuColors.red,
              onChanged: _sharing ? null : (_) => _toggleSelected(event),
            ),
          );
        }
        return Dismissible(
          key: ValueKey(event.id),
          direction: _favorites.isPending(event.id)
              ? DismissDirection.none
              : DismissDirection.endToStart,
          background: const _SwipeBackground(),
          onDismissed: (_) => _swipeRemove(event),
          child: EventListTile(
            event: event,
            subtitle: _subtitle(event),
            finished: finished,
            onTap: () => _openDetail(event),
            onLongPress: () => _startSelection(event),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // An ended event no longer sends alerts: no bell.
                if (widget.alerts case final alerts? when !finished)
                  AlertsToggleButton(
                    event: event,
                    alerts: alerts,
                    favorites: _favorites,
                  ),
                FavoriteButton(
                  event: event,
                  controller: _favorites,
                  loginBuilder: widget.loginBuilder,
                  onRemoved: () => _showUndo(event),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Red background that appears while swiping a card to remove it.
class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CaliuColors.red,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context).favoritesRemove,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.heart_broken_outlined, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

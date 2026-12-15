import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import 'data/event.dart';
import 'data/event_when.dart';
import 'data/going_api.dart';
import 'data/going_controller.dart';
import 'data/user_data_sync.dart';
import 'event_detail_screen.dart';
import 'login_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/centered_message.dart';
import 'widgets/event_list_tile.dart';

/// Events marked with «Hi aniré», for the profile tab
/// (H.U #17, task #243). It has no Scaffold of its own.
///
/// They are the user's plans: those that have not ended yet are shown,
/// sorted by date (the nearest first). It reloads when shown and
/// on pull-to-refresh, and a plan can be unmarked with the option to undo it.
class GoingList extends StatefulWidget {
  const GoingList({super.key, this.going, this.now, this.loginBuilder});

  /// By default, [GoingController.shared].
  final GoingController? going;

  /// For tests; by default, `DateTime.now()`.
  final DateTime? now;

  /// For tests; by default, the app's login screen.
  final WidgetBuilder? loginBuilder;

  @override
  State<GoingList> createState() => _GoingListState();
}

class _GoingListState extends State<GoingList> {
  late final GoingController _going = widget.going ?? GoingController.shared;

  @override
  void initState() {
    super.initState();
    // After the first frame: the load notifies the listeners and the tab
    // is mounted during the TabBarView build. If the login has already launched
    // it (UserDataSync), it is not repeated.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_going.isLoading) _going.load();
    });
  }

  DateTime get _now => widget.now ?? DateTime.now();

  /// Plans that have not ended yet, the nearest first. Those without a
  /// date go at the end.
  List<Event> _upcoming() {
    final now = _now;
    final events = _going.events.where((e) => !eventHasEnded(e, now)).toList();
    events.sort((a, b) {
      final x = a.startDate;
      final y = b.startDate;
      if (x == null && y == null) return 0;
      if (x == null) return 1;
      if (y == null) return -1;
      return x.compareTo(y);
    });
    return events;
  }

  Future<void> _login() async {
    final builder = widget.loginBuilder;
    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => builder != null
            ? builder(context)
            : const LoginScreen(notice: 'i18n.goingListLoginNotice'),
      ),
    );
    if (loggedIn == true) await UserDataSync.reloadGoing(_going);
  }

  /// Removes the plan and offers to undo it. If the request fails, the
  /// controller puts it back and the error is explained.
  Future<void> _remove(Event event) async {
    final messenger = ScaffoldMessenger.of(context);
    final strings = AppLocalizations.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.goingRemoved),
          action: SnackBarAction(
            label: strings.favoritesUndo,
            textColor: CaliuColors.redSoft,
            // «Desfer» may arrive when the tab has already been unmounted (e.g.
            // if the tab was switched): the context is not used.
            onPressed: () => _undo(event, messenger, strings),
          ),
        ),
      );
    try {
      await _going.toggle(event);
    } on GoingApiException catch (e) {
      _showError(messenger, strings, e.message);
    } catch (_) {
      _showError(messenger, strings, 'i18n.goingUpdateError');
    }
  }

  Future<void> _undo(
    Event event,
    ScaffoldMessengerState messenger,
    AppLocalizations strings,
  ) async {
    // If the remove request has not finished yet, it waits.
    await _going.settled(event.id);
    if (_going.isGoing(event.id)) return;
    try {
      await _going.toggle(event);
    } on GoingApiException catch (e) {
      _showError(messenger, strings, e.message);
    } catch (_) {
      _showError(messenger, strings, 'i18n.goingRestoreError');
    }
  }

  void _showError(
    ScaffoldMessengerState messenger,
    AppLocalizations strings,
    String message,
  ) {
    if (!messenger.mounted) return;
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
          going: widget.going,
        ),
      ),
    );
  }

  String _subtitle(Event event, AppLocalizations strings) {
    final parts = <String>[
      previewWhen(event, _now, strings: strings),
      if (event.shortPlace.isNotEmpty) event.shortPlace,
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _going,
      builder: (context, _) => RefreshIndicator(
        color: CaliuColors.red,
        onRefresh: _going.load,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final strings = AppLocalizations.of(context);
    final events = _upcoming();

    if (_going.isLoading && !_going.isLoaded) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }

    if (_going.error case final error? when events.isEmpty) {
      if (error.isUnauthorized) {
        return CenteredMessage(
          icon: Icons.lock_outline,
          title: strings.goingListLoginTitle,
          action: FilledButton.icon(
            onPressed: _login,
            icon: const Icon(Icons.login),
            label: Text(strings.favoritesLoginAction),
            style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          ),
        );
      }
      return CenteredMessage(
        icon: Icons.cloud_off,
        title: localizeMessage(strings, error.message),
        action: FilledButton(
          onPressed: _going.load,
          style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          child: Text(strings.favoritesRetry),
        ),
      );
    }

    if (events.isEmpty) {
      return CenteredMessage(
        icon: Icons.event_available,
        title: strings.goingEmptyTitle,
        subtitle: strings.goingEmptyBody,
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: events.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final event = events[index];
        return EventListTile(
          key: ValueKey(event.id),
          event: event,
          subtitle: _subtitle(event, strings),
          onTap: () => _openDetail(event),
          trailing: IconButton(
            key: ValueKey('going-remove-${event.id}'),
            tooltip: strings.goingRemoveTooltip,
            onPressed: _going.isPending(event.id) ? null : () => _remove(event),
            icon: const Icon(Icons.check_circle, color: CaliuColors.red),
          ),
        );
      },
    );
  }
}

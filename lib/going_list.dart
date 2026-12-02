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

/// Esdeveniments marcats amb «Hi aniré», per a la pestanya del perfil
/// (H.U #17, tasca #243). No té Scaffold propi.
///
/// Són els plans de l'usuari: es mostren els que encara no han acabat,
/// ordenats per data (el més proper primer). Es recarrega en mostrar-se i
/// estirant cap avall, i es pot desmarcar un pla amb l'opció de desfer-ho.
class GoingList extends StatefulWidget {
  const GoingList({super.key, this.going, this.now, this.loginBuilder});

  /// Per defecte, [GoingController.shared].
  final GoingController? going;

  /// Per als tests; per defecte, `DateTime.now()`.
  final DateTime? now;

  /// Per als tests; per defecte, la pantalla de login de l'app.
  final WidgetBuilder? loginBuilder;

  @override
  State<GoingList> createState() => _GoingListState();
}

class _GoingListState extends State<GoingList> {
  late final GoingController _going = widget.going ?? GoingController.shared;

  @override
  void initState() {
    super.initState();
    // Després del primer frame: la càrrega avisa els listeners i la pestanya
    // es munta durant el build del TabBarView. Si el login ja l'ha llançada
    // (UserDataSync), no es repeteix.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_going.isLoading) _going.load();
    });
  }

  DateTime get _now => widget.now ?? DateTime.now();

  /// Plans que encara no han acabat, el més proper primer. Els que no tenen
  /// data van al final.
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

  /// Treu el pla i ofereix desfer-ho. Si la petició falla, el controlador
  /// el torna a posar i s'explica l'error.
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
            // «Desfer» pot arribar quan la pestanya ja s'ha desmuntat (p. ex.
            // si s'ha canviat de pestanya): no es fa servir el context.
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
    // Si la petició de treure-ho encara no ha acabat, s'espera.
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

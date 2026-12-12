import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/event.dart';
import 'data/event_when.dart';
import 'data/share_links_api.dart';
import 'event_detail_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/centered_message.dart';
import 'widgets/event_list_tile.dart';

/// Fitxa d'un esdeveniment del pla. Els tests n'injecten una sense xarxa.
typedef SharedEventScreenBuilder = Widget Function(Event event);

Widget _eventDetail(Event event) =>
    EventDetailScreen(eventId: event.id, initialEvent: event);

/// Pla compartit obert des d'un enllaç `/s/{code}` amb l'app instal·lada
/// (tasca #346, HU #238). Si l'enllaç és d'un sol esdeveniment, n'obre
/// directament la fitxa; si n'hi ha més, la llista.
class SharedPlanScreen extends StatefulWidget {
  const SharedPlanScreen({
    super.key,
    required this.code,
    this.api,
    this.eventScreen = _eventDetail,
    this.now,
  });

  final String code;

  /// Per als tests; per defecte, un [ShareLinksApi] propi.
  final ShareLinksApi? api;

  final SharedEventScreenBuilder eventScreen;

  /// Per als tests: data de referència dels finalitzats.
  final DateTime? now;

  @override
  State<SharedPlanScreen> createState() => _SharedPlanScreenState();
}

class _SharedPlanScreenState extends State<SharedPlanScreen> {
  late final ShareLinksApi _api = widget.api ?? (_ownedApi = ShareLinksApi());
  ShareLinksApi? _ownedApi;

  SharedPlan? _plan;
  ShareLinkFailure? _failure;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ownedApi?.close();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    try {
      final plan = await _api.fetch(widget.code);
      if (!mounted) return;
      // Un sol esdeveniment: la fitxa directament, sense passar per la llista.
      if (plan.events.length == 1 && plan.missing == 0) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => widget.eventScreen(plan.events.single),
          ),
        );
        return;
      }
      setState(() {
        _plan = plan;
        _loading = false;
      });
    } on ShareLinkException catch (e) {
      if (!mounted) return;
      setState(() {
        _failure = e.failure;
        _loading = false;
      });
    }
  }

  void _open(Event event) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => widget.eventScreen(event)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        title: Text(strings.sharedPlanTitle),
        backgroundColor: CaliuColors.beige,
      ),
      body: _body(strings),
    );
  }

  Widget _body(AppLocalizations strings) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }
    if (_failure == ShareLinkFailure.linkNotFound) {
      return CenteredMessage(
        icon: Icons.link_off,
        title: strings.sharedPlanNotFound,
        subtitle: strings.sharedPlanNotFoundBody,
      );
    }
    final plan = _plan;
    if (_failure != null || plan == null) {
      return CenteredMessage(
        icon: Icons.cloud_off,
        title: strings.sharedPlanError,
        action: FilledButton(
          onPressed: _load,
          style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          child: Text(strings.favoritesRetry),
        ),
      );
    }
    if (plan.events.isEmpty) {
      return CenteredMessage(
        icon: Icons.event_busy,
        title: strings.sharedPlanEmpty,
      );
    }
    final now = widget.now ?? DateTime.now();
    final events = upcomingFirst(plan.events, now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          strings.sharedPlanCount(events.length),
          style: const TextStyle(
            color: CaliuColors.maroon,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (plan.missing > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              strings.sharedPlanMissing(plan.missing),
              style: const TextStyle(color: CaliuColors.textMuted),
            ),
          ),
        for (final event in events)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: EventListTile(
              event: event,
              subtitle: _subtitle(event, now, strings),
              finished: eventHasEnded(event, now),
              onTap: () => _open(event),
            ),
          ),
      ],
    );
  }

  String _subtitle(Event event, DateTime now, AppLocalizations strings) {
    final parts = <String>[
      previewWhen(event, now, strings: strings),
      if (event.shortPlace.isNotEmpty) event.shortPlace,
    ];
    return parts.join(' · ');
  }
}

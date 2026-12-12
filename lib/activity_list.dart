import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/activity_api.dart';
import 'data/event.dart';
import 'data/event_when.dart';
import 'event_detail_screen.dart';
import 'login_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/centered_message.dart';
import 'widgets/finished_badge.dart';
import 'widgets/reload_on_locale_change.dart';

/// Historial d'assistència de l'usuari, per a la pestanya Activitat del
/// perfil (tasca #152, H.U #36). Separa les assistències dels darrers
/// [recentMonths] mesos de les anteriors. Es carrega en mostrar-se i estirant
/// cap avall.
class ActivityList extends StatefulWidget {
  const ActivityList({
    super.key,
    this.api,
    this.now,
    this.loginBuilder,
    this.recentMonths = defaultRecentMonths,
  });

  /// Mesos que compten com a "recents". La H.U #36 el deixa a confirmar per
  /// l'equip: de moment, 3.
  static const defaultRecentMonths = 3;

  final int recentMonths;

  /// Per defecte, [createActivityApi].
  final ActivityApi? api;

  /// Per als tests; per defecte, `DateTime.now()`.
  final DateTime? now;

  /// Per als tests; per defecte, la pantalla de login de l'app.
  final WidgetBuilder? loginBuilder;

  @override
  State<ActivityList> createState() => _ActivityListState();
}

class _ActivityListState extends State<ActivityList>
    with ReloadOnLocaleChange<ActivityList> {
  late final ActivityApi _api = widget.api ?? createActivityApi();

  List<ActivityEntry>? _entries;
  ActivityApiException? _error;
  bool _loading = true;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void reloadForLocale() => _load();

  Future<void> _load() async {
    final request = ++_request;
    setState(() => _loading = true);
    try {
      final entries = await _api.fetchActivity();
      if (!mounted || request != _request) return;
      setState(() {
        _entries = entries;
        _error = null;
        _loading = false;
      });
    } on ActivityApiException catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        _entries = null;
        _error = e;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _entries = null;
        _error = const ActivityApiException('i18n.activityLoadError');
        _loading = false;
      });
    }
  }

  Future<void> _login() async {
    final builder = widget.loginBuilder;
    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => builder != null
            ? builder(context)
            : LoginScreen(
                notice: AppLocalizations.of(context).activityLoginNotice,
              ),
      ),
    );
    if (loggedIn == true) await _load();
  }

  void _openDetail(Event event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            EventDetailScreen(eventId: event.id, initialEvent: event),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: CaliuColors.red,
      onRefresh: _load,
      child: _buildBody(),
    );
  }

  Widget _buildBody() {
    final entries = _entries;

    if (_loading && entries == null) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }

    if (_error case final error?) {
      if (error.isUnauthorized) {
        return CenteredMessage(
          icon: Icons.lock_outline,
          title: AppLocalizations.of(context).activityLoginTitle,
          action: FilledButton.icon(
            onPressed: _login,
            icon: const Icon(Icons.login),
            label: Text(AppLocalizations.of(context).activitySignIn),
            style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          ),
        );
      }
      return CenteredMessage(
        icon: Icons.cloud_off,
        title: localizeMessage(AppLocalizations.of(context), error.message),
        action: FilledButton(
          onPressed: _load,
          style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          child: Text(AppLocalizations.of(context).activityRetry),
        ),
      );
    }

    if (entries == null || entries.isEmpty) {
      return CenteredMessage(
        icon: Icons.history,
        title: AppLocalizations.of(context).activityEmpty,
        subtitle: AppLocalizations.of(context).activityEmptyBody,
      );
    }

    final now = widget.now ?? DateTime.now();
    final (recent, older) = splitActivity(entries, now, widget.recentMonths);
    final months = widget.recentMonths;
    final recentTitle = AppLocalizations.of(context)
        .activityRecentPeriod(months);

    Widget tile(ActivityEntry entry) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _ActivityTile(
        key: ValueKey(entry.id),
        entry: entry,
        finished: eventHasEnded(entry.event, now),
        when: activityWhen(
          entry.at,
          now,
          strings: AppLocalizations.of(context),
        ),
        onTap: () => _openDetail(entry.event),
      ),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _SectionHeader(title: recentTitle, count: recent.length),
        if (recent.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              AppLocalizations.of(context).activityNoRecent,
              style: const TextStyle(color: CaliuColors.textMuted),
            ),
          ),
        ...recent.map(tile),
        if (older.isNotEmpty) ...[
          _SectionHeader(
            title: AppLocalizations.of(context).activityOlder,
            count: older.length,
          ),
          ...older.map(tile),
        ],
      ],
    );
  }
}

/// Separa les assistències en recents (dins dels darrers [months] mesos
/// respecte a [now]) i anteriors, mantenint l'ordre.
(List<ActivityEntry>, List<ActivityEntry>) splitActivity(
  List<ActivityEntry> entries,
  DateTime now,
  int months,
) {
  final limit = DateTime(now.year, now.month - months, now.day);
  final recent = <ActivityEntry>[];
  final older = <ActivityEntry>[];
  for (final entry in entries) {
    (entry.at.isBefore(limit) ? older : recent).add(entry);
  }
  return (recent, older);
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      child: Text(
        AppLocalizations.of(context)
            .activitySectionCount(title.toUpperCase(), count),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: CaliuColors.maroon,
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    super.key,
    required this.entry,
    required this.when,
    required this.onTap,
    this.finished = false,
  });

  final ActivityEntry entry;
  final String when;
  final VoidCallback onTap;

  /// L'esdeveniment ja ha acabat: s'apaga i porta l'etiqueta (#288).
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final place = entry.event.shortPlace;
    final accent = finished ? CaliuColors.textMuted : CaliuColors.red;

    return Material(
      color: finished ? CaliuColors.beigeCard : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: accent.withValues(alpha: 0.12),
                foregroundColor: accent,
                child: const Icon(Icons.check_circle, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).activityAttendedWhen(when),
                      style: const TextStyle(
                        color: CaliuColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      localizeMessage(
                        AppLocalizations.of(context),
                        entry.event.title,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: finished
                            ? CaliuColors.textMuted
                            : CaliuColors.maroonDeep,
                      ),
                    ),
                    if (place.isNotEmpty)
                      Text(
                        place,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: CaliuColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    if (finished)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: FinishedBadge(),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: CaliuColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Data relativa; la UI passa l’idioma actual.
String activityWhen(DateTime at, DateTime now, {AppLocalizations? strings}) {
  strings ??= defaultAppLocalizations;
  final day = DateTime(at.year, at.month, at.day);
  final today = DateTime(now.year, now.month, now.day);
  final days = today.difference(day).inDays;
  if (days <= 0) return strings.activityToday;
  if (days == 1) return strings.activityYesterday;
  if (days < 7) return strings.activityDaysAgo(days);
  return localizedShortDate(at, strings, year: at.year != now.year);
}

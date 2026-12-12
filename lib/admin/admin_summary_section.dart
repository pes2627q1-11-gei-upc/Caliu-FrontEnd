import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';
import 'package:flutter/material.dart';

import '../data/admin_api.dart';
import '../theme/caliu_colors.dart';
import '../widgets/centered_message.dart';
import 'admin_scope.dart';

/// Resum del sistema al panell (tasca #339, H.U #237): nombre d'usuaris,
/// esdeveniments al catàleg i data i resultat de l'última sincronització de
/// l'Agenda Cultural.
class AdminSummarySection extends StatefulWidget {
  const AdminSummarySection({super.key, this.api});

  /// Per defecte, [createAdminApi].
  final AdminApi? api;

  @override
  State<AdminSummarySection> createState() => _AdminSummarySectionState();
}

class _AdminSummarySectionState extends State<AdminSummarySection> {
  late final AdminApi _api = widget.api ?? createAdminApi();

  AdminStats? _stats;
  bool _loading = true;
  bool _failed = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final stats = await _api.fetchStats();
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _stats = stats;
        _loading = false;
      });
    } on AdminApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      if (error.accessLost) AdminScope.maybeOf(context)?.onAccessLost();
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final stats = _stats;
    if (stats == null) {
      if (_loading) return const Center(child: CircularProgressIndicator());
      return CenteredMessage(
        key: const Key('admin-summary-error'),
        icon: Icons.cloud_off_outlined,
        title: strings.adminSummaryLoadError,
        action: OutlinedButton.icon(
          onPressed: _load,
          icon: const Icon(Icons.refresh),
          label: Text(strings.adminRetry),
        ),
      );
    }
    String number(int value) => localizedNumber(value, strings);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.adminSummaryTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: CaliuColors.maroon,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (_loading)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                IconButton(
                  key: const Key('admin-summary-refresh'),
                  tooltip: strings.adminSummaryRefresh,
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                ),
            ],
          ),
          if (_failed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                strings.adminSummaryLoadError,
                style: const TextStyle(color: CaliuColors.red),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatCard(
                key: const Key('admin-stat-users'),
                icon: Icons.people_outline,
                value: number(stats.users),
                label: strings.adminStatUsers,
                detail: strings.adminStatUsersDetail(
                  number(stats.admins),
                  number(stats.blockedUsers),
                ),
              ),
              _StatCard(
                key: const Key('admin-stat-events'),
                icon: Icons.event_outlined,
                value: number(stats.catalogEvents),
                label: strings.adminStatEvents,
                detail: strings.adminStatEventsDetail(
                  number(stats.archivedEvents),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SyncCard(sync: stats.lastSync),
          if (stats.generatedAt case final at?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                strings.adminSummaryGeneratedAt(localizedTime(at, strings)),
                style: const TextStyle(color: CaliuColors.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.detail,
  });

  final IconData icon;
  final String value;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Card(
        color: CaliuColors.beigeCard,
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: CaliuColors.maroonAccent),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: CaliuColors.maroonDeep,
                ),
              ),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                detail,
                style: const TextStyle(color: CaliuColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncCard extends StatelessWidget {
  const _SyncCard({required this.sync});

  final AdminSyncState? sync;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    String when(DateTime date) => strings.adminHistoryDate(
      localizedShortDate(date, strings, year: true),
      localizedTime(date, strings),
    );
    String count(int? value) =>
        value == null ? '–' : localizedNumber(value, strings);
    final sync = this.sync;
    final (label, color, icon) = switch (sync?.status) {
      'success' => (
        strings.adminSyncSuccess,
        const Color(0xFF2E7D32),
        Icons.check_circle_outline,
      ),
      'retry_scheduled' => (
        strings.adminSyncRetryScheduled,
        CaliuColors.filterAccent,
        Icons.schedule,
      ),
      'failed' || 'gave_up' => (
        strings.adminSyncFailed,
        CaliuColors.red,
        Icons.error_outline,
      ),
      _ => (
        strings.adminSyncUnknown,
        CaliuColors.textMuted,
        Icons.help_outline,
      ),
    };
    return Card(
      key: const Key('admin-sync-card'),
      color: CaliuColors.beigeCard,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sync, color: CaliuColors.maroonAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.adminSyncTitle,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (sync == null)
              Text(
                strings.adminSyncNever,
                style: const TextStyle(color: CaliuColors.textMuted),
              )
            else ...[
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(icon, color: color, size: 20),
                  Text(
                    label,
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                  if (sync.at case final at?) Text(when(at)),
                ],
              ),
              if (sync.nextRetryAt case final next?)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(strings.adminSyncNextRetry(when(next))),
                ),
              if (sync.error case final error? when !sync.succeeded)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    error,
                    style: const TextStyle(color: CaliuColors.red),
                  ),
                ),
              if (sync.read != null || sync.inserted != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    strings.adminSyncCounts(
                      count(sync.read),
                      count(sync.inserted),
                      count(sync.updated),
                      count(sync.errors),
                    ),
                    style: const TextStyle(color: CaliuColors.textMuted),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

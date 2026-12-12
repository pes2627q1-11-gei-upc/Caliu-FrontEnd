import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';
import 'package:flutter/material.dart';

import '../data/admin_api.dart';
import '../theme/caliu_colors.dart';
import '../widgets/centered_message.dart';
import 'admin_scope.dart';

/// Historial d'accions de moderació (tasca #338, H.U #237): bloquejos,
/// desbloquejos i avisos, del més recent al més antic, amb filtre per tipus.
/// Amb [userId], només les d'aquest usuari (la seva fitxa al panell).
class AdminHistorySection extends StatefulWidget {
  const AdminHistorySection({super.key, this.api, this.userId});

  /// Per defecte, [createAdminApi].
  final AdminApi? api;
  final String? userId;

  @override
  State<AdminHistorySection> createState() => _AdminHistorySectionState();
}

class _AdminHistorySectionState extends State<AdminHistorySection> {
  late final AdminApi _api = widget.api ?? createAdminApi();

  ModerationActionType? _type;
  List<ModerationAction> _actions = const [];
  AdminPage<ModerationAction>? _lastPage;
  bool _loading = true;
  bool _loadingMore = false;
  bool _failed = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    final requestId = ++_requestId;
    final page = more ? (_lastPage?.page ?? 0) + 1 : 1;
    setState(() {
      if (more) {
        _loadingMore = true;
      } else {
        _loading = true;
        _failed = false;
      }
    });
    try {
      final result = await _api.fetchModerationActions(
        userId: widget.userId,
        type: _type,
        page: page,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        final known = more ? _actions.map((a) => a.id).toSet() : <String>{};
        _actions = [
          if (more) ..._actions,
          ...result.items.where((a) => !known.contains(a.id)),
        ];
        _lastPage = result;
        _loading = false;
        _loadingMore = false;
      });
    } on AdminApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      if (error.accessLost) AdminScope.maybeOf(context)?.onAccessLost();
      setState(() {
        _loading = false;
        _loadingMore = false;
        if (!more) _failed = true;
      });
      if (more) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).adminHistoryLoadError),
          ),
        );
      }
    }
  }

  void _filter(ModerationActionType? type) {
    if (type == _type) return;
    setState(() => _type = type);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final filters = <(ModerationActionType?, String)>[
      (null, strings.adminHistoryFilterAll),
      (ModerationActionType.block, strings.adminHistoryFilterBlock),
      (ModerationActionType.unblock, strings.adminHistoryFilterUnblock),
      (ModerationActionType.warning, strings.adminHistoryFilterWarning),
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (type, label) in filters)
                  ChoiceChip(
                    key: ValueKey('admin-history-filter-${type?.name}'),
                    label: Text(label),
                    selected: _type == type,
                    onSelected: (_) => _filter(type),
                  ),
              ],
            ),
          ),
        ),
        Expanded(child: _body(strings)),
      ],
    );
  }

  Widget _body(AppLocalizations strings) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed) {
      return CenteredMessage(
        key: const Key('admin-history-error'),
        icon: Icons.cloud_off_outlined,
        title: strings.adminHistoryLoadError,
        action: OutlinedButton.icon(
          onPressed: _load,
          icon: const Icon(Icons.refresh),
          label: Text(strings.adminRetry),
        ),
      );
    }
    if (_actions.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: CenteredMessage(
          key: const Key('admin-history-empty'),
          icon: Icons.history,
          title: strings.adminHistoryEmpty,
        ),
      );
    }
    final hasMore = _lastPage?.hasMore ?? false;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
        itemCount: _actions.length + (hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == _actions.length) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: _loadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton(
                        key: const Key('admin-history-more'),
                        onPressed: () => _load(more: true),
                        child: Text(strings.adminLoadMore),
                      ),
              ),
            );
          }
          return ModerationActionTile(action: _actions[index]);
        },
      ),
    );
  }
}

/// Una entrada de l'historial: qui ha fet què a qui, quan i per què.
class ModerationActionTile extends StatelessWidget {
  const ModerationActionTile({super.key, required this.action});

  final ModerationAction action;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    String name(ModerationPerson person) => person.username == null
        ? strings.adminHistoryDeletedUser
        : '@${person.username}';
    final admin = name(action.admin);
    final user = name(action.user);
    final (icon, color, title) = switch (action.type) {
      ModerationActionType.block => (
        Icons.block,
        CaliuColors.red,
        strings.adminHistoryBlock(admin, user),
      ),
      ModerationActionType.unblock => (
        Icons.lock_open,
        const Color(0xFF2E7D32),
        strings.adminHistoryUnblock(admin, user),
      ),
      ModerationActionType.warning => (
        Icons.campaign_outlined,
        CaliuColors.filterAccent,
        strings.adminHistoryWarning(admin, user),
      ),
    };
    final date = strings.adminHistoryDate(
      localizedShortDate(action.at, strings, year: true),
      localizedTime(action.at, strings),
    );
    return ListTile(
      key: ValueKey('admin-history-${action.id}'),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        foregroundColor: color,
        child: Icon(icon),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(action.reason, maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(
            date,
            style: const TextStyle(color: CaliuColors.textMuted, fontSize: 12),
          ),
        ],
      ),
      isThreeLine: true,
    );
  }
}

/// Fitxa d'un usuari amb el seu historial de moderació (tasca #338).
class AdminUserHistoryScreen extends StatelessWidget {
  const AdminUserHistoryScreen({super.key, required this.user, this.api});

  final AdminUser user;
  final AdminApi? api;

  /// Obre la fitxa des del panell conservant l'[AdminScope]: si es perd
  /// l'accés, es tanca la fitxa i el panell torna a comprovar-lo.
  static Future<void> open(
    BuildContext context,
    AdminUser user, {
    AdminApi? api,
  }) {
    final scope = AdminScope.maybeOf(context);
    final navigator = Navigator.of(context);
    return navigator.push(
      MaterialPageRoute<void>(
        builder: (routeContext) {
          final screen = AdminUserHistoryScreen(user: user, api: api);
          if (scope == null) return screen;
          return AdminScope(
            admin: scope.admin,
            onSignOut: scope.onSignOut,
            onAccessLost: () {
              if (navigator.canPop()) navigator.pop();
              scope.onAccessLost();
            },
            child: screen,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.beige,
        foregroundColor: CaliuColors.maroon,
        title: Text(strings.adminUserHistoryTitle(user.displayName)),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: AdminHistorySection(api: api, userId: user.id),
        ),
      ),
    );
  }
}

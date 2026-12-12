import 'dart:async';

import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../data/admin_api.dart';
import '../theme/caliu_colors.dart';
import '../widgets/centered_message.dart';
import 'admin_history_section.dart';
import 'admin_scope.dart';
import 'admin_text_dialog.dart';

enum _StatusFilter { all, active, blocked }

enum _UserAction { warn, block, unblock }

/// Llistat d'usuaris del panell (tasca #337, H.U #237): cerca per nom o
/// correu, estat de cada compte i accions de moderació (bloquejar,
/// desbloquejar i enviar avisos, H.U #235). Bloquejar demana confirmació.
class AdminUsersSection extends StatefulWidget {
  const AdminUsersSection({super.key, this.api, this.searchDebounce});

  /// Per defecte, [createAdminApi].
  final AdminApi? api;

  /// Espera després de l'última tecla abans de cercar. Per defecte, 350 ms.
  final Duration? searchDebounce;

  @override
  State<AdminUsersSection> createState() => _AdminUsersSectionState();
}

class _AdminUsersSectionState extends State<AdminUsersSection> {
  late final AdminApi _api = widget.api ?? createAdminApi();
  final _search = TextEditingController();
  Timer? _debounce;

  _StatusFilter _filter = _StatusFilter.all;
  List<AdminUser> _users = const [];
  AdminPage<AdminUser>? _lastPage;
  bool _loading = true;
  bool _loadingMore = false;
  AdminApiException? _error;
  final Set<String> _busy = {};
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  AdminUserStatus? get _status => switch (_filter) {
    _StatusFilter.all => null,
    _StatusFilter.active => AdminUserStatus.active,
    _StatusFilter.blocked => AdminUserStatus.blocked,
  };

  /// Carrega la primera pàgina de la consulta actual o, amb [more], la
  /// següent. Amb [silent] es manté el llistat visible mentre es recarrega.
  Future<void> _load({bool more = false, bool silent = false}) async {
    final requestId = ++_requestId;
    final page = more ? (_lastPage?.page ?? 0) + 1 : 1;
    if (!silent) {
      setState(() {
        if (more) {
          _loadingMore = true;
        } else {
          _loading = true;
          _error = null;
        }
      });
    }
    try {
      final result = await _api.fetchUsers(
        query: _search.text,
        status: _status,
        page: page,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        final known = more ? _users.map((u) => u.id).toSet() : <String>{};
        _users = [
          if (more) ..._users,
          ...result.items.where((u) => !known.contains(u.id)),
        ];
        _lastPage = result;
        _loading = false;
        _loadingMore = false;
      });
    } on AdminApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      // El gate tornarà a comprovar l'accés i substituirà el panell.
      if (error.accessLost) AdminScope.maybeOf(context)?.onAccessLost();
      setState(() {
        _loading = false;
        _loadingMore = false;
        if (more || silent) {
          _showMessage(AppLocalizations.of(context).adminUsersLoadError);
        } else {
          _error = error;
        }
      });
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(
      widget.searchDebounce ?? const Duration(milliseconds: 350),
      _load,
    );
    setState(() {}); // Mostra o amaga el botó d'esborrar.
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    _load();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _act(AdminUser user, _UserAction action) async {
    final strings = AppLocalizations.of(context);
    final name = user.displayName;
    final text = await switch (action) {
      _UserAction.block => showAdminTextDialog(
        context,
        icon: Icons.block,
        destructive: true,
        title: strings.adminBlockTitle(name),
        message: strings.adminBlockMessage,
        fieldLabel: strings.adminReasonLabel,
        confirmLabel: strings.adminActionBlock,
        maxLength: adminReasonMaxLength,
      ),
      _UserAction.unblock => showAdminTextDialog(
        context,
        icon: Icons.lock_open,
        title: strings.adminUnblockTitle(name),
        message: strings.adminUnblockMessage,
        fieldLabel: strings.adminReasonLabel,
        confirmLabel: strings.adminActionUnblock,
        maxLength: adminReasonMaxLength,
      ),
      _UserAction.warn => showAdminTextDialog(
        context,
        icon: Icons.campaign_outlined,
        title: strings.adminWarnTitle(name),
        message: strings.adminWarnMessage,
        fieldLabel: strings.adminWarningTextLabel,
        confirmLabel: strings.adminSend,
        maxLength: adminWarningMaxLength,
      ),
    };
    if (text == null || !mounted) return;

    setState(() => _busy.add(user.id));
    late String message;
    var statusChanged = false;
    try {
      switch (action) {
        case _UserAction.block:
          await _api.blockUser(user.id, reason: text);
          message = strings.adminBlockedDone(name);
          statusChanged = true;
        case _UserAction.unblock:
          await _api.unblockUser(user.id, reason: text);
          message = strings.adminUnblockedDone(name);
          statusChanged = true;
        case _UserAction.warn:
          await _api.sendWarning(user.id, text: text);
          message = strings.adminWarningSent(name);
      }
    } on AdminApiException catch (error) {
      if (!mounted) return;
      if (error.accessLost) {
        AdminScope.maybeOf(context)?.onAccessLost();
        return;
      }
      (message, statusChanged) = _actionError(strings, error);
    } finally {
      if (mounted) setState(() => _busy.remove(user.id));
    }
    // La resposta pot arribar després de sortir del panell o tancar la sessió.
    if (!mounted) return;
    _showMessage(message);
    // L'estat del compte ha canviat (o ja havia canviat): es torna a demanar la
    // consulta actual perquè el filtre i el recompte reflecteixin l'estat real.
    if (statusChanged) await _load(silent: true);
  }

  /// Missatge d'un error d'acció i si l'estat de l'usuari al backend no és el
  /// que mostra el llistat (un altre administrador s'hi ha avançat o el compte
  /// ja no existeix): llavors cal tornar a carregar la consulta.
  (String, bool) _actionError(
    AppLocalizations strings,
    AdminApiException error,
  ) {
    return switch (error.code) {
      'USER_ALREADY_BLOCKED' => (strings.adminAlreadyBlocked, true),
      'USER_NOT_BLOCKED' => (strings.adminNotBlocked, true),
      'CANNOT_BLOCK_ADMIN' => (strings.adminCannotBlockAdmin, false),
      _ when error.statusCode == 404 => (strings.adminUserNotFound, true),
      _ => (strings.adminActionError, false),
    };
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: TextField(
                  key: const Key('admin-users-search'),
                  controller: _search,
                  onChanged: _onSearchChanged,
                  onSubmitted: (_) {
                    _debounce?.cancel();
                    _load();
                  },
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: strings.adminUsersSearchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: strings.adminCancel,
                            onPressed: _clearSearch,
                            icon: const Icon(Icons.clear),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              SegmentedButton<_StatusFilter>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _StatusFilter.all,
                    label: Text(strings.adminUsersFilterAll),
                  ),
                  ButtonSegment(
                    value: _StatusFilter.active,
                    label: Text(strings.adminUsersFilterActive),
                  ),
                  ButtonSegment(
                    value: _StatusFilter.blocked,
                    label: Text(strings.adminUsersFilterBlocked),
                  ),
                ],
                selected: {_filter},
                onSelectionChanged: (selection) {
                  setState(() => _filter = selection.first);
                  _load();
                },
              ),
            ],
          ),
        ),
        if (_lastPage case final page? when !_loading && _error == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                strings.adminUsersTotal(page.total),
                style: const TextStyle(color: CaliuColors.textMuted),
              ),
            ),
          ),
        Expanded(child: _body(strings)),
      ],
    );
  }

  Widget _body(AppLocalizations strings) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return CenteredMessage(
        key: const Key('admin-users-error'),
        icon: Icons.cloud_off_outlined,
        title: strings.adminUsersLoadError,
        action: OutlinedButton.icon(
          onPressed: _load,
          icon: const Icon(Icons.refresh),
          label: Text(strings.adminRetry),
        ),
      );
    }
    if (_users.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: CenteredMessage(
          key: const Key('admin-users-empty'),
          icon: Icons.person_search_outlined,
          title: strings.adminUsersEmpty,
        ),
      );
    }
    final hasMore = _lastPage?.hasMore ?? false;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
        itemCount: _users.length + (hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == _users.length) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: _loadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton(
                        key: const Key('admin-users-more'),
                        onPressed: () => _load(more: true),
                        child: Text(strings.adminLoadMore),
                      ),
              ),
            );
          }
          final user = _users[index];
          return AdminUserTile(
            key: ValueKey('admin-user-${user.id}'),
            user: user,
            busy: _busy.contains(user.id),
            onWarn: () => _act(user, _UserAction.warn),
            onBlock: user.isAdmin ? null : () => _act(user, _UserAction.block),
            onUnblock: () => _act(user, _UserAction.unblock),
            onHistory: () =>
                AdminUserHistoryScreen.open(context, user, api: _api),
          );
        },
      ),
    );
  }
}

/// Fila d'un usuari al llistat del panell, amb el seu estat i les accions.
class AdminUserTile extends StatelessWidget {
  const AdminUserTile({
    super.key,
    required this.user,
    required this.onWarn,
    required this.onBlock,
    required this.onUnblock,
    this.onHistory,
    this.busy = false,
  });

  final AdminUser user;
  final bool busy;
  final VoidCallback onWarn;

  /// Null si no es pot bloquejar (administradors).
  final VoidCallback? onBlock;
  final VoidCallback onUnblock;

  /// Obre l'historial de moderació de l'usuari (tasca #338).
  final VoidCallback? onHistory;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final name = user.username ?? user.email;
    final initial = name.isEmpty ? '?' : name.characters.first;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: user.isBlocked
            ? CaliuColors.red.withValues(alpha: 0.15)
            : CaliuColors.beigeCard,
        foregroundColor: user.isBlocked ? CaliuColors.red : CaliuColors.maroon,
        child: Text(initial.toUpperCase()),
      ),
      title: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            user.username == null
                ? strings.adminUserUnnamed
                : '@${user.username}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          _StatusBadge(blocked: user.isBlocked),
          if (user.isAdmin)
            _Badge(
              label: strings.adminUserRoleAdmin,
              color: CaliuColors.maroonAccent,
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(user.email),
          if (user.isBlocked && (user.blockReason?.isNotEmpty ?? false))
            Text(
              strings.adminUserBlockedReason(user.blockReason!),
              style: const TextStyle(color: CaliuColors.red),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
      trailing: busy
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : PopupMenuButton<VoidCallback>(
              key: ValueKey('admin-user-actions-${user.id}'),
              tooltip: strings.adminUserActions,
              onSelected: (action) => action(),
              itemBuilder: (context) => [
                if (onHistory case final history?)
                  PopupMenuItem(
                    value: history,
                    child: ListTile(
                      leading: const Icon(Icons.history),
                      title: Text(strings.adminActionHistory),
                    ),
                  ),
                PopupMenuItem(
                  value: onWarn,
                  child: ListTile(
                    leading: const Icon(Icons.campaign_outlined),
                    title: Text(strings.adminActionWarn),
                  ),
                ),
                if (user.isBlocked)
                  PopupMenuItem(
                    value: onUnblock,
                    child: ListTile(
                      leading: const Icon(Icons.lock_open),
                      title: Text(strings.adminActionUnblock),
                    ),
                  )
                else if (onBlock case final block?)
                  PopupMenuItem(
                    value: block,
                    child: ListTile(
                      leading: const Icon(Icons.block, color: CaliuColors.red),
                      title: Text(
                        strings.adminActionBlock,
                        style: const TextStyle(color: CaliuColors.red),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.blocked});

  final bool blocked;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return _Badge(
      label: blocked
          ? strings.adminUserStatusBlocked
          : strings.adminUserStatusActive,
      color: blocked ? CaliuColors.red : const Color(0xFF2E7D32),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

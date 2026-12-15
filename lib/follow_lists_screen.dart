import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/users_api.dart';
import 'public_profile_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/user_avatar.dart';

/// Which list opens first in [FollowListsScreen].
enum FollowList { followers, following }

/// Navigable follower and following lists of a user, with the count of
/// each one (task #184, H.U #62). Tapping a user opens their public
/// profile, except the own account, which is marked as "Tu".
class FollowListsScreen extends StatefulWidget {
  const FollowListsScreen({
    super.key,
    required this.userId,
    required this.title,
    this.initialList = FollowList.followers,
    this.api,
  });

  final String userId;

  /// Bar title: the nick or, on the own profile, "El meu perfil".
  final String title;
  final FollowList initialList;

  /// By default, [createUsersApi].
  final UsersApi? api;

  @override
  State<FollowListsScreen> createState() => _FollowListsScreenState();
}

class _FollowListsScreenState extends State<FollowListsScreen> {
  late final UsersApi _api = widget.api ?? createUsersApi();

  List<PublicUser>? _followers;
  List<PublicUser>? _following;
  UsersApiException? _error;

  /// Real id of the authenticated account, so the own profile cannot be opened.
  String? _ownId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    _loadOwnId();
    try {
      final results = await Future.wait([
        _api.fetchFollowers(widget.userId),
        _api.fetchFollowing(widget.userId),
      ]);
      if (!mounted) return;
      setState(() {
        _followers = results[0];
        _following = results[1];
      });
    } on UsersApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = const UsersApiException('i18n.followListLoadError'),
      );
    }
  }

  /// The own account lists cannot contain it: no need to look it up.
  Future<void> _loadOwnId() async {
    if (widget.userId == ownProfileId || _ownId != null) return;
    try {
      final id = await _api.fetchOwnUserId();
      if (mounted) setState(() => _ownId = id);
    } catch (_) {
      // Without the id, the own profile would open like any other.
    }
  }

  Future<void> _openProfile(PublicUser user) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PublicProfileScreen(
          username: user.username,
          initialUser: user,
          api: widget.api,
        ),
      ),
    );
    // On returning, they may have been followed or unfollowed: refresh.
    if (mounted) await _load();
  }

  String _tabLabel(String label, List<PublicUser>? users) => users == null
      ? label
      : AppLocalizations.of(context).followListCount(label, users.length);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialList.index,
      child: Scaffold(
        backgroundColor: CaliuColors.beige,
        appBar: AppBar(
          backgroundColor: CaliuColors.maroonDeep,
          foregroundColor: Colors.white,
          title: Text(widget.title),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: CaliuColors.redSoft,
            tabs: [
              Tab(
                text: _tabLabel(
                  AppLocalizations.of(context).followListFollowers,
                  _followers,
                ),
              ),
              Tab(
                text: _tabLabel(
                  AppLocalizations.of(context).followListFollowing,
                  _following,
                ),
              ),
            ],
          ),
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final error = _error;
    if (error != null) {
      return _Message(
        icon: error.isNotFound ? Icons.person_off_outlined : Icons.cloud_off,
        title: localizeMessage(AppLocalizations.of(context), error.message),
        action: error.isNotFound
            ? null
            : FilledButton(
                onPressed: _load,
                style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
                child: Text(AppLocalizations.of(context).followListRetry),
              ),
      );
    }

    final followers = _followers;
    final following = _following;
    if (followers == null || following == null) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }

    return TabBarView(
      children: [
        _UserList(
          users: followers,
          emptyText: AppLocalizations.of(context).followListNoFollowers,
          ownId: _ownId,
          onRefresh: _load,
          onTap: _openProfile,
        ),
        _UserList(
          users: following,
          emptyText: AppLocalizations.of(context).followListNoFollowing,
          ownId: _ownId,
          onRefresh: _load,
          onTap: _openProfile,
        ),
      ],
    );
  }
}

class _UserList extends StatelessWidget {
  const _UserList({
    required this.users,
    required this.emptyText,
    required this.onRefresh,
    required this.onTap,
    this.ownId,
  });

  final List<PublicUser> users;
  final String emptyText;

  /// Id of the authenticated account: its row opens no profile.
  final String? ownId;
  final Future<void> Function() onRefresh;
  final ValueChanged<PublicUser> onTap;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: CaliuColors.red,
      onRefresh: onRefresh,
      child: users.isEmpty
          ? LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: _Message(icon: Icons.group_outlined, title: emptyText),
                ),
              ),
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: users.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, indent: 72),
              itemBuilder: (context, index) {
                final user = users[index];
                final isMe = user.id == ownId;
                return ListTile(
                  key: ValueKey(user.id),
                  leading: UserAvatar(
                    username: user.username,
                    avatarUrl: user.avatarUrl,
                    // The whole row opens the profile (and refreshes on
                    // returning).
                    openProfileOnTap: false,
                  ),
                  title: Text(
                    user.username,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: CaliuColors.maroonDeep,
                    ),
                  ),
                  subtitle: isMe
                      ? Text(AppLocalizations.of(context).followListYou)
                      : user.isFollowing
                      ? Text(AppLocalizations.of(context).followListYouFollow)
                      : null,
                  trailing: isMe
                      ? null
                      : const Icon(
                          Icons.chevron_right,
                          color: CaliuColors.textMuted,
                        ),
                  onTap: isMe ? null : () => onTap(user),
                );
              },
            ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, this.action});

  final IconData icon;
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: CaliuColors.textMuted),
            const SizedBox(height: 16),
            Text(
              localizeMessage(AppLocalizations.of(context), title),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: CaliuColors.maroonDeep,
              ),
            ),
            if (action case final action?) ...[
              const SizedBox(height: 20),
              action,
            ],
          ],
        ),
      ),
    );
  }
}

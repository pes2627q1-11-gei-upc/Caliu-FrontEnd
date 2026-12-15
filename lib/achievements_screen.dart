import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/achievement_texts.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/achievements_api.dart';
import 'login_screen.dart';
import 'theme/caliu_colors.dart';

/// Full catalog of achievements with the user's progress (task #177,
/// H.U #59): count, medals with a progress bar and, in grey, those that
/// have not been unlocked yet.
///
/// The backend updates the progress on each check-in (H.U #18). The screen
/// requests it again (task #251) on pull-to-refresh, with the
/// «Actualitza» button and when the app comes back to the foreground. If a
/// refresh fails, the medals already shown are kept and a SnackBar warns about
/// it.
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key, this.api, this.loginBuilder});

  /// By default, [createAchievementsApi].
  final AchievementsApi? api;

  /// For tests; by default, the app's login screen.
  final WidgetBuilder? loginBuilder;

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen>
    with WidgetsBindingObserver {
  late final AchievementsApi _api = widget.api ?? createAchievementsApi();

  List<Achievement>? _achievements;
  AchievementsApiException? _error;
  bool _refreshing = false;

  /// Only the response of the last request is applied.
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Task #251: when returning to the app (e.g. after a check-in) the
  /// progress is reloaded.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    final hadData = _achievements != null && _error == null;
    setState(() {
      _refreshing = hadData;
      if (!hadData) _error = null;
    });
    AchievementsApiException? failure;
    List<Achievement>? achievements;
    try {
      achievements = await _api.fetchAchievements();
    } on AchievementsApiException catch (e) {
      failure = e;
    } catch (_) {
      failure = const AchievementsApiException('i18n.achievementsLoadError');
    }
    if (!mounted || requestId != _requestId) return;

    // A failed refresh does not hide the progress already shown, unless the
    // session has expired: then the user must sign in again.
    if (failure != null && hadData && !failure.isUnauthorized) {
      setState(() => _refreshing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizeMessage(AppLocalizations.of(context), failure.message),
          ),
        ),
      );
      return;
    }
    setState(() {
      _refreshing = false;
      _error = failure;
      if (achievements != null) _achievements = achievements;
    });
  }

  Future<void> _login() async {
    final builder = widget.loginBuilder;
    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => builder != null
            ? builder(context)
            : LoginScreen(
                notice: AppLocalizations.of(context).achievementsLoginNotice,
              ),
      ),
    );
    if (loggedIn == true) await _load();
  }

  void _showDetail(Achievement achievement) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: CaliuColors.beigeCard,
      builder: (context) => _AchievementDetail(achievement: achievement),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Text(AppLocalizations.of(context).achievementsTitle),
        actions: [
          IconButton(
            key: const Key('achievements-refresh'),
            tooltip: AppLocalizations.of(context).achievementsRefresh,
            onPressed: _refreshing ? null : _load,
            icon: _refreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final error = _error;
    if (error != null) {
      return _Message(
        icon: error.isUnauthorized ? Icons.lock_outline : Icons.cloud_off,
        title: error.isUnauthorized
            ? AppLocalizations.of(context).achievementsLoginTitle
            : localizeMessage(AppLocalizations.of(context), error.message),
        action: error.isUnauthorized
            ? FilledButton.icon(
                onPressed: _login,
                icon: const Icon(Icons.login),
                label: Text(AppLocalizations.of(context).achievementsSignIn),
                style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
              )
            : FilledButton(
                onPressed: _load,
                style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
                child: Text(AppLocalizations.of(context).achievementsRetry),
              ),
      );
    }

    final achievements = _achievements;
    if (achievements == null) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }
    if (achievements.isEmpty) {
      return _Message(
        icon: Icons.emoji_events_outlined,
        title: AppLocalizations.of(context).achievementsEmpty,
      );
    }

    final unlocked = achievements.where((a) => a.unlocked).length;
    return RefreshIndicator(
      color: CaliuColors.red,
      onRefresh: _load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _Summary(unlocked: unlocked, total: achievements.length),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: achievements.length,
              itemBuilder: (context, index) {
                final achievement = achievements[index];
                return _MedalCard(
                  key: ValueKey(achievement.id),
                  achievement: achievement,
                  onTap: () => _showDetail(achievement),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon of each medal according to the key sent by the server.
IconData achievementIcon(String key) => switch (key) {
  'steps' => Icons.directions_walk,
  'explore' => Icons.explore,
  'museum' => Icons.museum,
  'fair' => Icons.storefront,
  'favorite' => Icons.favorite,
  'people' => Icons.groups,
  _ => Icons.emoji_events,
};

/// "3/5" or, if already unlocked, "Aconseguida".
String achievementProgressLabel(
  Achievement achievement, {
  AppLocalizations? strings,
}) {
  strings ??= defaultAppLocalizations;
  return achievement.unlocked
      ? strings.achievementsUnlocked
      : strings.achievementsFraction(achievement.progress, achievement.target);
}

class _Summary extends StatelessWidget {
  const _Summary({required this.unlocked, required this.total});

  final int unlocked;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        color: CaliuColors.maroon,
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)
                    .achievementsCollection(unlocked, total),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                unlocked == total
                    ? AppLocalizations.of(context).achievementsComplete
                    : AppLocalizations.of(context).achievementsKeepGoing,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  key: const Key('collection-progress'),
                  value: total == 0 ? 0 : unlocked / total,
                  minHeight: 8,
                  color: CaliuColors.redSoft,
                  backgroundColor: Colors.white24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedalCard extends StatelessWidget {
  const _MedalCard({super.key, required this.achievement, required this.onTap});

  final Achievement achievement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement.unlocked;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Medal(achievement: achievement, radius: 34),
              const SizedBox(height: 10),
              Text(
                achievementTitle(achievement, AppLocalizations.of(context)),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: unlocked
                      ? CaliuColors.maroonDeep
                      : CaliuColors.textMuted,
                ),
              ),
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: achievement.fraction,
                  minHeight: 6,
                  color: unlocked ? CaliuColors.red : Colors.grey,
                  backgroundColor: Colors.grey.shade200,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                achievementProgressLabel(
                  achievement,
                  strings: AppLocalizations.of(context),
                ),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: unlocked ? CaliuColors.red : CaliuColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular medal: in color if unlocked, in grey if not.
class Medal extends StatelessWidget {
  const Medal({super.key, required this.achievement, this.radius = 30});

  final Achievement achievement;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement.unlocked;
    return Semantics(
      label: unlocked
          ? AppLocalizations.of(context).achievementsMedalUnlocked
          : AppLocalizations.of(context).achievementsMedalLocked,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: unlocked ? CaliuColors.red : Colors.grey.shade300,
        foregroundColor: unlocked ? Colors.white : Colors.grey.shade600,
        child: Icon(achievementIcon(achievement.icon), size: radius),
      ),
    );
  }
}

class _AchievementDetail extends StatelessWidget {
  const _AchievementDetail({required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Medal(achievement: achievement, radius: 44),
            const SizedBox(height: 16),
            Text(
              achievementTitle(achievement, AppLocalizations.of(context)),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: CaliuColors.maroonDeep,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              achievementDescription(achievement, AppLocalizations.of(context)),
              textAlign: TextAlign.center,
              style: const TextStyle(color: CaliuColors.textMuted),
            ),
            const SizedBox(height: 16),
            Text(
              achievement.unlocked
                  ? AppLocalizations.of(context).achievementsUnlockedExclamation
                  : AppLocalizations.of(context).achievementsProgress(
                      achievement.progress,
                      achievement.target,
                    ),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: CaliuColors.red,
              ),
            ),
          ],
        ),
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

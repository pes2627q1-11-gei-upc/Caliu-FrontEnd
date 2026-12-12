import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/event.dart';
import 'data/event_when.dart';
import 'data/users_api.dart';
import 'event_detail_screen.dart';
import 'follow_lists_screen.dart';
import 'login_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/event_list_tile.dart';
import 'widgets/user_avatar.dart';

/// Perfil públic d'un altre usuari (tasca #179, H.U #60): avatar, nick,
/// recomptes de seguidors i els seus preferits, amb el botó Seguir (tasca
/// #182, H.U #61). No mostra cap dada privada com l'email.
class PublicProfileScreen extends StatefulWidget {
  const PublicProfileScreen({
    super.key,
    required this.username,
    this.initialUser,
    this.api,
    this.loginBuilder,
  });

  final String username;

  /// Dades que ja es tenen (p. ex. de la llista on s'ha tocat l'avatar), per
  /// mostrar alguna cosa mentre es carrega el perfil.
  final PublicUser? initialUser;

  /// Per defecte, [createUsersApi].
  final UsersApi? api;

  /// Per als tests; per defecte, la pantalla de login de l'app.
  final WidgetBuilder? loginBuilder;

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  late final UsersApi _api = widget.api ?? createUsersApi();

  late PublicUser? _user = widget.initialUser;
  UsersApiException? _error;
  bool _loading = true;

  /// Les dades de [widget.initialUser] no porten el recompte: només es
  /// mostra quan arriba el perfil del servidor.
  bool _fetched = false;

  /// Hi ha una petició de seguir / deixar de seguir en curs.
  bool _followPending = false;

  /// Recomptes de seguidors i seguits (H.U #62). Null mentre es carreguen o
  /// si no s'han pogut carregar.
  int? _followersCount;
  int? _followingCount;

  /// Invalida els recomptes demanats abans de seguir o deixar de seguir: si
  /// arribessin després, en trepitjarien el canvi.
  int _countsRequestId = 0;

  /// Preferits de l'usuari. Null mentre es carreguen.
  List<Event>? _favorites;
  bool _favoritesFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await _api.fetchPublicProfile(widget.username);
      if (!mounted) return;
      setState(() {
        _user = user;
        _fetched = true;
        _loading = false;
      });
      await Future.wait([_loadCounts(user.id), _loadFavorites(user.id)]);
    } on UsersApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = const UsersApiException('i18n.publicLoadError');
        _loading = false;
      });
    }
  }

  /// El recompte es calcula a partir de les llistes, perquè coincideixi
  /// sempre amb el nombre d'elements que es veuran en obrir-les.
  Future<void> _loadCounts(String userId) async {
    final requestId = ++_countsRequestId;
    try {
      final results = await Future.wait([
        _api.fetchFollowers(userId),
        _api.fetchFollowing(userId),
      ]);
      if (!mounted || requestId != _countsRequestId) return;
      setState(() {
        _followersCount = results[0].length;
        _followingCount = results[1].length;
      });
    } catch (_) {
      // Els recomptes són secundaris: si fallen, no es mostren.
    }
  }

  Future<void> _loadFavorites(String userId) async {
    try {
      final favorites = await _api.fetchUserFavorites(userId);
      if (!mounted) return;
      setState(() {
        _favorites = favorites;
        _favoritesFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _favoritesFailed = true);
    }
  }

  void _openEvent(Event event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            EventDetailScreen(eventId: event.id, initialEvent: event),
      ),
    );
  }

  Future<void> _openFollowLists(FollowList list) async {
    final user = _user;
    if (user == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FollowListsScreen(
          userId: user.id,
          title: '@${user.username}',
          initialList: list,
          api: widget.api,
        ),
      ),
    );
    if (mounted) await _load();
  }

  /// Seguir o deixar de seguir, amb canvi optimista: el botó canvia a
  /// l'instant i, si la petició falla, torna a l'estat anterior.
  Future<void> _toggleFollow() async {
    final user = _user;
    if (user == null || _followPending) return;
    final messenger = ScaffoldMessenger.of(context);
    final wasFollowing = user.isFollowing;
    // Un recompte que encara no ha arribat ja no inclouria aquest canvi.
    ++_countsRequestId;
    setState(() {
      _followPending = true;
      _user = user.copyWith(isFollowing: !wasFollowing);
      // Jo passo a ser (o deixo de ser) un dels seus seguidors.
      if (_followersCount case final count?) {
        _followersCount = count + (wasFollowing ? -1 : 1);
      }
    });
    try {
      if (wasFollowing) {
        await _api.unfollow(user.id);
      } else {
        await _api.follow(user.id);
      }
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              wasFollowing
                  ? AppLocalizations.of(context).publicUnfollowed(user.username)
                  : AppLocalizations.of(context).publicFollowed(user.username),
            ),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _user = _user?.copyWith(isFollowing: wasFollowing);
        if (_followersCount case final count?) {
          _followersCount = count + (wasFollowing ? 1 : -1);
        }
      });
      final message = e is UsersApiException
          ? e.message
          : 'i18n.publicFollowError';
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              localizeMessage(AppLocalizations.of(context), message),
            ),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _followPending = false);
        // El servidor té l'última paraula sobre els recomptes.
        _loadCounts(user.id);
      }
    }
  }

  Future<void> _login() async {
    final builder = widget.loginBuilder;
    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => builder != null
            ? builder(context)
            : LoginScreen(
                notice: AppLocalizations.of(context).publicLoginNotice,
              ),
      ),
    );
    if (loggedIn == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Text('@${widget.username}'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final error = _error;
    if (error != null) {
      if (error.isUnauthorized) {
        return _Message(
          icon: Icons.lock_outline,
          title: AppLocalizations.of(context).publicLoginTitle,
          action: FilledButton.icon(
            onPressed: _login,
            icon: const Icon(Icons.login),
            label: Text(AppLocalizations.of(context).publicSignIn),
            style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          ),
        );
      }
      if (error.isNotFound) {
        return _Message(
          icon: Icons.person_off_outlined,
          title: AppLocalizations.of(context).publicNotFound,
          subtitle: AppLocalizations.of(context).publicNotFoundBody,
        );
      }
      return _Message(
        icon: Icons.cloud_off,
        title: localizeMessage(AppLocalizations.of(context), error.message),
        action: FilledButton(
          onPressed: _load,
          style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          child: Text(AppLocalizations.of(context).publicRetry),
        ),
      );
    }

    final user = _user;
    if (user == null) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
      children: [
        if (_loading)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: LinearProgressIndicator(
              color: CaliuColors.red,
              backgroundColor: CaliuColors.beige,
            ),
          ),
        Center(
          child: UserAvatar(
            username: user.username,
            avatarUrl: user.avatarUrl,
            radius: 56,
            // Ja som al seu perfil: tocar l'avatar no ha de tornar a obrir-lo.
            openProfileOnTap: false,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          user.username,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: CaliuColors.maroonDeep,
          ),
        ),
        if (_fetched) ...[
          const SizedBox(height: 16),
          Center(
            child: _FollowButton(
              following: user.isFollowing,
              pending: _followPending,
              onPressed: _toggleFollow,
            ),
          ),
          if (_followersCount != null && _followingCount != null) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _CountButton(
                  key: const Key('followers-count'),
                  count: _followersCount!,
                  label: AppLocalizations.of(context)
                      .publicFollowersNoun(_followersCount!),
                  onTap: () => _openFollowLists(FollowList.followers),
                ),
                const SizedBox(width: 24),
                _CountButton(
                  key: const Key('following-count'),
                  count: _followingCount!,
                  label: AppLocalizations.of(context)
                      .publicFollowingNoun(_followingCount!),
                  onTap: () => _openFollowLists(FollowList.following),
                ),
              ],
            ),
          ],
        ],
        if (_fetched) ...[
          const SizedBox(height: 28),
          Text(
            AppLocalizations.of(context).publicFavoritesTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: CaliuColors.maroon,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ..._favoritesSection(),
        ],
      ],
    );
  }

  List<Widget> _favoritesSection() {
    final strings = AppLocalizations.of(context);
    if (_favoritesFailed) {
      return [_mutedText(strings.publicFavoritesError)];
    }
    final favorites = _favorites;
    if (favorites == null) {
      return const [
        Center(child: CircularProgressIndicator(color: CaliuColors.red)),
      ];
    }
    if (favorites.isEmpty) return [_mutedText(strings.publicFavoritesEmpty)];
    final now = DateTime.now();
    return [
      for (final event in upcomingFirst(favorites, now))
        Padding(
          key: ValueKey('public-favorite-${event.id}'),
          padding: const EdgeInsets.only(bottom: 10),
          child: EventListTile(
            event: event,
            subtitle: [
              previewWhen(event, now, strings: strings),
              if (event.shortPlace.isNotEmpty) event.shortPlace,
            ].join(' · '),
            finished: eventHasEnded(event, now),
            onTap: () => _openEvent(event),
          ),
        ),
    ];
  }

  Widget _mutedText(String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(color: CaliuColors.textMuted),
  );
}

/// "Seguir" (ple) o "Seguint" (contornejat). Tornar-lo a tocar deixa de
/// seguir.
class _FollowButton extends StatelessWidget {
  const _FollowButton({
    required this.following,
    required this.pending,
    required this.onPressed,
  });

  final bool following;
  final bool pending;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final onTap = pending ? null : onPressed;
    if (following) {
      return OutlinedButton.icon(
        key: const Key('follow-button'),
        onPressed: onTap,
        icon: const Icon(Icons.check),
        label: Text(AppLocalizations.of(context).publicFollowing),
        style: OutlinedButton.styleFrom(
          foregroundColor: CaliuColors.maroon,
          side: const BorderSide(color: CaliuColors.maroon),
          minimumSize: const Size(160, 44),
        ),
      );
    }
    return FilledButton.icon(
      key: const Key('follow-button'),
      onPressed: onTap,
      icon: const Icon(Icons.person_add_alt_1),
      label: Text(AppLocalizations.of(context).publicFollow),
      style: FilledButton.styleFrom(
        backgroundColor: CaliuColors.red,
        minimumSize: const Size(160, 44),
      ),
    );
  }
}

/// Recompte tocable ("3 seguidors") que obre la llista corresponent.
class _CountButton extends StatelessWidget {
  const _CountButton({
    super.key,
    required this.count,
    required this.label,
    required this.onTap,
  });

  final int count;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          children: [
            Text(
              localizedNumber(count, AppLocalizations.of(context)),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: CaliuColors.maroonDeep,
              ),
            ),
            Text(label, style: const TextStyle(color: CaliuColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

/// "Cap acte compartit", "1 acte compartit" o "N actes compartits".
String sharedEventsLabel(int count, {AppLocalizations? strings}) =>
    (strings ?? defaultAppLocalizations).publicSharedEvents(
      count <= 0 ? 0 : count,
    );

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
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
            if (subtitle case final subtitle?) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: CaliuColors.textMuted),
              ),
            ],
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

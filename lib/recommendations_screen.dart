import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import 'data/auth_session.dart';
import 'data/event.dart';
import 'data/locale_controller.dart';
import 'data/favorites_controller.dart';
import 'data/recommendations_api.dart';
import 'data/recommendations_location.dart';
import 'data/user_data_sync.dart';
import 'event_detail_screen.dart';
import 'login_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/centered_message.dart';
import 'widgets/recommendation_card.dart';

export 'data/recommendations_location.dart' show RecommendationsLocation;

/// «Per a tu» tab (H.U #8, task #122): events recommended according to
/// the user's favorites, preferences and location.
///
/// It does not show events that are already favorites: the backend excludes
/// those it has saved, and here those of [FavoritesController] are also
/// filtered so that, when marking one, it disappears instantly without waiting
/// for the response. When the favorites change the recommendations are
/// requested again (task #160).
class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({
    super.key,
    this.api,
    this.session,
    this.favorites,
    this.locate,
    this.isActive = true,
    this.refreshDelay = const Duration(milliseconds: 600),
    this.loginBuilder,
  });

  /// By default, [RecommendationsApi].
  final RecommendationsApi? api;

  /// By default, [AuthSession].
  final AuthSessionStore? session;

  /// By default, [FavoritesController.shared].
  final FavoritesController? favorites;

  /// Location to sort by proximity. By default, the GPS one if there is already
  /// permission (without asking for it); null if it cannot be obtained.
  final Future<RecommendationsLocation?> Function()? locate;

  /// Whether the tab is the visible one. Nothing is loaded until it is for
  /// the first time (the `IndexedStack` mounts all the tabs when opening
  /// the app) and, when returning to it, it reloads in the background.
  final bool isActive;

  /// Wait before requesting the recommendations again when the
  /// favorites change, to group several consecutive taps.
  final Duration refreshDelay;

  /// For tests; by default, the app's login screen.
  final WidgetBuilder? loginBuilder;

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  late final RecommendationsApi _api = widget.api ?? RecommendationsApi();
  late final AuthSessionStore _session = widget.session ?? AuthSession();
  late final FavoritesController _favorites =
      widget.favorites ?? FavoritesController.shared;

  List<Event> _events = const [];
  bool _loading = false;
  bool _loadedOnce = false;
  bool _needsLogin = false;
  bool _usedLocation = false;
  String? _error;
  int _request = 0;
  Timer? _refreshTimer;
  Set<String> _favoriteIds = {};

  final LocaleController _locales = LocaleController.shared;

  @override
  void initState() {
    super.initState();
    _locales.addListener(_localeChanged);
    _favoriteIds = _currentFavoriteIds();
    _favorites.addListener(_favoritesChanged);
    if (widget.isActive) _load();
  }

  @override
  void didUpdateWidget(RecommendationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _loadedOnce ? _load(quiet: true) : _load();
    }
  }

  @override
  void dispose() {
    _locales.removeListener(_localeChanged);
    _refreshTimer?.cancel();
    _favorites.removeListener(_favoritesChanged);
    super.dispose();
  }

  void _localeChanged() {
    if (!mounted || !widget.isActive) return;
    _refreshTimer?.cancel();
    _load();
  }

  Set<String> _currentFavoriteIds() =>
      _favorites.favorites.map((event) => event.id).toSet();

  /// Already marked favorites are not recommended.
  List<Event> get _visible =>
      _events.where((event) => !_favorites.isFavorite(event.id)).toList();

  /// Task #160: the marked event disappears instantly (the filter of
  /// [_visible]) and, shortly after, the recommendations are requested again.
  /// If the tab is not visible, it will reload when returning to it.
  void _favoritesChanged() {
    if (!mounted) return;
    final ids = _currentFavoriteIds();
    final changed =
        ids.length != _favoriteIds.length || !ids.containsAll(_favoriteIds);
    _favoriteIds = ids;
    setState(() {});
    if (!changed || _needsLogin || !_loadedOnce || !widget.isActive) return;
    _refreshTimer?.cancel();
    _refreshTimer = Timer(widget.refreshDelay, () => _load(quiet: true));
  }

  /// [quiet]: background reload, without hiding the current list. If
  /// it fails, the list is kept and a SnackBar warns about it.
  Future<void> _load({bool quiet = false}) async {
    final request = ++_request;
    _loadedOnce = true;
    final background = quiet && _events.isNotEmpty;
    if (!background) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    String? token;
    try {
      token = await _session.readToken();
      if (!mounted || request != _request) return;
      if (token == null || token.isEmpty) {
        _showLogin();
        return;
      }

      final position = await _position();
      if (!mounted || request != _request) return;
      final page = await _api.fetchRecommendations(
        token: token,
        lat: position?.lat,
        lng: position?.lng,
      );
      if (!mounted || request != _request) return;
      setState(() {
        _events = page.items;
        _usedLocation = position != null;
        _needsLogin = false;
        _loading = false;
        _error = null;
      });
    } on RecommendationsApiException catch (e) {
      if (!mounted || request != _request) return;
      if (e.isUnauthorized) {
        await _expireSession(token);
        return;
      }
      _showError(e.message, background: background);
    } catch (_) {
      // E.g. if secure storage fails: it never stays loading.
      if (!mounted || request != _request) return;
      _showError('i18n.recommendationsLoadError', background: background);
    }
  }

  void _showLogin() {
    setState(() {
      _needsLogin = true;
      _events = const [];
      _loading = false;
      _error = null;
    });
  }

  void _showError(String message, {required bool background}) {
    setState(() {
      _loading = false;
      if (!background) _error = message;
    });
    if (background) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(localizeMessage(AppLocalizations.of(context), message)),
        ),
      );
    }
  }

  /// Expired token: the session is closed (as Profile and Preferences do) and
  /// the user is asked to sign in again. It is only deleted if it is the same
  /// one that failed.
  Future<void> _expireSession(String? token) async {
    try {
      if (token != null && await _session.readToken() == token) {
        await _session.clear();
      }
    } catch (_) {
      // Even if storage fails, the screen asks to sign in.
    }
    _favorites.clear();
    if (mounted) _showLogin();
  }

  Future<RecommendationsLocation?> _position() async {
    try {
      final locate = widget.locate ?? recommendationsLocationIfAllowed;
      return await locate().timeout(const Duration(seconds: 6));
    } catch (_) {
      return null;
    }
  }

  Future<void> _login() async {
    final builder = widget.loginBuilder;
    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => builder != null
            ? builder(context)
            : LoginScreen(
                notice: AppLocalizations.of(context).recommendationsLoginNotice,
              ),
      ),
    );
    if (loggedIn == true && mounted) {
      await UserDataSync.reloadFavorites(_favorites);
      // Loading the favorites may schedule a refresh: we are already loading
      // now.
      _refreshTimer?.cancel();
      if (mounted) await _load();
    }
  }

  void _openDetail(Event event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EventDetailScreen(
          eventId: event.id,
          initialEvent: event,
          favorites: _favorites,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroon,
        foregroundColor: Colors.white,
        title: Text(AppLocalizations.of(context).recommendationsTitle),
      ),
      body: Column(
        children: [
          if (!_needsLogin)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _loading
                          ? AppLocalizations.of(context).recommendationsLoading
                          : _error != null || !_loadedOnce
                          ? ''
                          : AppLocalizations.of(context)
                                .recommendationsCount(visible.length),
                      key: const ValueKey('recommendations-count'),
                      style: const TextStyle(
                        color: CaliuColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _loading ? null : () => _load(quiet: true),
                    child: Text(
                      AppLocalizations.of(context).recommendationsRefresh,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              color: CaliuColors.red,
              onRefresh: () => _load(quiet: true),
              child: _buildBody(visible),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(List<Event> visible) {
    // Tab not visited yet: there is nothing to show (not even a spinner,
    // which would also be an endless animation while the tab is hidden).
    if (!_loadedOnce) return const SizedBox.shrink();

    if (_loading && _events.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }

    if (_needsLogin) {
      return CenteredMessage(
        icon: Icons.star_outline,
        title: AppLocalizations.of(context).recommendationsLoginTitle,
        subtitle: AppLocalizations.of(context).recommendationsLoginBody,
        action: FilledButton.icon(
          onPressed: _login,
          icon: const Icon(Icons.login),
          label: Text(AppLocalizations.of(context).recommendationsSignIn),
          style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
        ),
      );
    }

    if (_error case final error?) {
      return CenteredMessage(
        icon: Icons.cloud_off,
        title: localizeMessage(AppLocalizations.of(context), error),
        action: FilledButton(
          onPressed: () => _load(),
          style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          child: Text(AppLocalizations.of(context).recommendationsRetry),
        ),
      );
    }

    if (visible.isEmpty) {
      // With a location, the backend only searches within the activity radius.
      return CenteredMessage(
        icon: Icons.star_outline,
        title: _usedLocation
            ? AppLocalizations.of(context).recommendationsEmptyRadius
            : AppLocalizations.of(context).recommendationsEmpty,
        subtitle: _usedLocation
            ? AppLocalizations.of(context).recommendationsExpandRadius
            : AppLocalizations.of(context).recommendationsChoosePreferences,
      );
    }

    // Same card design as the Home recommendations section.
    return ListView.separated(
      key: const ValueKey('recommendations-list'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: visible.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final event = visible[index];
        return RecommendationCard(
          key: ValueKey('recommendation-${event.id}'),
          event: event,
          favorites: _favorites,
          imageHeight: RecommendationCard.wideImageHeight,
          onTap: () => _openDetail(event),
        );
      },
    );
  }
}

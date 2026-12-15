import 'package:caliu/l10n/app_localizations.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../data/auth_session.dart';
import '../data/event.dart';
import '../data/locale_controller.dart';
import '../data/favorites_controller.dart';
import '../data/recommendations_api.dart';
import '../data/recommendations_location.dart';
import '../event_detail_screen.dart';
import '../theme/caliu_colors.dart';
import 'recommendation_card.dart';

/// «Recomanacions» section of the Home page (H.U #8).
///
/// It shows a horizontal carousel with the first [maxItems] recommendations
/// and, at the end, a card leading to the «Per a tu» tab ([onSeeAll]).
///
/// It is only drawn if there are recommendations to show: without a session,
/// while loading, if it fails or if the list is empty it takes no space (the
/// «Per a tu» tab already takes care of asking for login and explaining
/// errors).
class HomeRecommendations extends StatefulWidget {
  const HomeRecommendations({
    super.key,
    required this.onSeeAll,
    this.api,
    this.session,
    this.favorites,
    this.locate,
    this.isActive = true,
    this.maxItems = defaultMaxItems,
    this.refreshDelay = const Duration(milliseconds: 600),
    this.now,
  });

  /// Opens the «Per a tu» tab with all the recommendations.
  final VoidCallback onSeeAll;

  /// By default, [RecommendationsApi].
  final RecommendationsApi? api;

  /// By default, [AuthSession].
  final AuthSessionStore? session;

  /// By default, [FavoritesController.shared].
  final FavoritesController? favorites;

  /// By default, the GPS location if there is already permission.
  final Future<RecommendationsLocation?> Function()? locate;

  /// Whether the Home tab is the visible one: it reloads when returning to it.
  final bool isActive;

  /// How many recommendations are shown in the carousel.
  final int maxItems;

  /// Wait before reloading when the favorites change.
  final Duration refreshDelay;

  /// For tests; by default, `DateTime.now()`.
  final DateTime? now;

  static const defaultMaxItems = 6;

  static const listKey = ValueKey('home-recommendations-list');
  static const seeAllKey = ValueKey('home-recommendations-see-all');
  static const seeAllCardKey = ValueKey('home-recommendations-see-all-card');

  static const _cardWidth = 270.0;
  static const _listHeight = 300.0;

  @override
  State<HomeRecommendations> createState() => _HomeRecommendationsState();
}

class _HomeRecommendationsState extends State<HomeRecommendations> {
  late final RecommendationsApi _api = widget.api ?? RecommendationsApi();
  late final AuthSessionStore _session = widget.session ?? AuthSession();
  late final FavoritesController _favorites =
      widget.favorites ?? FavoritesController.shared;

  List<Event> _events = const [];

  /// Token of the account [_events] belongs to. If the session changes, the
  /// previous one's recommendations are discarded before requesting new ones.
  String? _eventsToken;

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
  void didUpdateWidget(HomeRecommendations oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) _load();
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

  /// The marked one disappears instantly (filter of [_visible]) and shortly
  /// after they are requested again. As in «Per a tu», it only reloads if the
  /// favorites have really changed: the controller also notifies when loading.
  void _favoritesChanged() {
    if (!mounted) return;
    final ids = _currentFavoriteIds();
    final changed =
        ids.length != _favoriteIds.length || !ids.containsAll(_favoriteIds);
    _favoriteIds = ids;
    setState(() {});
    if (!changed || !widget.isActive) return;
    _refreshTimer?.cancel();
    _refreshTimer = Timer(widget.refreshDelay, _load);
  }

  /// Clears the section and unlinks the data from any account.
  void _clear() {
    _eventsToken = null;
    setState(() => _events = const []);
  }

  /// Already marked favorites are not recommended (as in «Per a tu»).
  List<Event> get _visible => _events
      .where((event) => !_favorites.isFavorite(event.id))
      .take(widget.maxItems)
      .toList();

  /// Silent reload. The data stays linked to the token it was
  /// requested with: if the session has changed, it is cleared before the
  /// request and the previous account's responses are discarded. If it fails,
  /// what there was is only kept when it belongs to the same account.
  Future<void> _load() async {
    final request = ++_request;
    try {
      final token = await _session.readToken();
      if (!mounted || request != _request) return;
      if (token == null || token.isEmpty) {
        _clear();
        return;
      }
      if (token != _eventsToken) _clear();

      RecommendationsLocation? position;
      try {
        final locate = widget.locate ?? recommendationsLocationIfAllowed;
        position = await locate().timeout(const Duration(seconds: 6));
      } catch (_) {
        position = null;
      }
      if (!mounted || request != _request) return;
      // More than those shown are requested in case some are favorites.
      final page = await _api.fetchRecommendations(
        token: token,
        lat: position?.lat,
        lng: position?.lng,
        limit: widget.maxItems * 2,
      );
      if (!mounted || request != _request) return;
      // The session may have changed while we were waiting for the response.
      if (await _session.readToken() != token) {
        if (mounted && request == _request) _clear();
        return;
      }
      if (!mounted || request != _request) return;
      _eventsToken = token;
      setState(() => _events = page.items);
    } on RecommendationsApiException catch (e) {
      if (!mounted || request != _request) return;
      // Expired session: the section hides; «Per a tu» handles the login.
      if (e.isUnauthorized) _clear();
    } catch (_) {
      // E.g. if secure storage fails: we cannot know whose the
      // data is, so none is shown.
      if (mounted && request == _request) _clear();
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
    if (visible.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).homeForYou,
                        style: const TextStyle(
                          color: CaliuColors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppLocalizations.of(context).homeRecommendations,
                        style: const TextStyle(
                          color: CaliuColors.maroonDeep,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: HomeRecommendations.seeAllKey,
                  onPressed: widget.onSeeAll,
                  style: TextButton.styleFrom(
                    foregroundColor: CaliuColors.red,
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(AppLocalizations.of(context).homeSeeAll),
                ),
              ],
            ),
          ),
          SizedBox(
            height: HomeRecommendations._listHeight,
            child: ListView.separated(
              key: HomeRecommendations.listKey,
              scrollDirection: Axis.horizontal,
              // Vertical margin so the card shadows are not clipped.
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              itemCount: visible.length + 1,
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                if (index == visible.length) {
                  return _SeeAllCard(onTap: widget.onSeeAll);
                }
                final event = visible[index];
                return SizedBox(
                  width: HomeRecommendations._cardWidth,
                  child: RecommendationCard(
                    key: ValueKey('home-recommendation-${event.id}'),
                    event: event,
                    favorites: _favorites,
                    now: widget.now,
                    onTap: () => _openDetail(event),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Last card of the carousel: leads to the «Per a tu» tab.
class _SeeAllCard extends StatelessWidget {
  const _SeeAllCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: Material(
        key: HomeRecommendations.seeAllCardKey,
        color: CaliuColors.maroon,
        borderRadius: BorderRadius.circular(RecommendationCard.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: CaliuColors.red,
                  foregroundColor: Colors.white,
                  child: Icon(Icons.arrow_forward),
                ),
                const SizedBox(height: 14),
                Text(
                  AppLocalizations.of(context).homeSeeAllRecommendations,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

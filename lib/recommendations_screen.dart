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

/// Pestanya «Per a tu» (H.U #8, tasca #122): esdeveniments recomanats segons
/// els preferits, les preferències i la ubicació de l'usuari.
///
/// No mostra els esdeveniments que ja són preferits: el backend exclou els
/// que té desats, i aquí també es filtren els de [FavoritesController] perquè,
/// en marcar-ne un, desaparegui a l'instant sense esperar la resposta. Quan
/// canvien els preferits es tornen a demanar les recomanacions (tasca #160).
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

  /// Per defecte, [RecommendationsApi].
  final RecommendationsApi? api;

  /// Per defecte, [AuthSession].
  final AuthSessionStore? session;

  /// Per defecte, [FavoritesController.shared].
  final FavoritesController? favorites;

  /// Ubicació per ordenar per proximitat. Per defecte, la del GPS si ja hi ha
  /// permís (sense demanar-lo); null si no se'n pot obtenir.
  final Future<RecommendationsLocation?> Function()? locate;

  /// Si la pestanya és la visible. No es carrega res fins que ho és per
  /// primera vegada (l'`IndexedStack` munta totes les pestanyes en obrir
  /// l'app) i, en tornar-hi, es recarrega en segon pla.
  final bool isActive;

  /// Espera abans de tornar a demanar les recomanacions quan canvien els
  /// preferits, per agrupar diversos tocs seguits.
  final Duration refreshDelay;

  /// Per als tests; per defecte, la pantalla de login de l'app.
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

  /// Els preferits ja marcats no es recomanen.
  List<Event> get _visible =>
      _events.where((event) => !_favorites.isFavorite(event.id)).toList();

  /// Tasca #160: l'esdeveniment marcat desapareix a l'instant (el filtre de
  /// [_visible]) i, poc després, es tornen a demanar les recomanacions. Si la
  /// pestanya no es veu, ja es recarregarà en tornar-hi.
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

  /// [quiet]: recàrrega en segon pla, sense amagar la llista actual. Si
  /// falla, la llista es manté i s'avisa amb un SnackBar.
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
      // P. ex. si falla el secure storage: mai no es queda carregant.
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

  /// Token caducat: es tanca la sessió (com fan Perfil i Preferències) i es
  /// demana tornar a entrar. Només s'esborra si és el mateix que ha fallat.
  Future<void> _expireSession(String? token) async {
    try {
      if (token != null && await _session.readToken() == token) {
        await _session.clear();
      }
    } catch (_) {
      // Encara que falli l'emmagatzematge, la pantalla demana iniciar sessió.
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
      // Carregar els preferits pot programar un refresc: ja carreguem ara.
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
    // Pestanya encara no visitada: no hi ha res a mostrar (ni un spinner,
    // que a més seria una animació infinita mentre la pestanya és amagada).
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
      // Amb ubicació, el backend només busca dins del radi d'activitat.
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

    // Mateix disseny de targeta que la secció de recomanacions d'Inici.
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

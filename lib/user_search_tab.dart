import 'dart:async';

import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import 'data/users_api.dart';
import 'public_profile_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/centered_message.dart';
import 'widgets/user_avatar.dart';

/// Pestanya Social del perfil (H.U #353): cercador d'usuaris pel nom.
///
/// - Tasca #357: els resultats arriben mentre s'escriu, amb un retard
///   ([debounce]) perquè no surti una petició per cada tecla.
/// - Tasca #358: cerca contra `GET /users/search` i, en tocar un resultat,
///   obre el seu perfil públic, des d'on es pot seguir o deixar de seguir.
/// - Tasca #359: estats inicial, de text massa curt, buit i d'error, i
///   paginació en arribar al final de la llista.
class UserSearchTab extends StatefulWidget {
  const UserSearchTab({
    super.key,
    this.api,
    this.signedIn = true,
    this.onSignIn,
    this.debounce = const Duration(milliseconds: 400),
    this.pageSize = userSearchPageSize,
  });

  /// Per defecte, [createUsersApi].
  final UsersApi? api;

  /// Sense sessió no es pot cercar: es mostra la invitació a entrar.
  final bool signedIn;

  /// Obre la pantalla d'inici de sessió.
  final VoidCallback? onSignIn;

  /// Temps sense escriure abans de llançar la cerca.
  final Duration debounce;

  /// Resultats per pàgina.
  final int pageSize;

  @override
  State<UserSearchTab> createState() => _UserSearchTabState();
}

enum _Status { idle, tooShort, loading, results, error }

class _UserSearchTabState extends State<UserSearchTab> {
  late final UsersApi _api = widget.api ?? createUsersApi();
  final _controller = TextEditingController();
  Timer? _debounceTimer;

  /// Text dels resultats que es mostren (o que s'estan carregant).
  String _query = '';
  _Status _status = _Status.idle;
  List<PublicUser> _results = const [];
  int _page = 0;
  bool _hasMore = false;
  bool _loadingMore = false;
  bool _loadMoreFailed = false;
  UsersApiException? _error;

  /// Invalida les respostes d'una cerca anterior que arribin tard.
  int _requestId = 0;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounceTimer?.cancel();
    final query = text.trim();
    if (query.isEmpty) {
      _reset(_Status.idle);
      return;
    }
    if (query.length < userSearchMinLength) {
      _reset(_Status.tooShort);
      return;
    }
    // Només han canviat els espais del voltant: els resultats ja valen.
    if (query == _query && _status != _Status.error) return;
    _debounceTimer = Timer(widget.debounce, () => _search(query));
  }

  /// Enter al teclat: cerca ja, sense esperar el retard.
  void _onSubmitted(String text) {
    final query = text.trim();
    if (query.length < userSearchMinLength) return;
    _debounceTimer?.cancel();
    if (query != _query || _status == _Status.error) _search(query);
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  void _reset(_Status status) {
    ++_requestId;
    setState(() {
      _status = status;
      _query = '';
      _results = const [];
      _page = 0;
      _hasMore = false;
      _loadingMore = false;
      _loadMoreFailed = false;
      _error = null;
    });
  }

  Future<void> _search(String query) async {
    _debounceTimer?.cancel();
    final requestId = ++_requestId;
    // Amb caràcters que cap username pot tenir, no cal preguntar al servidor.
    final searchable = isSearchableUserQuery(query);
    setState(() {
      _query = query;
      _status = searchable ? _Status.loading : _Status.results;
      _results = const [];
      _page = 0;
      _hasMore = false;
      _loadingMore = false;
      _loadMoreFailed = false;
      _error = null;
    });
    if (!searchable) return;

    try {
      final page = await _api.searchUsers(query, limit: widget.pageSize);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _status = _Status.results;
        _results = page.items;
        _page = page.page;
        _hasMore = page.hasMore;
      });
    } on Exception catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _status = _Status.error;
        _error = e is UsersApiException
            ? e
            : const UsersApiException('i18n.socialSearchApiError');
      });
    }
  }

  Future<void> _loadMore() async {
    if (_status != _Status.results || !_hasMore || _loadingMore) return;
    final requestId = _requestId;
    setState(() {
      _loadingMore = true;
      _loadMoreFailed = false;
    });
    try {
      final page = await _api.searchUsers(
        _query,
        page: _page + 1,
        limit: widget.pageSize,
      );
      if (!mounted || requestId != _requestId) return;
      // Si algú s'ha registrat entretant, un usuari podria repetir-se.
      final seen = {for (final user in _results) user.id};
      setState(() {
        _results = [
          ..._results,
          for (final user in page.items)
            if (!seen.contains(user.id)) user,
        ];
        _page = page.page;
        _hasMore = page.hasMore;
        _loadingMore = false;
      });
    } on UsersApiException catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loadingMore = false;
        if (e.isUnauthorized) {
          _status = _Status.error;
          _error = e;
        } else {
          _loadMoreFailed = true;
        }
      });
    } on Exception {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loadingMore = false;
        _loadMoreFailed = true;
      });
    }
  }

  Future<void> _openProfile(PublicUser user) async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PublicProfileScreen(
          username: user.username,
          initialUser: user,
          api: widget.api,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!widget.signedIn) {
      return CenteredMessage(
        icon: Icons.person_search_outlined,
        title: l10n.socialSearchSignInTitle,
        action: _signInButton(l10n),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => TextField(
              key: const Key('user-search-field'),
              controller: _controller,
              onChanged: _onChanged,
              onSubmitted: _onSubmitted,
              textInputAction: TextInputAction.search,
              autocorrect: false,
              enableSuggestions: false,
              maxLength: userSearchMaxLength,
              decoration: InputDecoration(
                hintText: l10n.socialSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        key: const Key('user-search-clear'),
                        tooltip: l10n.socialSearchClear,
                        onPressed: _clear,
                        icon: const Icon(Icons.close),
                      ),
                counterText: '',
                filled: true,
                fillColor: CaliuColors.beigeCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        Expanded(child: _body(l10n)),
      ],
    );
  }

  Widget? _signInButton(AppLocalizations l10n) {
    final onSignIn = widget.onSignIn;
    if (onSignIn == null) return null;
    return FilledButton.icon(
      key: const Key('user-search-sign-in'),
      onPressed: onSignIn,
      icon: const Icon(Icons.login),
      label: Text(l10n.profileSignIn),
      style: FilledButton.styleFrom(
        backgroundColor: CaliuColors.maroon,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    switch (_status) {
      case _Status.idle:
        return CenteredMessage(
          icon: Icons.person_search_outlined,
          title: l10n.socialSearchIdleTitle,
          subtitle: l10n.socialSearchIdleBody,
        );
      case _Status.tooShort:
        return CenteredMessage(
          icon: Icons.keyboard_outlined,
          title: l10n.socialSearchTooShort,
        );
      case _Status.loading:
        return const Center(
          child: CircularProgressIndicator(color: CaliuColors.red),
        );
      case _Status.error:
        return _errorView(l10n, _error!);
      case _Status.results:
        if (_results.isEmpty) {
          return CenteredMessage(
            icon: Icons.person_off_outlined,
            title: l10n.socialSearchNoResults,
            subtitle: l10n.socialSearchNoResultsBody,
          );
        }
        return _resultsList(l10n);
    }
  }

  Widget _errorView(AppLocalizations l10n, UsersApiException error) {
    if (error.isUnauthorized) {
      return CenteredMessage(
        icon: Icons.lock_outline,
        // HttpUsersApi hi posa un codi (i18n.socialSearchSessionRequired).
        title: localizeMessage(l10n, error.message),
        action: _signInButton(l10n),
      );
    }
    return CenteredMessage(
      icon: Icons.cloud_off,
      title: l10n.socialSearchError,
      subtitle: localizeMessage(l10n, error.message),
      action: FilledButton(
        key: const Key('user-search-retry'),
        onPressed: () => _search(_query),
        style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
        child: Text(l10n.followListRetry),
      ),
    );
  }

  Widget _resultsList(AppLocalizations l10n) {
    return ListView.separated(
      key: const Key('user-search-results'),
      padding: const EdgeInsets.only(bottom: 16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: _results.length + (_hasMore ? 1 : 0),
      separatorBuilder: (context, index) =>
          const Divider(height: 1, indent: 72),
      itemBuilder: (context, index) {
        if (index == _results.length) return _footer(l10n);
        final user = _results[index];
        return ListTile(
          key: ValueKey('user-search-${user.id}'),
          leading: UserAvatar(
            username: user.username,
            avatarUrl: user.avatarUrl,
            // La fila sencera obre el perfil.
            openProfileOnTap: false,
          ),
          title: Text(
            user.username,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: CaliuColors.maroonDeep,
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            color: CaliuColors.textMuted,
          ),
          onTap: () => _openProfile(user),
        );
      },
    );
  }

  /// Darrera fila mentre queden pàgines. La llista només la construeix quan
  /// s'hi acosta l'usuari, així que és el moment de demanar la següent.
  Widget _footer(AppLocalizations l10n) {
    if (_loadMoreFailed) {
      return Padding(
        key: const Key('user-search-load-more-error'),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.socialSearchLoadMoreError,
              textAlign: TextAlign.center,
              style: const TextStyle(color: CaliuColors.textMuted),
            ),
            TextButton(onPressed: _loadMore, child: Text(l10n.followListRetry)),
          ],
        ),
      );
    }
    if (!_loadingMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadMore();
      });
    }
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator(color: CaliuColors.red)),
    );
  }
}

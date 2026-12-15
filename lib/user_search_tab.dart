import 'dart:async';

import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import 'data/users_api.dart';
import 'public_profile_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/centered_message.dart';
import 'widgets/user_avatar.dart';

/// Profile's Social tab (H.U #353): user search by name.
///
/// - Task #357: results arrive while typing, with a delay
///   ([debounce]) so there is not one request per keystroke.
/// - Task #358: searches against `GET /users/search` and, when tapping a
///   result,
///   opens their public profile, from where they can be followed or unfollowed.
/// - Task #359: initial, too-short text, empty and error states, and
///   pagination when reaching the end of the list.
class UserSearchTab extends StatefulWidget {
  const UserSearchTab({
    super.key,
    this.api,
    this.signedIn = true,
    this.onSignIn,
    this.debounce = const Duration(milliseconds: 400),
    this.pageSize = userSearchPageSize,
  });

  /// By default, [createUsersApi].
  final UsersApi? api;

  /// Without a session searching is not possible: the sign-in invitation is
  /// shown.
  final bool signedIn;

  /// Opens the sign-in screen.
  final VoidCallback? onSignIn;

  /// Time without typing before launching the search.
  final Duration debounce;

  /// Results per page.
  final int pageSize;

  @override
  State<UserSearchTab> createState() => _UserSearchTabState();
}

enum _Status { idle, tooShort, loading, results, error }

class _UserSearchTabState extends State<UserSearchTab> {
  late final UsersApi _api = widget.api ?? createUsersApi();
  final _controller = TextEditingController();
  Timer? _debounceTimer;

  /// Text of the results shown (or being loaded).
  String _query = '';
  _Status _status = _Status.idle;
  List<PublicUser> _results = const [];
  int _page = 0;
  bool _hasMore = false;
  bool _loadingMore = false;
  bool _loadMoreFailed = false;
  UsersApiException? _error;

  /// Invalidates late responses of a previous search.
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
    // Only the surrounding spaces have changed: the results are still valid.
    if (query == _query && _status != _Status.error) return;
    _debounceTimer = Timer(widget.debounce, () => _search(query));
  }

  /// Enter on the keyboard: search now, without waiting for the delay.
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
    // With characters no username can have, there is no need to ask the server.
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
      // If someone signed up in the meantime, a user could be repeated.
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
        // HttpUsersApi sets a code (i18n.socialSearchSessionRequired).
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
            // The whole row opens the profile.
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

  /// Last row while there are pages left. The list only builds it when
  /// the user gets close, so it is the moment to request the next one.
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

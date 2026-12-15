import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import '../data/auth_api.dart';
import '../data/auth_session.dart';
import '../login_screen.dart';
import '../theme/caliu_colors.dart';
import '../widgets/centered_message.dart';
import 'admin_panel_screen.dart';
import 'admin_scope.dart';

enum _GateState { loading, signedOut, forbidden, error, granted }

/// Access to the admin panel (task #336, H.U #237).
///
/// Checks the saved session and the account role with `GET /users/me` before
/// showing the panel: without a session it asks to sign in and a normal user
/// sees a restricted access message. The backend also enforces it on every
/// endpoint (`requireAdmin`); if it stops recognizing the account (401/403),
/// the sections report it with [AdminScope.onAccessLost] and it is checked
/// again.
class AdminGate extends StatefulWidget {
  const AdminGate({
    super.key,
    this.authApi,
    this.authSession,
    this.loginBuilder,
    this.panelBuilder,
  });

  final AuthApi? authApi;
  final AuthSessionStore? authSession;

  /// For tests; by default, the app's login screen.
  final WidgetBuilder? loginBuilder;

  /// For tests; by default, [AdminPanelScreen].
  final WidgetBuilder? panelBuilder;

  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  late final AuthApi _authApi = widget.authApi ?? AuthApi();
  late final AuthSessionStore _session = widget.authSession ?? AuthSession();

  _GateState _state = _GateState.loading;
  AuthenticatedProfile? _admin;
  String? _token;
  String? _error;
  int _requestId = 0;

  /// Whether the ongoing check comes from a 401/403 of an admin endpoint.
  bool _afterAccessLost = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  /// An admin endpoint has responded 401 or 403.
  void _onAccessLost() {
    if (_state != _GateState.granted) return;
    _afterAccessLost = true;
    _check();
  }

  Future<void> _check() async {
    final requestId = ++_requestId;
    setState(() {
      _state = _GateState.loading;
      _error = null;
    });
    try {
      final token = await _session.readToken();
      if (!mounted || requestId != _requestId) return;
      if (token == null) {
        _show(_GateState.signedOut);
        return;
      }
      final profile = await _authApi.fetchProfile(token);
      if (!mounted || requestId != _requestId) return;
      _token = token;
      _admin = profile;
      if (profile.isAdmin && _afterAccessLost) {
        // `/users/me` says it is an administrator but an admin endpoint has
        // rejected it: the error is shown instead of reopening the panel, which
        // would repeat the same request endlessly.
        _show(_GateState.error);
        return;
      }
      _show(profile.isAdmin ? _GateState.granted : _GateState.forbidden);
    } on AuthApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      if (error.statusCode == 401) {
        // The session is no longer valid (expired or account blocked).
        await _clearSession();
        if (mounted && requestId == _requestId) _show(_GateState.signedOut);
        return;
      }
      _error = error.message;
      _show(_GateState.error);
    } on Exception {
      if (!mounted || requestId != _requestId) return;
      _show(_GateState.error);
    }
  }

  void _show(_GateState state) {
    _afterAccessLost = false;
    setState(() {
      _state = state;
      if (state != _GateState.granted && state != _GateState.forbidden) {
        _admin = null;
        _token = null;
      }
    });
  }

  Future<void> _clearSession() async {
    try {
      await _session.clear();
    } on Exception {
      // Without the saved token, the next check will already ask for the
      // session.
    }
  }

  Future<void> _openLogin() async {
    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: widget.loginBuilder ?? (_) => const LoginScreen(),
      ),
    );
    if (loggedIn == true && mounted) await _check();
  }

  /// Signs out on the backend (if it fails, only locally) and goes back to
  /// login.
  Future<void> _signOut() async {
    final token = _token;
    ++_requestId;
    setState(() => _state = _GateState.loading);
    if (token != null) {
      try {
        await _authApi.logout(token);
      } on Exception {
        // The token is discarded anyway; it will expire on its own in the
        // backend.
      }
    }
    await _clearSession();
    if (mounted) _show(_GateState.signedOut);
  }

  Future<void> _switchAccount() async {
    await _signOut();
    if (mounted) await _openLogin();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final canPop = Navigator.of(context).canPop();
    if (_state == _GateState.granted) {
      return AdminScope(
        admin: _admin!,
        onAccessLost: _onAccessLost,
        // From the app, the session is managed in the Profile tab.
        onSignOut: canPop ? null : _signOut,
        child: Builder(
          builder: widget.panelBuilder ?? (_) => const AdminPanelScreen(),
        ),
      );
    }
    final body = switch (_state) {
      _GateState.loading => const Center(
        child: CircularProgressIndicator(key: Key('admin-gate-loading')),
      ),
      _GateState.signedOut => CenteredMessage(
        key: const Key('admin-gate-signed-out'),
        icon: Icons.admin_panel_settings_outlined,
        title: strings.adminSignInTitle,
        subtitle: strings.adminSignInMessage,
        action: FilledButton.icon(
          key: const Key('admin-sign-in'),
          style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          onPressed: _openLogin,
          icon: const Icon(Icons.login),
          label: Text(strings.adminSignInAction),
        ),
      ),
      _GateState.forbidden => CenteredMessage(
        key: const Key('admin-gate-forbidden'),
        icon: Icons.lock_outline,
        title: strings.adminForbiddenTitle,
        subtitle: strings.adminForbiddenMessage,
        action: canPop
            ? OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(strings.adminBack),
              )
            : OutlinedButton.icon(
                key: const Key('admin-switch-account'),
                onPressed: _switchAccount,
                icon: const Icon(Icons.swap_horiz),
                label: Text(strings.adminSwitchAccount),
              ),
      ),
      _ => CenteredMessage(
        key: const Key('admin-gate-error'),
        icon: Icons.cloud_off_outlined,
        title: _error == null
            ? strings.adminAccessCheckError
            : localizeMessage(strings, _error!),
        action: OutlinedButton.icon(
          key: const Key('admin-retry'),
          onPressed: _check,
          icon: const Icon(Icons.refresh),
          label: Text(strings.adminRetry),
        ),
      ),
    };
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        title: Text(strings.adminPanelTitle),
        backgroundColor: CaliuColors.beige,
        foregroundColor: CaliuColors.maroon,
      ),
      body: body,
    );
  }
}

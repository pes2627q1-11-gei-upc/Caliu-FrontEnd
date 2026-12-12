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

/// Accés al panell d'administració (tasca #336, H.U #237).
///
/// Comprova la sessió desada i el rol del compte amb `GET /users/me` abans
/// de mostrar el panell: sense sessió demana iniciar-la i un usuari normal hi
/// veu un missatge d'accés restringit. El backend també ho exigeix a cada
/// endpoint (`requireAdmin`); si deixa de reconèixer el compte (401/403), les
/// seccions ho notifiquen amb [AdminScope.onAccessLost] i es torna a comprovar.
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

  /// Per als tests; per defecte, la pantalla de login de l'app.
  final WidgetBuilder? loginBuilder;

  /// Per als tests; per defecte, [AdminPanelScreen].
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

  /// Si la comprovació en curs ve d'un 401/403 d'un endpoint d'administració.
  bool _afterAccessLost = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  /// Un endpoint d'administració ha respost 401 o 403.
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
        // `/users/me` diu que és administrador però un endpoint d'admin l'ha
        // rebutjat: es mostra l'error en lloc de tornar a obrir el panell, que
        // repetiria la mateixa petició sense fi.
        _show(_GateState.error);
        return;
      }
      _show(profile.isAdmin ? _GateState.granted : _GateState.forbidden);
    } on AuthApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      if (error.statusCode == 401) {
        // La sessió ja no és vàlida (caducada o compte bloquejat).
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
      // Sense el token desat, la propera comprovació ja demanarà la sessió.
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

  /// Tanca la sessió al backend (si falla, només en local) i torna al login.
  Future<void> _signOut() async {
    final token = _token;
    ++_requestId;
    setState(() => _state = _GateState.loading);
    if (token != null) {
      try {
        await _authApi.logout(token);
      } on Exception {
        // El token es descarta igualment; caducarà sol al backend.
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
        // Des de l'app, la sessió es gestiona a la pestanya Perfil.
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

import 'dart:async';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/event_label_texts.dart';
import 'package:caliu/l10n/app_messages.dart';

import 'achievements_screen.dart';
import 'admin/admin_gate.dart';
import 'activity_list.dart';
import 'attended_list.dart';
import 'calendar_screen.dart';
import 'config.dart';
import 'data/activity_api.dart';
import 'data/attended_api.dart';
import 'data/auth_api.dart';
import 'data/google_sign_in_identity.dart';
import 'data/google_identity.dart';
import 'widgets/google_sign_in_button.dart';
import 'widgets/location_settings.dart';
import 'data/auth_session.dart';
import 'data/auth_validators.dart';
import 'data/calendar_api.dart';
import 'data/avatar_controller.dart';
import 'data/events_api.dart';
import 'data/favorite_alerts_controller.dart';
import 'data/favorites_controller.dart';
import 'data/going_controller.dart';
import 'data/locale_controller.dart';
import 'data/map_location.dart';
import 'data/preferred_radius.dart';
import 'data/user_data_sync.dart';
import 'data/users_api.dart';
import 'favorites_list.dart';
import 'follow_lists_screen.dart';
import 'going_list.dart';
import 'login_screen.dart';
import 'preferences_screen.dart';
import 'register_screen.dart';
import 'theme/caliu_colors.dart';
import 'help/help_screen.dart';
import 'user_search_tab.dart';
import 'widgets/notification_settings_section.dart';
import 'widgets/profile_avatar.dart';

const bool _showServerStatus = !kReleaseMode;

/// Pestanya Perfil: compte i estat de l’API, preferits guardats, activitat
/// recent (tasca #152), historial d’assistència (tasca #169) i Social, amb
/// el cercador d'usuaris (H.U #353), cadascun a la seva pestanya.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.usersApi,
    this.authApi,
    this.googleIdentity,
    this.authSession,
    this.eventsApi,
    this.favorites,
    this.avatar,
    this.loginBuilder,
    this.alerts,
    this.activityApi,
    this.attendedApi,
    this.preferredRadius,
    this.going,
    this.localeController,
    this.locationService,
    this.isActive = true,
    this.onAccountDeleted,
  });

  /// Després d'eliminar el compte (tasca #309): [MainScreen] torna a Inici.
  final VoidCallback? onAccountDeleted;

  /// Si és la pestanya visible. L'`IndexedStack` de [MainScreen] conserva
  /// aquesta pantalla viva: en tornar-hi es revisa la sessió desada, per si
  /// s'ha iniciat o tancat des d'una altra pestanya (Xat, Per a tu...) (#360).
  final bool isActive;

  /// Radi d'activitat de les preferències (H.U #9); per defecte,
  /// [PreferredRadius.shared].
  final PreferredRadius? preferredRadius;

  /// Idioma de l'app (tasca #304). Per defecte, [LocaleController.shared].
  final LocaleController? localeController;

  /// Preferència d'ubicació i accés a la configuració del sistema (#301).
  /// Per defecte, un [MapLocationService] amb [LocationPreference.shared].
  final MapLocationService? locationService;

  /// Per a les llistes de seguidors i seguits i la cerca d'usuaris; per
  /// defecte, [createUsersApi].
  final UsersApi? usersApi;

  final AuthApi? authApi;
  final GoogleIdentity? googleIdentity;
  final AuthSessionStore? authSession;
  final EventsApi? eventsApi;

  /// Per defecte, [FavoritesController.shared].
  final FavoritesController? favorites;

  /// Foto de perfil. Per defecte, [AvatarController.shared].
  final AvatarController? avatar;

  /// Per als tests; per defecte, la pantalla de login de l'app.
  final WidgetBuilder? loginBuilder;

  /// Per defecte, [FavoriteAlertsController.shared].
  final FavoriteAlertsController? alerts;

  /// Per defecte, [createActivityApi].
  final ActivityApi? activityApi;

  /// Per defecte, [createAttendedApi].
  final AttendedApi? attendedApi;

  /// Plans «Hi aniré» (H.U #17). Per defecte, [GoingController.shared].
  final GoingController? going;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  /// Pestanyes del perfil. En sortir de Perfil amb la barra inferior es torna
  /// a Compte, perquè en tornar-hi no aparegui la pestanya d'abans.
  late final TabController _tabs = TabController(length: 7, vsync: this);
  late final EventsApi _api = widget.eventsApi ?? EventsApi();
  late final AuthApi _authApi = widget.authApi ?? AuthApi();
  late final AuthSessionStore _authSession =
      widget.authSession ?? AuthSession();
  late final FavoritesController _favorites =
      widget.favorites ?? FavoritesController.shared;
  late final PreferredRadius _preferredRadius =
      widget.preferredRadius ?? PreferredRadius.shared;
  late final AvatarController _avatar =
      widget.avatar ?? AvatarController.shared;
  late final FavoriteAlertsController _alerts =
      widget.alerts ?? FavoriteAlertsController.shared;
  late final GoingController _going = widget.going ?? GoingController.shared;

  /// Preferits, alertes, «Hi aniré», radi i foto del compte (H.U #27).
  late final UserDataSync _userData = UserDataSync.of(
    favorites: _favorites,
    alerts: favoriteAlertsAvailable ? _alerts : null,
    preferredRadius: _preferredRadius,
    avatar: _avatar,
    going: _going,
  );
  late final LocaleController _locales =
      widget.localeController ?? LocaleController.shared;
  late final MapLocationService _location =
      widget.locationService ?? MapLocationService();
  ApiHealth? _health;
  ApiHealth? _chatbotHealth;
  AuthenticatedProfile? _profile;
  String? _token;
  String? _profileError;
  bool _loading = true;
  bool _chatbotLoading = true;
  bool _profileLoading = true;
  bool _loggingOut = false;
  bool _logoutDialogOpen = false;
  bool _deletingAccount = false;
  bool _deleteDialogOpen = false;
  int _accountRequestId = 0;

  /// Mentre es tanca la sessió o s'elimina el compte, cap de les dues accions
  /// es pot tornar a començar.
  bool get _leavingAccount => _loggingOut || _deletingAccount;

  @override
  void initState() {
    super.initState();
    if (_showServerStatus) _check();
    _loadAccount();
    unawaited(_location.preference.load());
  }

  @override
  void didUpdateWidget(ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) _syncSession();
    if (!widget.isActive && oldWidget.isActive) _tabs.index = 0;
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  /// Issue #360: la sessió pot haver canviat des d'una altra pestanya. Si el
  /// token desat no és el que mostra el perfil, es recarrega el compte (i els
  /// preferits, la foto, etc. del compte que hi ha ara).
  Future<void> _syncSession() async {
    if (_profileLoading || _leavingAccount) return;
    final String? token;
    try {
      token = await _authSession.readToken();
    } on Exception {
      return;
    }
    if (!mounted || token == _token) return;
    if (token == null) {
      await _loadAccount();
    } else {
      await _onSignedIn();
    }
  }

  Future<void> _loadAccount() async {
    final requestId = ++_accountRequestId;
    if (mounted) {
      setState(() {
        _profileLoading = true;
        _profileError = null;
      });
    }
    try {
      final token = await _authSession.readToken();
      if (!mounted || requestId != _accountRequestId) return;
      if (token == null) {
        setState(() {
          _token = null;
          _profile = null;
          _profileLoading = false;
        });
        return;
      }
      setState(() => _token = token);
      final profile = await _authApi.fetchProfile(token);
      if (!mounted || requestId != _accountRequestId) return;
      setState(() {
        _token = token;
        _profile = profile;
        _profileLoading = false;
      });
    } on AuthApiException catch (error) {
      if (!mounted || requestId != _accountRequestId) return;
      if (error.statusCode == 401) {
        await _expireSession(_token);
        return;
      }
      setState(() {
        _profileError = error.message;
        _profileLoading = false;
      });
    } on Exception {
      if (!mounted || requestId != _accountRequestId) return;
      setState(() {
        _profileError = 'i18n.profileSessionReadError';
        _profileLoading = false;
      });
    }
  }

  Future<void> _openLogin() async {
    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: widget.loginBuilder ?? (_) => const LoginScreen(),
      ),
    );
    if (loggedIn == true) await _onSignedIn();
  }

  Future<void> _openRegistration() async {
    final registered = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const RegisterScreen()),
    );
    if (registered == true) await _onSignedIn();
  }

  /// Nou compte o nova sessió: carrega el perfil i les dades del compte
  /// (preferits, alertes, el radi del mapa i la cerca #125, i la foto #35).
  /// Si el login ja les està carregant, es comparteix la mateixa càrrega.
  Future<void> _onSignedIn() async {
    _userData.load().ignore();
    await _loadAccount();
  }

  Future<void> _openPreferences() async {
    final token = _token;
    if (token == null) return;
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PreferencesScreen(
          authApi: _authApi,
          token: token,
          onSessionExpired: () => _expireSession(token),
          preferredRadius: _preferredRadius,
        ),
      ),
    );
    if (updated == true && mounted && _token == token) await _loadAccount();
  }

  Future<void> _openLanguagePicker() async {
    final l10n = AppLocalizations.of(context);
    final choice = await showModalBottomSheet<_LanguageChoice>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        Widget option({
          required String label,
          required bool isSelected,
          required _LanguageChoice value,
        }) {
          return ListTile(
            title: Text(label),
            trailing: isSelected
                ? Icon(
                    Icons.check,
                    color: Theme.of(sheetContext).colorScheme.primary,
                  )
                : null,
            onTap: () => Navigator.pop(sheetContext, value),
          );
        }

        final current = _locales.locale?.languageCode;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.languageTitle,
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                ),
              ),
              option(
                label: l10n.languageDevice,
                isSelected: current == null,
                value: _LanguageChoice.device,
              ),
              option(
                label: AppLocalizations.of(context).profileCatalan,
                isSelected: current == 'ca',
                value: _LanguageChoice.ca,
              ),
              option(
                label: AppLocalizations.of(context).profileSpanish,
                isSelected: current == 'es',
                value: _LanguageChoice.es,
              ),
              option(
                label: AppLocalizations.of(context).profileEnglish,
                isSelected: current == 'en',
                value: _LanguageChoice.en,
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || choice == null) return;
    try {
      switch (choice) {
        case _LanguageChoice.device:
          await _locales.setLocale(null);
        case _LanguageChoice.ca:
          await _locales.setLocale(const Locale('ca'));
        case _LanguageChoice.es:
          await _locales.setLocale(const Locale('es'));
        case _LanguageChoice.en:
          await _locales.setLocale(const Locale('en'));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).languageSaveError)),
      );
    }
  }

  Future<void> _setLocationEnabled(bool value) async {
    try {
      await _location.preference.setEnabled(value);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).locationSaveError)),
      );
    }
  }

  Widget _locationSetting(BuildContext context) {
    return ListenableBuilder(
      listenable: _location.preference,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final enabled = _location.preference.enabled;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              key: const Key('toggle-location'),
              secondary: const Icon(Icons.my_location),
              title: Text(l10n.locationPrefTitle),
              subtitle: Text(
                enabled
                    ? l10n.locationPrefOnSubtitle
                    : l10n.locationPrefOffSubtitle,
              ),
              value: enabled,
              onChanged: _setLocationEnabled,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Text(
                l10n.locationPrefOsNote,
                style: const TextStyle(
                  color: CaliuColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('open-location-settings'),
                onPressed: () => openLocationSettings(context, _location),
                icon: const Icon(Icons.settings),
                label: Text(l10n.locationPrefOpenSettings),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Les llistes del compte propi fan servir [ownProfileId], no l'id real.
  void _openFollowLists(FollowList list) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FollowListsScreen(
          userId: ownProfileId,
          title: AppLocalizations.of(context).profileOwnTitle,
          initialList: list,
          api: widget.usersApi,
        ),
      ),
    );
  }

  Future<void> _expireSession([String? expectedToken]) async {
    final token = expectedToken ?? _token;
    if (token == null || _token != token) return;
    ++_accountRequestId;
    try {
      if (await _authSession.readToken() == token) {
        await _authSession.clear();
      }
    } on Exception {
      // The expired account must no longer be visible even if storage fails.
    }
    _userData.clear();
    if (!mounted || _token != token) return;
    setState(() {
      _token = null;
      _profile = null;
      _profileError = 'i18n.profileSessionExpired';
      _profileLoading = false;
    });
  }

  Future<void> _logout() async {
    final token = _token;
    if (token == null ||
        _leavingAccount ||
        _logoutDialogOpen ||
        _deleteDialogOpen) {
      return;
    }

    _logoutDialogOpen = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).profileLogoutTitle),
        content: Text(AppLocalizations.of(context).profileLogoutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).profileCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).profileLogout),
          ),
        ],
      ),
    );
    _logoutDialogOpen = false;
    if (confirmed != true || !mounted) return;

    await _performLogout(token);
  }

  Future<void> _performLogout(String token) async {
    if (_loggingOut || _token != token) return;
    setState(() {
      _loggingOut = true;
      _profileError = null;
    });

    try {
      await _authApi.logout(token);
    } on AuthApiException {
      if (!mounted) return;
      setState(() => _loggingOut = false);
      final choice = await showDialog<_LogoutFailureChoice>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            AppLocalizations.of(context).profileLogoutUnconfirmedTitle,
          ),
          content: Text(
            AppLocalizations.of(context).profileLogoutUnconfirmedBody,
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, _LogoutFailureChoice.cancel),
              child: Text(AppLocalizations.of(context).profileKeepSession),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, _LogoutFailureChoice.retry),
              child: Text(AppLocalizations.of(context).profileRetry),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, _LogoutFailureChoice.local),
              child: Text(AppLocalizations.of(context).profileLogoutLocal),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (choice == _LogoutFailureChoice.retry) {
        await _performLogout(token);
      } else if (choice == _LogoutFailureChoice.local) {
        await _clearLocalSession(token);
      }
      return;
    }

    if (mounted) await _clearLocalSession(token);
  }

  Future<void> _clearLocalSession(String token) async {
    ++_accountRequestId;
    String? errorMessage;
    try {
      if (await _authSession.readToken() == token) {
        await _authSession.clear();
      }
    } on Exception {
      errorMessage = 'i18n.profileSessionClearError';
    }
    _userData.clear();
    if (!mounted || _token != token) return;
    setState(() {
      _token = null;
      _profile = null;
      _profileLoading = false;
      _loggingOut = false;
      _deletingAccount = false;
      _profileError = errorMessage;
    });
  }

  /// H.U #33, tasca #308: dues confirmacions abans d'eliminar el compte. La
  /// segona demana la contrasenya, perquè el backend (#306) torna a
  /// comprovar la identitat abans d'esborrar res.
  Future<void> _deleteAccount() async {
    final token = _token;
    if (token == null ||
        _leavingAccount ||
        _logoutDialogOpen ||
        _deleteDialogOpen) {
      return;
    }

    _deleteDialogOpen = true;
    try {
      final firstConfirmation = await showDialog<bool>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return AlertDialog(
            title: Text(l10n.profileDeleteAccountTitle),
            content: Text(l10n.profileDeleteAccountBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.profileCancel),
              ),
              FilledButton(
                key: const Key('delete-account-continue'),
                style: FilledButton.styleFrom(
                  backgroundColor: CaliuColors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.profileDeleteAccountContinue),
              ),
            ],
          );
        },
      );
      if (firstConfirmation != true || !mounted || _token != token) return;

      final outcome = await showDialog<_DeleteOutcome>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _DeleteAccountDialog(
          googleIdentity: widget.googleIdentity,
          onDelete: (password, idToken) => _authApi.deleteAccount(
            token,
            password: password,
            idToken: idToken,
          ),
        ),
      );
      if (!mounted) return;
      switch (outcome) {
        case _DeleteOutcome.deleted:
          await _finishAccountDeletion(token);
        case _DeleteOutcome.sessionExpired:
          await _expireSession(token);
        case null:
          break;
      }
    } finally {
      _deleteDialogOpen = false;
    }
  }

  /// Tasca #309: el servidor ja ha eliminat el compte. Es tanca la sessió
  /// local, es buiden les dades del compte i es torna a Inici.
  Future<void> _finishAccountDeletion(String token) async {
    setState(() {
      _deletingAccount = true;
      _profileError = null;
    });
    await _clearLocalSession(token);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).profileAccountDeleted),
      ),
    );
    widget.onAccountDeleted?.call();
  }

  Future<void> _editUsername() async {
    final profile = _profile;
    final token = _token;
    if (profile == null || token == null) return;

    final updatedProfile = await showDialog<AuthenticatedProfile>(
      context: context,
      builder: (_) => _EditUsernameDialog(
        username: profile.username,
        onSessionExpired: () => _expireSession(token),
        onSave: (username) =>
            _authApi.updateProfile(token: token, username: username),
      ),
    );

    if (updatedProfile != null && mounted && _token == token) {
      setState(() {
        _profile = updatedProfile;
        _profileError = null;
      });
    }
  }

  Future<void>? _apiCheck;
  Future<void>? _chatbotCheck;

  /// Comprova l'API i el xatbot alhora. Les dues comprovacions són
  /// independents: si el xatbot encara no ha respost (a Render pot trigar a
  /// despertar-se), "Tornar a comprovar" només torna a provar l'API.
  Future<void> _check() => Future.wait([
    _apiCheck ??= _checkApi().whenComplete(() => _apiCheck = null),
    _chatbotCheck ??= _checkChatbot().whenComplete(() => _chatbotCheck = null),
  ]);

  Future<void> _checkApi() async {
    setState(() => _loading = true);
    final health = await _api.fetchHealth();
    if (!mounted) return;
    setState(() {
      _health = health;
      _loading = false;
    });
  }

  Future<void> _checkChatbot() async {
    setState(() => _chatbotLoading = true);
    final health = await _api.fetchChatbotHealth();
    if (!mounted) return;
    setState(() {
      _chatbotHealth = health;
      _chatbotLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Les pestanyes es reconstrueixen en iniciar o tancar sessió.
    final sessionKey = _token ?? 'sense-sessio';
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Text(AppLocalizations.of(context).profileTitle),
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: CaliuColors.redSoft,
          // Set pestanyes: en mòbils estrets no hi caben senceres, així que
          // es poden desplaçar en lloc de tallar els noms.
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelPadding: const EdgeInsets.symmetric(horizontal: 12),
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          tabs: [
            Tab(
              icon: const Icon(Icons.person_outline),
              text: AppLocalizations.of(context).profileAccountTab,
            ),
            Tab(
              icon: const Icon(Icons.favorite_border),
              text: AppLocalizations.of(context).profileSavedTab,
            ),
            Tab(
              icon: const Icon(Icons.event_note_outlined),
              text: AppLocalizations.of(context).profileGoingTab,
            ),
            Tab(
              icon: const Icon(Icons.history),
              text: AppLocalizations.of(context).profileActivityTab,
            ),
            Tab(
              icon: const Icon(Icons.event_available),
              text: AppLocalizations.of(context).profileHistoryTab,
            ),
            Tab(
              key: const Key('profile-social-tab'),
              icon: const Icon(Icons.people_outline),
              text: AppLocalizations.of(context).profileSocialTab,
            ),
            Tab(
              key: const Key('profile-help-tab'),
              icon: const Icon(Icons.help_outline),
              text: AppLocalizations.of(context).helpTitle,
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _accountTab(context),
          FavoritesList(
            key: ValueKey('guardats-$sessionKey'),
            favorites: _favorites,
            // Campana amagada fins que hi hagi notificacions reals.
            alerts: favoriteAlertsAvailable ? _alerts : null,
          ),
          GoingList(key: ValueKey('hi-anire-$sessionKey'), going: _going),
          ActivityList(
            key: ValueKey('activitat-$sessionKey'),
            api: widget.activityApi,
          ),
          AttendedList(
            key: ValueKey('historial-$sessionKey'),
            api: widget.attendedApi,
          ),
          _socialTab(sessionKey),
          HelpSectionList(username: _token == null ? null : _profile?.username),
        ],
      ),
    );
  }

  /// Cercador d'usuaris (H.U #353). Mentre es llegeix la sessió desada encara
  /// no se sap si hi ha compte: no s'ensenya la invitació a entrar.
  Widget _socialTab(String sessionKey) {
    if (_token == null && _profileLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return UserSearchTab(
      key: ValueKey('social-$sessionKey'),
      api: widget.usersApi,
      signedIn: _token != null,
      onSignIn: _openLogin,
    );
  }

  Widget _accountTab(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _check,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _accountCard(context),
          ListTile(
            key: const Key('open-calendar'),
            leading: const Icon(Icons.calendar_month_outlined),
            title: Text(AppLocalizations.of(context).calendarTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final api = CalendarApi(session: _authSession);
              try {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => CalendarScreen(api: api)),
                );
              } finally {
                api.close();
              }
              if (mounted) _syncSession();
            },
          ),
          ListenableBuilder(
            listenable: _locales,
            builder: (context, _) {
              final l10n = AppLocalizations.of(context);
              final currentLanguage = switch (_locales.locale?.languageCode) {
                'ca' => AppLocalizations.of(context).profileCatalan,
                'es' => AppLocalizations.of(context).profileSpanish,
                'en' => AppLocalizations.of(context).profileEnglish,
                _ => l10n.languageDevice,
              };
              return ListTile(
                key: const Key('open-language'),
                leading: const Icon(Icons.language),
                title: Text(l10n.languageTitle),
                subtitle: Text(currentLanguage),
                onTap: _openLanguagePicker,
              );
            },
          ),
          _locationSetting(context),
          if (!_profileLoading && _profile != null && _token != null)
            NotificationSettingsSection(
              token: _token!,
              onSessionExpired: _expireSession,
            ),
          if (_showServerStatus) ...[
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).profileServerTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: CaliuColors.maroon,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)
                  .profileServerInstructions(apiBaseUrl),
              style: const TextStyle(
                color: CaliuColors.textMuted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              _HealthCard(health: _health!),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)
                  .profileChatbotServerInstructions(_api.chatbotHealthUrl),
              style: const TextStyle(
                color: CaliuColors.textMuted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            if (_chatbotLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              _HealthCard(health: _chatbotHealth!),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loading && _chatbotLoading ? null : _check,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context).profileCheckAgain),
            ),
          ],
        ],
      ),
    );
  }

  Widget _accountCard(BuildContext context) {
    if (_profileLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final profile = _profile;
    if (profile != null) {
      return Card(
        color: CaliuColors.beigeCard,
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Foto de perfil, que es pot canviar tocant-la (tasca #150).
                  ProfileAvatar(
                    username: profile.username,
                    controller: _avatar,
                    radius: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (profile.username?.trim().isNotEmpty ?? false)
                              ? profile.username!.trim()
                              : AppLocalizations.of(context).profileUnnamedUser,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: CaliuColors.maroon,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        Text(
                          profile.email,
                          style: const TextStyle(color: CaliuColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: AppLocalizations.of(context).profileEditUsername,
                    onPressed: _editUsername,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
              // Seguidors i seguits del propi compte (tasca #184).
              Row(
                children: [
                  TextButton.icon(
                    key: const Key('my-followers'),
                    onPressed: () => _openFollowLists(FollowList.followers),
                    icon: const Icon(Icons.group_outlined),
                    label: Text(AppLocalizations.of(context).profileFollowers),
                  ),
                  TextButton.icon(
                    key: const Key('my-following'),
                    onPressed: () => _openFollowLists(FollowList.following),
                    icon: const Icon(Icons.person_add_alt),
                    label: Text(AppLocalizations.of(context).profileFollowing),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                profile.preferences.isEmpty
                    ? AppLocalizations.of(context).profileNoPreferences
                    : AppLocalizations.of(context).profilePreferences(
                        eventLabels(
                          profile.preferences,
                          AppLocalizations.of(context),
                        ).join(', '),
                      ),
                style: const TextStyle(color: CaliuColors.textMuted),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _openPreferences,
                icon: const Icon(Icons.tune),
                label: Text(
                  AppLocalizations.of(context).profileEditPreferences,
                ),
              ),
              if (_profileError case final error?) ...[
                const SizedBox(height: 12),
                Text(
                  localizeMessage(AppLocalizations.of(context), error),
                  style: const TextStyle(color: CaliuColors.red),
                ),
              ],
              // Catàleg de medalles (tasca #177) amb el progrés real del
              // compte, que el backend actualitza en cada check-in (#248).
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('open-achievements'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AchievementsScreen(),
                  ),
                ),
                icon: const Icon(Icons.emoji_events_outlined),
                label: Text(AppLocalizations.of(context).profileAchievements),
              ),
              // Panell d'administració (H.U #237): només per a administradors.
              if (profile.isAdmin) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('open-admin-panel'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AdminGate(
                        authApi: _authApi,
                        authSession: _authSession,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: Text(AppLocalizations.of(context).adminPanelTitle),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _leavingAccount ? null : _logout,
                icon: _loggingOut
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout),
                label: Text(
                  _loggingOut
                      ? AppLocalizations.of(context).profileSigningOut
                      : AppLocalizations.of(context).profileLogout,
                ),
              ),
              // H.U #33: eliminar el compte, amb doble confirmació (#308).
              const SizedBox(height: 8),
              TextButton.icon(
                key: const Key('delete-account'),
                style: TextButton.styleFrom(foregroundColor: CaliuColors.red),
                onPressed: _leavingAccount ? null : _deleteAccount,
                icon: _deletingAccount
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_forever_outlined),
                label: Text(
                  _deletingAccount
                      ? AppLocalizations.of(context).profileDeletingAccount
                      : AppLocalizations.of(context).profileDeleteAccount,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      color: CaliuColors.beigeCard,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppLocalizations.of(context).profileAccessAccount,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: CaliuColors.maroon,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (_profileError case final error?) ...[
              const SizedBox(height: 8),
              Text(
                localizeMessage(AppLocalizations.of(context), error),
                style: const TextStyle(color: CaliuColors.red),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _openLogin,
              icon: const Icon(Icons.login),
              label: Text(AppLocalizations.of(context).profileSignIn),
              style: FilledButton.styleFrom(
                backgroundColor: CaliuColors.maroon,
                foregroundColor: Colors.white,
              ),
            ),
            TextButton(
              onPressed: _openRegistration,
              child: Text(AppLocalizations.of(context).profileRegisterPrompt),
            ),
          ],
        ),
      ),
    );
  }
}

enum _LogoutFailureChoice { cancel, retry, local }

enum _DeleteOutcome { deleted, sessionExpired }

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.onDelete, this.googleIdentity});
  final GoogleIdentity? googleIdentity;

  final Future<void> Function(String? password, String? idToken) onDelete;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool get canUseGoogle =>
      widget.googleIdentity != null || googleSignInConfigured;
  String? _idToken;
  bool _deleting = false;
  bool _obscure = true;
  String? _errorMessage;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_deleting || (_idToken == null && _password.text.isEmpty)) return;
    setState(() {
      _deleting = true;
      _errorMessage = null;
    });
    try {
      await widget.onDelete(_idToken == null ? _password.text : null, _idToken);
      if (mounted) Navigator.pop(context, _DeleteOutcome.deleted);
    } on AuthApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        Navigator.pop(context, _DeleteOutcome.sessionExpired);
        return;
      }
      setState(() {
        _deleting = false;
        _idToken = null;
        _errorMessage = error.message;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _idToken = null;
        _errorMessage = 'i18n.authDeleteAccountError';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.profileDeleteAccountConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            canUseGoogle
                ? l10n.deleteAccountWithGoogle
                : l10n.profileDeleteAccountConfirmBody,
          ),
          if (canUseGoogle && _idToken == null)
            GoogleSignInButton(
              identity: widget.googleIdentity,
              enabled: !_deleting,
              onSignedIn: () {},
              onError: (message) => setState(() => _errorMessage = message),
              onReauthenticate: (token) => setState(() {
                _password.clear();
                _idToken = token;
                _errorMessage = null;
              }),
            ),
          const SizedBox(height: 16),
          if (_idToken == null)
            TextField(
              key: const Key('delete-account-password'),
              controller: _password,
              autofocus: !canUseGoogle,
              enabled: !_deleting,
              obscureText: _obscure,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _delete(),
              decoration: InputDecoration(
                labelText: l10n.loginPassword,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: _obscure
                      ? l10n.loginShowPassword
                      : l10n.loginHidePassword,
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
          if (_errorMessage case final message?) ...[
            const SizedBox(height: 8),
            Text(
              localizeMessage(l10n, message),
              style: const TextStyle(color: CaliuColors.red),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _deleting ? null : () => Navigator.pop(context),
          child: Text(l10n.profileCancel),
        ),
        FilledButton(
          key: const Key('delete-account-confirm'),
          style: FilledButton.styleFrom(
            backgroundColor: CaliuColors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: _deleting || (_idToken == null && _password.text.isEmpty)
              ? null
              : _delete,
          child: Text(
            _deleting
                ? l10n.profileDeletingAccount
                : l10n.profileDeleteAccountConfirm,
          ),
        ),
      ],
    );
  }
}

class _EditUsernameDialog extends StatefulWidget {
  const _EditUsernameDialog({
    required this.username,
    required this.onSave,
    required this.onSessionExpired,
  });

  final String? username;
  final Future<AuthenticatedProfile> Function(String username) onSave;
  final VoidCallback onSessionExpired;

  @override
  State<_EditUsernameDialog> createState() => _EditUsernameDialogState();
}

class _EditUsernameDialogState extends State<_EditUsernameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _saving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.username ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    try {
      final updated = await widget.onSave(_controller.text);
      if (mounted) Navigator.pop(context, updated);
    } on AuthApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        widget.onSessionExpired();
        Navigator.of(context).pop();
        return;
      }
      setState(() {
        _saving = false;
        _errorMessage = error.message;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = 'i18n.profileUpdateError';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context).profileChangeUsername),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _saving ? null : _save(),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).profileUsername,
                border: const OutlineInputBorder(),
              ),
              validator: (value) => AuthValidators.username(
                value,
                strings: AppLocalizations.of(context),
              ),
            ),
            if (_errorMessage case final message?) ...[
              const SizedBox(height: 8),
              Text(
                localizeMessage(AppLocalizations.of(context), message),
                style: const TextStyle(color: CaliuColors.red),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context).profileCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(AppLocalizations.of(context).profileSave),
        ),
      ],
    );
  }
}

class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.health});

  final ApiHealth health;

  @override
  Widget build(BuildContext context) {
    final ok = health.ok;
    final color = ok ? const Color(0xFF2E7D32) : CaliuColors.red;
    final title = ok
        ? AppLocalizations.of(context).profileConnected
        : AppLocalizations.of(context).profileDisconnected;
    final detail = ok
        ? [
            if (health.service != null) health.service!,
            if (health.status != null)
              AppLocalizations.of(context).profileServerStatus(health.status!),
          ].join(' · ')
        : (health.error ?? 'i18n.profileUnknownError');

    return Card(
      color: CaliuColors.beigeCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  ok ? Icons.check_circle : Icons.error_outline,
                  color: color,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              localizeMessage(AppLocalizations.of(context), detail),
              style: const TextStyle(
                color: CaliuColors.textMuted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              health.baseUrl,
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }
}

enum _LanguageChoice { device, ca, es, en }

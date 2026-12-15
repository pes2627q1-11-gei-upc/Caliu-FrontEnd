import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../data/achievement_unlocks.dart';
import '../data/achievements_api.dart';
import '../data/check_in_api.dart';
import '../data/event_when.dart';
import '../data/map_location.dart';
import '../data/user_data_sync.dart';
import '../help/help_faq.dart';
import '../help/help_screen.dart';
import '../l10n/app_localizations.dart';
import '../login_screen.dart';
import '../theme/caliu_colors.dart';
import 'achievement_unlocked_dialog.dart';
import 'login_prompt.dart';

/// Check-in verificat pel servidor (#246 / #247, H.U #42).
///
/// Si el check-in és nou i desbloqueja medalles, ho avisa amb un diàleg
/// (H.U #18, tasca #250).
///
/// Un cop fet, el botó passa a «Check-in fet» (ple, amb un tic), com «Hi
/// aniré» quan es marca (#434). En obrir la fitxa, i cada cop que s'inicia o
/// es tanca sessió, es consulta si l'usuari ja hi havia fet check-in
/// (`GET /events/{id}/check-in`); tornar-lo a tocar només ho recorda.
class CheckInButton extends StatefulWidget {
  const CheckInButton({
    super.key,
    required this.eventId,
    this.api,
    this.locationService,
    this.currentPosition,
    this.loginBuilder,
    this.achievementsApi,
    this.achievementsBuilder,
    this.loadStatus,
    this.sessionChanges,
  });

  final String eventId;
  final CheckInApi? api;
  final MapLocationService? locationService;
  final Future<Position> Function()? currentPosition;
  final WidgetBuilder? loginBuilder;

  /// Assoliments per saber quines medalles desbloqueja el check-in. Per
  /// defecte, el backend; si els tests injecten [api] però no aquest, no es
  /// consulten.
  final AchievementsApi? achievementsApi;

  /// Per als tests; per defecte, la pantalla d'Assoliments.
  final WidgetBuilder? achievementsBuilder;

  /// Si es consulta si l'usuari ja hi ha fet check-in. Per defecte, sí; si els
  /// tests injecten [api] però no ho demanen, no es consulta.
  final bool? loadStatus;

  /// Canvis de sessió que tornen a consultar l'estat. Per defecte,
  /// [UserDataSync.sessionVersion] de l'app.
  final Listenable? sessionChanges;

  @override
  State<CheckInButton> createState() => _CheckInButtonState();
}

class _CheckInButtonState extends State<CheckInButton> {
  late final _api = widget.api ?? CheckInApi();
  late final _location = widget.locationService ?? MapLocationService();
  late final AchievementsApi? _achievements =
      widget.achievementsApi ??
      (widget.api == null ? createAchievementsApi() : null);
  bool _busy = false;

  /// Ja hi ha fet check-in (#434): per la consulta de l'estat o perquè
  /// s'acaba de fer.
  bool _done = false;

  late final bool _loadsStatus = widget.loadStatus ?? widget.api == null;
  Listenable? _sessionChanges;

  /// Canvia a cada consulta de l'estat i a cada check-in: una resposta que
  /// arriba tard (d'abans d'un canvi de sessió) ja no pinta res.
  int _statusRequest = 0;

  @override
  void initState() {
    super.initState();
    if (!_loadsStatus) return;
    _sessionChanges =
        widget.sessionChanges ?? UserDataSync.shared.sessionVersion;
    _sessionChanges!.addListener(_loadStatus);
    _loadStatus();
  }

  /// Si l'usuari ja hi ha fet check-in. És opcional: sense sessió el botó
  /// torna a «Fer check-in», i si la consulta falla es queda com estava.
  Future<void> _loadStatus() async {
    final request = ++_statusRequest;
    try {
      if (!await _api.hasSession()) {
        if (mounted && request == _statusRequest && _done) {
          setState(() => _done = false);
        }
        return;
      }
      final status = await _api.fetchStatus(widget.eventId);
      if (!mounted || request != _statusRequest) return;
      setState(() => _done = status.checkedIn);
    } catch (_) {
      // Sense l'estat, el check-in continua funcionant igual.
    }
  }

  @override
  void dispose() {
    _sessionChanges?.removeListener(_loadStatus);
    if (widget.api == null) _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    if (_done && !_busy) {
      return Semantics(
        checked: true,
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const ValueKey('check-in-button'),
            onPressed: () => _show(strings.checkInAlreadyConfirmed),
            icon: const Icon(Icons.check_circle),
            label: Text(strings.checkInDone),
            style: FilledButton.styleFrom(
              backgroundColor: CaliuColors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        key: const ValueKey('check-in-button'),
        onPressed: _busy ? null : _checkIn,
        icon: _busy
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: strings.checkInLoading,
                ),
              )
            : const Icon(Icons.how_to_reg_outlined),
        label: Text(_busy ? strings.checkInLoading : strings.checkInButton),
        style: OutlinedButton.styleFrom(foregroundColor: CaliuColors.red),
      ),
    );
  }

  bool _granted(LocationPermission permission) =>
      permission == LocationPermission.whileInUse ||
      permission == LocationPermission.always;

  Future<bool> _ensureLocationPermission() async {
    if (!await _location.isLocationAllowed()) {
      if (mounted) _show(AppLocalizations.of(context).mapBannerDisabledByUser);
      return false;
    }
    if (!await _location.isServiceEnabled()) {
      if (mounted) _show(AppLocalizations.of(context).mapBannerServiceOff);
      return false;
    }
    var permission = await _location.checkPermission();
    if (!_granted(permission) &&
        permission != LocationPermission.deniedForever) {
      permission = await _location.requestPermission();
    }
    final granted = _granted(permission);
    if (!granted && mounted) {
      _show(AppLocalizations.of(context).checkInLocationRequired);
    }
    return granted;
  }

  Future<bool> _login() => requestLogin(
    context,
    icon: Icons.how_to_reg_outlined,
    title: AppLocalizations.of(context).checkInButton,
    message: AppLocalizations.of(context).checkInSessionRequired,
    loginBuilder: widget.loginBuilder ?? (_) => const LoginScreen(),
  );

  /// Catàleg amb el progrés actual, o null si no es pot consultar: l'avís
  /// de medalles és opcional i mai no ha de fer fallar el check-in.
  Future<List<Achievement>?> _fetchAchievements() async {
    final api = _achievements;
    if (api == null) return null;
    try {
      return await api.fetchAchievements();
    } catch (_) {
      return null;
    }
  }

  Future<void> _checkIn() async {
    if (_busy) return;
    setState(() => _busy = true);
    var unlocked = const <Achievement>[];
    try {
      final hasSession = await _api.hasSession();
      if (!mounted) return;
      if (!hasSession && !await _login()) return;
      // Estat de les medalles abans del check-in, mentre es demana la
      // ubicació (tasca #250). S'espera abans del POST: si el servidor la
      // respongués després de registrar l'assistència, ja inclouria la
      // medalla nova i l'avís no sortiria.
      final before = _fetchAchievements();
      if (!mounted || !await _ensureLocationPermission()) return;
      if (!mounted) return;
      final position =
          await (widget.currentPosition?.call() ??
              Geolocator.getCurrentPosition(
                desiredAccuracy: LocationAccuracy.high,
                timeLimit: const Duration(seconds: 8),
              ));
      final previous = await before;
      if (!mounted) return;
      final result = await _api.checkIn(
        widget.eventId,
        lat: position.latitude,
        lng: position.longitude,
        accuracy: position.accuracy,
      );
      if (!result.alreadyCheckedIn) {
        final current = previous == null ? null : await _fetchAchievements();
        if (previous != null && current != null) {
          unlocked = newlyUnlocked(previous, current);
        }
      }
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      _statusRequest++; // una consulta de l'estat que arribi ara ja no compta
      setState(() => _done = true);
      _show(
        result.alreadyCheckedIn
            ? strings.checkInAlreadyConfirmed
            : strings.checkInConfirmed,
      );
    } on CheckInException catch (error) {
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      // Si el problema és la distància, l'hora o la ubicació, l'avís porta a
      // la pregunta freqüent que explica les condicions del check-in.
      final explainable = switch (error.failure) {
        CheckInFailure.tooFar ||
        CheckInFailure.outsideTimeWindow ||
        CheckInFailure.lowAccuracy => true,
        _ => false,
      };
      _show(helpAction: explainable, switch (error.failure) {
        CheckInFailure.tooFar => strings.checkInTooFar(checkInRadiusMeters),
        CheckInFailure.outsideTimeWindow => strings.checkInOutsideTimeWindow(
          checkInGrace.inMinutes,
        ),
        CheckInFailure.lowAccuracy => strings.checkInLowAccuracy,
        CheckInFailure.noLocation => strings.checkInNoLocation,
        CheckInFailure.invalidRequest => strings.checkInInvalidRequest,
        CheckInFailure.unauthorized => strings.checkInSessionRequired,
        CheckInFailure.notFound => strings.checkInNotFound,
        CheckInFailure.network => strings.checkInNetworkError,
        CheckInFailure.invalidResponse => strings.checkInResponseError,
        CheckInFailure.unknown => strings.checkInError,
      });
      if (error.failure == CheckInFailure.unauthorized) await _login();
    } catch (_) {
      if (mounted) _show(AppLocalizations.of(context).mapBannerGpsFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (unlocked.isNotEmpty && mounted) {
      await showAchievementsUnlocked(
        context,
        unlocked,
        achievementsBuilder: widget.achievementsBuilder,
      );
    }
  }

  void _show(String message, {bool helpAction = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: helpAction
              ? SnackBarAction(
                  key: const ValueKey('check-in-help'),
                  label: AppLocalizations.of(context).helpTitle,
                  onPressed: () {
                    if (!mounted) return;
                    openHelp(
                      context,
                      section: HelpSection.faqs,
                      faqId: HelpFaqIds.checkIn,
                    );
                  },
                )
              : null,
        ),
      );
  }
}

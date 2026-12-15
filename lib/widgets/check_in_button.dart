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

/// Check-in verified by the server (#246 / #247, H.U #42).
///
/// If the check-in is new and unlocks medals, it announces it with a dialog
/// (H.U #18, task #250).
///
/// Once done, the button becomes «Check-in fet» (filled, with a tick), like «Hi
/// aniré» when marked (#434). When opening the detail, and every time the user
/// signs in or out, it queries whether the user had already checked in
/// (`GET /events/{id}/check-in`); tapping it again only reminds them.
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

  /// Achievements to know which medals the check-in unlocks. By
  /// default, the backend; if the tests inject [api] but not this one, they are
  /// not queried.
  final AchievementsApi? achievementsApi;

  /// For tests; by default, the Achievements screen.
  final WidgetBuilder? achievementsBuilder;

  /// Whether it is queried if the user has already checked in. By default, yes;
  /// if the tests inject [api] but do not ask for it, it is not queried.
  final bool? loadStatus;

  /// Session changes that query the state again. By default,
  /// the app's [UserDataSync.sessionVersion].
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

  /// Already checked in (#434): from the state query or because
  /// it has just been done.
  bool _done = false;

  late final bool _loadsStatus = widget.loadStatus ?? widget.api == null;
  Listenable? _sessionChanges;

  /// Changes on every state query and every check-in: a response that
  /// arrives late (from before a session change) no longer paints anything.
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

  /// Whether the user has already checked in. It is optional: without a session
  /// the button goes back to «Fer check-in», and if the query fails it stays as
  /// it was.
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
      // Without the state, the check-in keeps working the same.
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

  /// Catalog with the current progress, or null if it cannot be queried: the
  /// medal notice is optional and must never make the check-in fail.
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
      // Medal state before the check-in, while the location is being
      // requested (task #250). It is awaited before the POST: if the server
      // answered it after registering the attendance, it would already include
      // the new medal and the notice would not appear.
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
      _statusRequest++; // a state query arriving now no longer counts
      setState(() => _done = true);
      _show(
        result.alreadyCheckedIn
            ? strings.checkInAlreadyConfirmed
            : strings.checkInConfirmed,
      );
    } on CheckInException catch (error) {
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      // If the problem is the distance, the time or the location, the notice
      // leads to the FAQ that explains the check-in conditions.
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

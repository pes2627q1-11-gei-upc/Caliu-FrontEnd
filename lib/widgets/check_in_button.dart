import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../data/check_in_api.dart';
import '../data/map_location.dart';
import '../l10n/app_localizations.dart';
import '../login_screen.dart';
import '../map_view.dart';
import '../theme/caliu_colors.dart';
import 'login_prompt.dart';

/// Check-in verificat pel servidor (#246 / #247, H.U #42).
class CheckInButton extends StatefulWidget {
  const CheckInButton({
    super.key,
    required this.eventId,
    this.api,
    this.locationService,
    this.currentPosition,
    this.locationPermissionBuilder,
    this.loginBuilder,
  });

  final String eventId;
  final CheckInApi? api;
  final MapLocationService? locationService;
  final Future<Position> Function()? currentPosition;
  final WidgetBuilder? locationPermissionBuilder;
  final WidgetBuilder? loginBuilder;

  @override
  State<CheckInButton> createState() => _CheckInButtonState();
}

class _CheckInButtonState extends State<CheckInButton> {
  late final _api = widget.api ?? CheckInApi();
  late final _location = widget.locationService ?? MapLocationService();
  bool _busy = false;

  @override
  void dispose() {
    if (widget.api == null) _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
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
    // Integració #301: abans de consultar GPS/permisos, comprovar useLocation.
    // Si és false, mostrar un missatge per activar-la i retornar false.
    // La preferència encara no existeix a development; no se'n simula el valor.
    if (!await _location.isServiceEnabled()) {
      if (mounted) _show(AppLocalizations.of(context).mapBannerServiceOff);
      return false;
    }
    if (_granted(await _location.checkPermission())) return true;
    if (!mounted) return false;
    final strings = AppLocalizations.of(context);
    final openMap = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.mapRationaleTitle),
        content: Text(strings.checkInLocationRequired),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.mapRationaleNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.checkInOpenMap),
          ),
        ],
      ),
    );
    if (openMap != true || !mounted) return false;
    // #299 és privat de MapView: s'invoca la pantalla existent, sense moure,
    // duplicar ni modificar el seu flux de permisos, denegacions i configuració.
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder:
            widget.locationPermissionBuilder ??
            (_) => MapView(locationService: _location),
      ),
    );
    if (!mounted) return false;
    if (!await _location.isServiceEnabled()) {
      if (mounted) _show(AppLocalizations.of(context).mapBannerServiceOff);
      return false;
    }
    final granted = _granted(await _location.checkPermission());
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

  Future<void> _checkIn() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final hasSession = await _api.hasSession();
      if (!mounted) return;
      if (!hasSession && !await _login()) return;
      if (!mounted || !await _ensureLocationPermission()) return;
      if (!mounted) return;
      final position =
          await (widget.currentPosition?.call() ??
              Geolocator.getCurrentPosition(
                desiredAccuracy: LocationAccuracy.high,
                timeLimit: const Duration(seconds: 8),
              ));
      if (!mounted) return;
      final result = await _api.checkIn(
        widget.eventId,
        lat: position.latitude,
        lng: position.longitude,
        accuracy: position.accuracy,
      );
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      _show(
        result.alreadyCheckedIn
            ? strings.checkInAlreadyConfirmed
            : strings.checkInConfirmed,
      );
    } on CheckInException catch (error) {
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      _show(switch (error.failure) {
        CheckInFailure.tooFar => strings.checkInTooFar,
        CheckInFailure.outsideTimeWindow => strings.checkInOutsideTimeWindow,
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
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

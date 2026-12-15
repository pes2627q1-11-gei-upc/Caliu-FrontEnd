import 'package:flutter/foundation.dart';

import 'auth_api.dart';
import 'auth_session.dart';
import 'search_radius.dart';

/// Activity radius saved in the user preferences (H.U #9).
///
/// It is the default value of the map and the search (task #125): it is loaded
/// when opening the app and signing in, updated when saving the preferences and
/// forgotten when signing out.
class PreferredRadius extends ChangeNotifier {
  PreferredRadius({AuthApi? api, AuthSessionStore? session})
    : _api = api ?? AuthApi(),
      _session = session ?? AuthSession();

  /// App instance. Tests inject their own.
  static final PreferredRadius shared = PreferredRadius();

  final AuthApi _api;
  final AuthSessionStore _session;

  /// Radius in km, or null if none is saved (or there is no session).
  double? get km => _km;
  double? _km;

  /// The last change was saved by the user in Preferences (it is not a load).
  /// Then the new radius is applied even if the filter was changed by hand.
  bool get savedByUser => _savedByUser;
  bool _savedByUser = false;

  int _generation = 0;

  /// Reads the radius from the preferences. Without a session there is none; if
  /// the request fails, the existing value is kept.
  Future<void> load() async {
    final generation = ++_generation;
    double? km;
    try {
      final token = await _session.readToken();
      if (token != null && token.isNotEmpty) {
        km = (await _api.fetchUserPreferences(token)).proximitatKm;
      }
    } catch (_) {
      return;
    }
    if (generation != _generation) return;
    _savedByUser = false;
    _set(km);
  }

  /// New value saved from the preferences screen.
  void set(double? km) {
    ++_generation;
    _savedByUser = true;
    _set(km);
  }

  /// On sign-out or session expiry.
  void clear() {
    ++_generation;
    _savedByUser = false;
    _set(null);
  }

  void _set(double? km) {
    if (km == _km) return;
    _km = km;
    notifyListeners();
  }
}

/// Applies the preferences radius as the default value of [radius]
/// (the filter shared by the map and the search, task #125).
///
/// If the user changes or removes the radius by hand, a preferences load
/// (opening the app or signing in) does not overwrite it; however, when they
/// save a new radius in Preferences, it is applied. On sign-out the radius is
/// only removed if it was the preferences one. Returns the function to stop
/// listening.
VoidCallback bindPreferredRadius(
  PreferredRadius preferred,
  SearchRadius radius,
) {
  double? applied;

  // The current radius is the one set by default (or the location is still
  // being obtained to set it).
  bool isDefault() =>
      applied != null && (radius.locating || radius.radiusKm == applied);

  void update() {
    final km = preferred.km;
    final wasDefault = isDefault();
    if (km == null) {
      if (wasDefault) radius.clear();
      applied = null;
      return;
    }
    final untouched = radius.radiusKm == null && !radius.locating;
    if (!wasDefault && !untouched && !preferred.savedByUser) return;
    final value = km.clamp(SearchRadius.minKm, SearchRadius.maxKm).toDouble();
    applied = value;
    radius.apply(value).ignore();
  }

  preferred.addListener(update);
  update();
  return () => preferred.removeListener(update);
}

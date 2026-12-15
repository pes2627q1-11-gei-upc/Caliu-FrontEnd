import 'package:flutter/foundation.dart';

import 'favorite_alerts_api.dart';

/// Push notifications are already integrated (#270, #271, #272). Muting
/// a favorite disables the «Hi aniré» reminder of that event.
/// The bell is enabled by default; it can be disabled with
/// `--dart-define=FAVORITE_ALERTS=false`.
const favoriteAlertsAvailable = bool.fromEnvironment(
  'FAVORITE_ALERTS',
  defaultValue: true,
);

/// Shared state of the favorites' alerts, so the detail bell and the
/// Saved tab bell stay in sync (H.U #52).
///
/// Changes are optimistic: the bell changes instantly and, if the request
/// fails, the change is undone and the error is rethrown so the UI explains it.
class FavoriteAlertsController extends ChangeNotifier {
  FavoriteAlertsController(this._api);

  /// App instance. Tests inject their own.
  static final FavoriteAlertsController shared = FavoriteAlertsController(
    createFavoriteAlertsApi(),
  );

  final FavoriteAlertsApi _api;
  final Set<String> _muted = {};
  final Set<String> _pending = {};

  /// Changes on every load and on clear: stale responses are discarded.
  int _generation = 0;

  /// By default, a favorite's alerts are enabled.
  bool alertsEnabled(String eventId) => !_muted.contains(eventId);

  /// There is an ongoing request for this event.
  bool isPending(String eventId) => _pending.contains(eventId);

  /// Loads which favorites have muted alerts. If it fails (e.g.
  /// without a session), all are considered enabled.
  Future<void> load() async {
    final generation = ++_generation;
    Set<String> muted;
    try {
      muted = await _api.fetchMuted();
    } catch (_) {
      muted = {};
    }
    if (generation != _generation) return;
    _muted
      ..clear()
      ..addAll(muted);
    notifyListeners();
  }

  /// Forgets the state loaded in memory (on sign-out or session expiry).
  void clear() {
    ++_generation;
    _muted.clear();
    _pending.clear();
    notifyListeners();
  }

  /// Enables or mutes the event alerts and returns the new state
  /// (`true` = enabled). Repeated taps during a request are ignored.
  Future<bool> toggle(String eventId) async {
    final wasEnabled = alertsEnabled(eventId);
    if (!_pending.add(eventId)) return wasEnabled;

    _setEnabled(eventId, !wasEnabled);
    try {
      await _api.setAlertsEnabled(eventId, enabled: !wasEnabled);
      return !wasEnabled;
    } catch (_) {
      _setEnabled(eventId, wasEnabled);
      rethrow;
    } finally {
      _pending.remove(eventId);
      notifyListeners();
    }
  }

  void _setEnabled(String eventId, bool enabled) {
    if (enabled) {
      _muted.remove(eventId);
    } else {
      _muted.add(eventId);
    }
    notifyListeners();
  }
}

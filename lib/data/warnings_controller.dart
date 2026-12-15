import 'package:flutter/foundation.dart';

import 'auth_session.dart';
import 'warnings_api.dart';

/// Pending moderation warnings of the account (task #327). They are loaded when
/// opening the app and signing in ([UserDataSync]) and the main screen
/// shows them one by one until the user marks them as read.
///
/// Errors are not shown: if they cannot be loaded, the warning will appear the
/// next time the app is opened.
class WarningsController extends ChangeNotifier {
  WarningsController(this._api);

  /// App instance. Tests inject their own.
  static final WarningsController shared = WarningsController(
    createWarningsApi(session: AuthSession()),
  );

  final WarningsApi _api;

  List<UserWarning> _pending = const [];

  /// Warnings already closed in this session, even if the `PUT` failed:
  /// a later load must not show them again.
  final Set<String> _dismissed = {};

  /// Changes on every load and on clear: stale responses are discarded.
  int _generation = 0;

  /// Warnings to show, from oldest to most recent.
  List<UserWarning> get pending => _pending;

  Future<void> load() async {
    final generation = ++_generation;
    final List<UserWarning> warnings;
    try {
      warnings = await _api.fetchPendingWarnings();
    } catch (_) {
      return;
    }
    if (generation != _generation) return;
    _pending = List.unmodifiable(
      warnings.where((w) => !_dismissed.contains(w.id)),
    );
    notifyListeners();
  }

  /// The user has read the warning: it disappears instantly and the
  /// server is informed so it does not appear again.
  Future<void> markRead(String warningId) async {
    _dismissed.add(warningId);
    final before = _pending.length;
    _pending = List.unmodifiable(_pending.where((w) => w.id != warningId));
    if (_pending.length != before) notifyListeners();
    try {
      await _api.markWarningRead(warningId);
    } catch (_) {
      // It will appear again in another app session.
    }
  }

  /// Forgets the warnings (on sign-out or session expiry).
  void clear() {
    ++_generation;
    _dismissed.clear();
    if (_pending.isEmpty) return;
    _pending = const [];
    notifyListeners();
  }
}

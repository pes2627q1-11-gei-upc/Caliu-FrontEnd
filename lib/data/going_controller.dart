import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_session.dart';
import 'event.dart';
import 'going_api.dart';
import 'push_notifications.dart';

/// Shared «Hi aniré» state (H.U #17), so the detail button and the
/// profile list (task #243) are always in sync.
///
/// Changes are optimistic: the button changes instantly and, if the request
/// fails, the change is undone and the error is rethrown so the UI explains it.
class GoingController extends ChangeNotifier {
  GoingController(this._api, {this.session, this.onMarkedGoing});

  /// App instance. Tests inject their own.
  static final GoingController shared = () {
    final session = AuthSession();
    return GoingController(
      createGoingApi(session: session),
      session: session,
      // Reminders are for «Hi aniré» events: that is when it makes sense to ask
      // for the notification permission (task #272).
      onMarkedGoing: PushNotificationService.shared.enable,
    );
  }();

  /// Called every time the server confirms a new «Hi aniré».
  final void Function()? onMarkedGoing;

  final GoingApi _api;

  /// If null, there is always considered to be a session (tests).
  final AuthSessionStore? session;

  /// Insertion order: the last one is the most recently marked.
  final Map<String, Event> _events = {};

  /// Ongoing requests: they complete (without error) when they finish.
  final Map<String, Future<void>> _inFlight = {};

  /// Optimistic state of the ongoing requests, so a load that finishes
  /// meanwhile does not overwrite it.
  final Map<String, ({Event event, bool going})> _optimistic = {};

  /// Changes confirmed by the server, with the sequence number of when they
  /// were confirmed. A GET already in progress when a change was confirmed
  /// may answer without taking it into account: [load] applies them again.
  final Map<String, ({Event event, bool going, int seq})> _confirmed = {};

  /// Goes up every time the server confirms a change.
  int _confirmedSeq = 0;

  bool _loaded = false;
  bool _loading = false;
  GoingApiException? _error;

  /// Changes on every load and on clear: stale responses are discarded.
  int _loadGeneration = 0;

  /// Only changes on clear: a request from before signing out must not
  /// write its state again (nor undo it) over the new account.
  int _sessionGeneration = 0;

  bool get isLoaded => _loaded;

  bool get isLoading => _loading;

  /// Error of the last load (null if it went fine).
  GoingApiException? get error => _error;

  /// «Hi aniré» events, most recent first.
  List<Event> get events => List.unmodifiable(_events.values.toList().reversed);

  bool isGoing(String eventId) => _events.containsKey(eventId);

  /// There is an ongoing request for this event.
  bool isPending(String eventId) => _inFlight.containsKey(eventId);

  /// Waits for the ongoing request for this event to finish, if there
  /// is one (e.g. "Desfer" right after unmarking it in the #243 list).
  Future<void> settled(String eventId) =>
      _inFlight[eventId] ?? Future<void>.value();

  /// Is there a saved token? If not, login must be requested before marking.
  Future<bool> hasSession() async {
    final session = this.session;
    if (session == null) return true;
    try {
      final token = await session.readToken();
      return token != null && token.isNotEmpty;
    } on Exception {
      return false;
    }
  }

  /// Loads the marked events. Without a session the list stays empty;
  /// with any other error (e.g. no network) the last good
  /// list is kept, so the buttons are not unmarked by mistake. The error is
  /// stored in [error] so the profile tab explains it.
  Future<void> load() async {
    final generation = ++_loadGeneration;
    // Changes confirmed from now on may not appear in the response.
    final confirmedBefore = _confirmedSeq;
    _loading = true;
    notifyListeners();
    List<Event>? going;
    GoingApiException? error;
    try {
      going = await _api.fetchGoing();
    } on GoingApiException catch (e) {
      error = e;
    } catch (_) {
      error = const GoingApiException('i18n.goingLoadError');
    }
    if (generation != _loadGeneration) return;
    if (going != null) {
      _events
        ..clear()
        ..addEntries(going.reversed.map((e) => MapEntry(e.id, e)));
      // Changes confirmed while the GET was in progress and taps that
      // are still in progress override the response.
      for (final change in _confirmed.values) {
        if (change.seq > confirmedBefore) _apply(change.event, change.going);
      }
      for (final pending in _optimistic.values) {
        _apply(pending.event, pending.going);
      }
      // Earlier ones already appear in this response: no need to remember them.
      _confirmed.removeWhere((_, change) => change.seq <= confirmedBefore);
      _loaded = true;
    } else if (error!.isUnauthorized) {
      _events.clear();
      _loaded = false;
    }
    _error = error;
    _loading = false;
    notifyListeners();
  }

  /// Forgets the local state (on sign-out or session expiry).
  void clear() {
    ++_loadGeneration;
    ++_sessionGeneration;
    _events.clear();
    _inFlight.clear();
    _optimistic.clear();
    _confirmed.clear();
    _loaded = false;
    _loading = false;
    _error = null;
    notifyListeners();
  }

  /// Marks or unmarks «Hi aniré» and returns the new state. Repeated taps
  /// while there is an ongoing request are ignored.
  Future<bool> toggle(Event event) async {
    final id = event.id;
    final wasGoing = isGoing(id);
    if (_inFlight.containsKey(id)) return wasGoing;
    final session = _sessionGeneration;
    final done = Completer<void>();
    _inFlight[id] = done.future;
    _optimistic[id] = (event: event, going: !wasGoing);

    _set(event, !wasGoing);
    try {
      await _api.setGoing(event, going: !wasGoing);
      if (session == _sessionGeneration) {
        _confirmed[id] = (event: event, going: !wasGoing, seq: ++_confirmedSeq);
        if (!wasGoing) onMarkedGoing?.call();
      }
      return !wasGoing;
    } catch (_) {
      if (session == _sessionGeneration) _set(event, wasGoing);
      rethrow;
    } finally {
      if (session == _sessionGeneration &&
          identical(_inFlight[id], done.future)) {
        _inFlight.remove(id);
        _optimistic.remove(id);
        notifyListeners();
      }
      done.complete();
    }
  }

  void _set(Event event, bool going) {
    _apply(event, going);
    notifyListeners();
  }

  void _apply(Event event, bool going) {
    if (going) {
      _events[event.id] = event;
    } else {
      _events.remove(event.id);
    }
  }
}

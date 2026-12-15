import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_session.dart';
import 'event.dart';
import 'favorites_api.dart';

/// Shared state of the favorites so the detail heart, the one on the
/// list cards and the Favorites screen are always
/// in sync (H.U #16).
///
/// Changes are optimistic: the heart changes instantly and, if the request
/// fails, the change is undone and the error is rethrown so the UI explains it.
class FavoritesController extends ChangeNotifier {
  FavoritesController(this._api, {this.session});

  /// App instance. Tests inject their own.
  static final FavoritesController shared = () {
    final session = AuthSession();
    return FavoritesController(
      createFavoritesApi(session: session),
      session: session,
    );
  }();

  final FavoritesApi _api;

  /// If null, there is always considered to be a session (tests).
  final AuthSessionStore? session;

  /// Insertion order: the last one is the most recent favorite.
  final Map<String, Event> _events = {};

  /// Ongoing requests: they complete (without error) when they finish.
  final Map<String, Future<void>> _inFlight = {};
  bool _loaded = false;
  bool _loading = false;
  FavoritesApiException? _error;

  /// Changes on every load and on clear: a response from a previous load
  /// (e.g. from before signing out) must not write anything.
  int _generation = 0;

  bool get isLoaded => _loaded;

  bool get isLoading => _loading;

  /// Error of the last load (null if it went fine).
  FavoritesApiException? get error => _error;

  /// Favorites, most recent first.
  List<Event> get favorites =>
      List.unmodifiable(_events.values.toList().reversed);

  bool isFavorite(String eventId) => _events.containsKey(eventId);

  /// There is an ongoing request for this event.
  bool isPending(String eventId) => _inFlight.containsKey(eventId);

  /// Waits for the ongoing request for this event to finish, if there
  /// is one (e.g. "Desfer" right after removing it, task #167).
  Future<void> settled(String eventId) =>
      _inFlight[eventId] ?? Future<void>.value();

  /// Is there a saved token? If not, login must be requested before marking
  /// (#191).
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

  /// Forgets the favorites loaded in memory (on sign-out or session expiry).
  void clear() {
    ++_generation;
    _loading = false;
    _events.clear();
    _inFlight.clear();
    _loaded = false;
    _error = null;
    notifyListeners();
  }

  /// Loads the favorites from the server. If it fails, the list stays empty and
  /// the error is stored in [error] so the Favorites screen explains it.
  Future<void> load() async {
    final generation = ++_generation;
    _loading = true;
    notifyListeners();
    try {
      final favorites = await _api.fetchFavorites();
      if (generation != _generation) return;
      _events
        ..clear()
        ..addEntries(favorites.reversed.map((e) => MapEntry(e.id, e)));
      _loaded = true;
      _error = null;
    } on FavoritesApiException catch (e) {
      if (generation != _generation) return;
      _events.clear();
      _error = e;
    } catch (_) {
      if (generation != _generation) return;
      _events.clear();
      _error = const FavoritesApiException('i18n.favoritesControllerLoadError');
    } finally {
      if (generation == _generation) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  /// Adds or removes [event] from the favorites and returns the new state.
  ///
  /// While there is an ongoing request for the same event, repeated
  /// taps are ignored and the current state is returned.
  Future<bool> toggle(Event event) async {
    final id = event.id;
    final wasFavorite = _events.containsKey(id);
    if (_inFlight.containsKey(id)) return wasFavorite;
    final done = Completer<void>();
    _inFlight[id] = done.future;

    _setFavorite(event, !wasFavorite);
    try {
      if (wasFavorite) {
        await _api.removeFavorite(id);
      } else {
        await _api.addFavorite(event);
      }
      return !wasFavorite;
    } catch (_) {
      _setFavorite(event, wasFavorite);
      rethrow;
    } finally {
      if (identical(_inFlight[id], done.future)) _inFlight.remove(id);
      done.complete();
      notifyListeners();
    }
  }

  void _setFavorite(Event event, bool favorite) {
    if (favorite) {
      _events[event.id] = event;
    } else {
      _events.remove(event.id);
    }
    notifyListeners();
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_session.dart';
import 'event.dart';
import 'going_api.dart';

/// Estat compartit de «Hi aniré» (H.U #17), perquè el botó de la fitxa i la
/// llista del perfil (tasca #243) estiguin sempre sincronitzats.
///
/// Els canvis són optimistes: el botó canvia a l'instant i, si la petició
/// falla, es desfà el canvi i es rellança l'error perquè la UI l'expliqui.
class GoingController extends ChangeNotifier {
  GoingController(this._api, {this.session});

  /// Instància de l'app. Els tests n'injecten una de pròpia.
  static final GoingController shared = () {
    final session = AuthSession();
    return GoingController(createGoingApi(session: session), session: session);
  }();

  final GoingApi _api;

  /// Si és null, es considera que sempre hi ha sessió (tests).
  final AuthSessionStore? session;

  /// Ordre d'inserció: l'últim és el marcat més recentment.
  final Map<String, Event> _events = {};

  /// Peticions en curs: es completen (sense error) quan acaben.
  final Map<String, Future<void>> _inFlight = {};
  bool _loaded = false;
  bool _loading = false;
  GoingApiException? _error;

  bool get isLoaded => _loaded;

  bool get isLoading => _loading;

  /// Error de l'última càrrega (null si ha anat bé).
  GoingApiException? get error => _error;

  /// Esdeveniments «Hi aniré», el més recent primer.
  List<Event> get events => List.unmodifiable(_events.values.toList().reversed);

  bool isGoing(String eventId) => _events.containsKey(eventId);

  /// Hi ha una petició en curs per a aquest esdeveniment.
  bool isPending(String eventId) => _inFlight.containsKey(eventId);

  /// Espera que acabi la petició en curs per a aquest esdeveniment, si n'hi
  /// ha (p. ex. "Desfer" just després de desmarcar-lo a la llista #243).
  Future<void> settled(String eventId) =>
      _inFlight[eventId] ?? Future<void>.value();

  /// Hi ha un token desat? Si no, cal demanar login abans de marcar.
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

  /// Carrega els esdeveniments marcats. Si falla (p. ex. sense sessió), la
  /// llista queda buida i l'error es guarda a [error] perquè la pestanya
  /// del perfil (tasca #243) l'expliqui.
  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      final going = await _api.fetchGoing();
      _events
        ..clear()
        ..addEntries(going.reversed.map((e) => MapEntry(e.id, e)));
      _loaded = true;
      _error = null;
    } on GoingApiException catch (e) {
      _events.clear();
      _error = e;
    } catch (_) {
      _events.clear();
      _error = const GoingApiException(
        'No s\'han pogut carregar els teus plans',
      );
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Oblida l'estat local (en tancar o caducar la sessió).
  void clear() {
    _events.clear();
    _inFlight.clear();
    _loaded = false;
    _error = null;
    notifyListeners();
  }

  /// Marca o desmarca «Hi aniré» i retorna el nou estat. Els tocs repetits
  /// mentre hi ha una petició en curs s'ignoren.
  Future<bool> toggle(Event event) async {
    final id = event.id;
    final wasGoing = isGoing(id);
    if (_inFlight.containsKey(id)) return wasGoing;
    final done = Completer<void>();
    _inFlight[id] = done.future;

    _set(event, !wasGoing);
    try {
      await _api.setGoing(event, going: !wasGoing);
      return !wasGoing;
    } catch (_) {
      _set(event, wasGoing);
      rethrow;
    } finally {
      if (identical(_inFlight[id], done.future)) _inFlight.remove(id);
      done.complete();
      notifyListeners();
    }
  }

  void _set(Event event, bool going) {
    if (going) {
      _events[event.id] = event;
    } else {
      _events.remove(event.id);
    }
    notifyListeners();
  }
}

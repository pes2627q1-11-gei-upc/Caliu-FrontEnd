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
  final Set<String> _pending = {};

  /// Canvia en cada càrrega i en netejar: es descarten respostes antigues.
  int _loadGeneration = 0;

  /// Canvia només en netejar: una petició d'abans de tancar sessió no ha de
  /// tornar a escriure el seu estat (ni desfer-lo) sobre el compte nou.
  int _sessionGeneration = 0;

  /// Esdeveniments «Hi aniré», el més recent primer.
  List<Event> get events => List.unmodifiable(_events.values.toList().reversed);

  bool isGoing(String eventId) => _events.containsKey(eventId);

  /// Hi ha una petició en curs per a aquest esdeveniment.
  bool isPending(String eventId) => _pending.contains(eventId);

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

  /// Carrega els esdeveniments marcats. Sense sessió la llista queda buida;
  /// amb qualsevol altre error (p. ex. sense xarxa) es conserva l'última
  /// llista bona, perquè els botons no es desmarquin per error.
  Future<void> load() async {
    final generation = ++_loadGeneration;
    List<Event>? going;
    var unauthorized = false;
    try {
      going = await _api.fetchGoing();
    } on GoingApiException catch (e) {
      unauthorized = e.isUnauthorized;
    } catch (_) {
      // Es conserva el que hi havia.
    }
    if (generation != _loadGeneration) return;
    if (going != null) {
      _events
        ..clear()
        ..addEntries(going.reversed.map((e) => MapEntry(e.id, e)));
    } else if (unauthorized) {
      _events.clear();
    } else {
      return;
    }
    notifyListeners();
  }

  /// Oblida l'estat local (en tancar o caducar la sessió).
  void clear() {
    ++_loadGeneration;
    ++_sessionGeneration;
    _events.clear();
    _pending.clear();
    notifyListeners();
  }

  /// Marca o desmarca «Hi aniré» i retorna el nou estat. Els tocs repetits
  /// mentre hi ha una petició en curs s'ignoren.
  Future<bool> toggle(Event event) async {
    final id = event.id;
    final wasGoing = isGoing(id);
    if (!_pending.add(id)) return wasGoing;

    final session = _sessionGeneration;
    _set(event, !wasGoing);
    try {
      await _api.setGoing(event, going: !wasGoing);
      return !wasGoing;
    } catch (_) {
      if (session == _sessionGeneration) _set(event, wasGoing);
      rethrow;
    } finally {
      if (session == _sessionGeneration) {
        _pending.remove(id);
        notifyListeners();
      }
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

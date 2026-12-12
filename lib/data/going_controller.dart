import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_session.dart';
import 'event.dart';
import 'going_api.dart';
import 'push_notifications.dart';

/// Estat compartit de «Hi aniré» (H.U #17), perquè el botó de la fitxa i la
/// llista del perfil (tasca #243) estiguin sempre sincronitzats.
///
/// Els canvis són optimistes: el botó canvia a l'instant i, si la petició
/// falla, es desfà el canvi i es rellança l'error perquè la UI l'expliqui.
class GoingController extends ChangeNotifier {
  GoingController(this._api, {this.session, this.onMarkedGoing});

  /// Instància de l'app. Els tests n'injecten una de pròpia.
  static final GoingController shared = () {
    final session = AuthSession();
    return GoingController(
      createGoingApi(session: session),
      session: session,
      // Els recordatoris són dels «Hi aniré»: és quan té sentit demanar el
      // permís de notificacions (tasca #272).
      onMarkedGoing: PushNotificationService.shared.enable,
    );
  }();

  /// Es crida cada cop que el servidor confirma un «Hi aniré» nou.
  final void Function()? onMarkedGoing;

  final GoingApi _api;

  /// Si és null, es considera que sempre hi ha sessió (tests).
  final AuthSessionStore? session;

  /// Ordre d'inserció: l'últim és el marcat més recentment.
  final Map<String, Event> _events = {};

  /// Peticions en curs: es completen (sense error) quan acaben.
  final Map<String, Future<void>> _inFlight = {};

  /// Estat optimista de les peticions en curs, perquè una càrrega que acaba
  /// mentrestant no el trepitgi.
  final Map<String, ({Event event, bool going})> _optimistic = {};

  /// Canvis confirmats pel servidor, amb el número d'ordre de quan es van
  /// confirmar. Un GET que ja era en curs quan es va confirmar un canvi el
  /// pot respondre sense tenir-lo en compte: [load] els torna a aplicar.
  final Map<String, ({Event event, bool going, int seq})> _confirmed = {};

  /// Puja cada cop que el servidor confirma un canvi.
  int _confirmedSeq = 0;

  bool _loaded = false;
  bool _loading = false;
  GoingApiException? _error;

  /// Canvia en cada càrrega i en netejar: es descarten respostes antigues.
  int _loadGeneration = 0;

  /// Canvia només en netejar: una petició d'abans de tancar sessió no ha de
  /// tornar a escriure el seu estat (ni desfer-lo) sobre el compte nou.
  int _sessionGeneration = 0;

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

  /// Carrega els esdeveniments marcats. Sense sessió la llista queda buida;
  /// amb qualsevol altre error (p. ex. sense xarxa) es conserva l'última
  /// llista bona, perquè els botons no es desmarquin per error. L'error es
  /// guarda a [error] perquè la pestanya del perfil l'expliqui.
  Future<void> load() async {
    final generation = ++_loadGeneration;
    // Els canvis confirmats a partir d'ara poden no sortir a la resposta.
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
      // Els canvis confirmats mentre el GET era en curs i els tocs que
      // encara són en curs manen sobre la resposta.
      for (final change in _confirmed.values) {
        if (change.seq > confirmedBefore) _apply(change.event, change.going);
      }
      for (final pending in _optimistic.values) {
        _apply(pending.event, pending.going);
      }
      // Els anteriors ja surten a aquesta resposta: no cal recordar-los.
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

  /// Oblida l'estat local (en tancar o caducar la sessió).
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

  /// Marca o desmarca «Hi aniré» i retorna el nou estat. Els tocs repetits
  /// mentre hi ha una petició en curs s'ignoren.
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

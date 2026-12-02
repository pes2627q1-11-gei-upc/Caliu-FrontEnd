import 'auth_session.dart';
import 'event.dart';

class GoingApiException implements Exception {
  const GoingApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// L'usuari no té sessió: la UI ha de demanar login.
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Esdeveniments marcats amb «Hi aniré» per l'usuari autenticat (H.U #17).
///
/// El backend encara no té els endpoints (tasca #241). Contracte proposat,
/// seguint el dels preferits:
/// - `GET /users/me/going` → `{ "items": [Event] }`, el més recent primer.
/// - `PUT /users/me/going/{eventId}` → 204. Si ja hi era, no fa res.
/// - `DELETE /users/me/going/{eventId}` → 204. Si no hi era, no fa res.
abstract interface class GoingApi {
  /// Esdeveniments «Hi aniré», el més recent primer.
  Future<List<Event>> fetchGoing();

  /// Marca o desmarca «Hi aniré» per a [event].
  Future<void> setGoing(Event event, {required bool going});
}

/// Instància que fa servir l'app. Mentre no hi hagi backend (tasca #241),
/// és la simulada: l'estat es manté mentre l'app és oberta.
GoingApi createGoingApi({AuthSessionStore? session}) =>
    MockGoingApi(session: session ?? AuthSession());

/// Implementació en memòria. També la fan servir els tests.
///
/// Guarda els plans de cada compte per separat (per token), perquè si al
/// mateix mòbil entra un altre compte no vegi els plans de l'anterior.
class MockGoingApi implements GoingApi {
  MockGoingApi({
    this.session,
    List<Event> seed = const [],
    String? seedToken,
    this.latency = const Duration(milliseconds: 300),
  }) {
    final going = _accounts.putIfAbsent(seedToken, () => {});
    for (final event in seed.reversed) {
      going[event.id] = event;
    }
  }

  /// Si és null no es comprova la sessió (un sol compte, per als tests).
  final AuthSessionStore? session;

  /// Retard artificial per simular la xarxa (zero als tests).
  final Duration latency;

  /// Plans de cada compte. Ordre d'inserció: l'últim és el més recent.
  final Map<String?, Map<String, Event>> _accounts = {};

  @override
  Future<List<Event>> fetchGoing() async {
    final going = await _simulateRequest();
    return going.values.toList().reversed.toList(growable: false);
  }

  @override
  Future<void> setGoing(Event event, {required bool going}) async {
    final account = await _simulateRequest();
    if (event.id.isEmpty) {
      throw const GoingApiException('i18n.goingEventMissing', statusCode: 400);
    }
    if (going) {
      account.putIfAbsent(event.id, () => event);
    } else {
      account.remove(event.id);
    }
  }

  /// Retorna els plans del compte amb sessió.
  Future<Map<String, Event>> _simulateRequest() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final session = this.session;
    String? token;
    if (session != null) {
      token = await session.readToken();
      if (token == null || token.isEmpty) {
        throw const GoingApiException(
          'i18n.goingSessionRequired',
          statusCode: 401,
        );
      }
    }
    return _accounts.putIfAbsent(token, () => {});
  }
}

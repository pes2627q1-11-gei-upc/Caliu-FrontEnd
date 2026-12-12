import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/going_api.dart';

// «Hi aniré» simulat en memòria, només per als tests. L'app fa servir sempre
// el backend (tasca #241).

/// Implementació en memòria, només per als tests.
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

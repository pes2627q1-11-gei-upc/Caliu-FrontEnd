import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/going_api.dart';

// In-memory mocked «Hi aniré», for tests only. The app always uses
// the backend (task #241).

/// In-memory implementation, for tests only.
///
/// It stores the plans of each account separately (per token), so if another
/// account signs in on the same phone it does not see the previous one's plans.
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

  /// If null, the session is not checked (a single account, for tests).
  final AuthSessionStore? session;

  /// Artificial delay to simulate the network (zero in tests).
  final Duration latency;

  /// Plans of each account. Insertion order: the last one is the most recent.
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

  /// Returns the plans of the signed-in account.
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

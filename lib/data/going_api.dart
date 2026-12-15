import 'auth_session.dart';
import 'event.dart';
import 'going_http_api.dart';

class GoingApiException implements Exception {
  const GoingApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// The user has no session: the UI must ask for login.
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Events marked with «Hi aniré» by the authenticated user (H.U #17).
///
/// Backend endpoints (task #241): see [HttpGoingApi].
abstract interface class GoingApi {
  /// «Hi aniré» events, most recent first.
  Future<List<Event>> fetchGoing();

  /// Marks or unmarks «Hi aniré» for [event].
  Future<void> setGoing(Event event, {required bool going});
}

/// Instance used by the app: always the backend. The mocked
/// implementation (`MockGoingApi`) is only used by tests.
GoingApi createGoingApi({AuthSessionStore? session}) =>
    HttpGoingApi(session: session);

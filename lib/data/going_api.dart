import 'auth_session.dart';
import 'event.dart';
import 'going_http_api.dart';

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
/// Endpoints del backend (tasca #241): vegeu [HttpGoingApi].
abstract interface class GoingApi {
  /// Esdeveniments «Hi aniré», el més recent primer.
  Future<List<Event>> fetchGoing();

  /// Marca o desmarca «Hi aniré» per a [event].
  Future<void> setGoing(Event event, {required bool going});
}

/// Instància que fa servir l'app: sempre el backend. La implementació
/// simulada (`MockGoingApi`) només la fan servir els tests.
GoingApi createGoingApi({AuthSessionStore? session}) =>
    HttpGoingApi(session: session);

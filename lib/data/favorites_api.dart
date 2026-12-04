import 'auth_session.dart';
import 'event.dart';
import 'favorites_http_api.dart';

class FavoritesApiException implements Exception {
  const FavoritesApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// L'usuari no té sessió: la UI ha de demanar login (tasca #191).
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Preferits de l'usuari autenticat (H.U #16).
///
/// Endpoints del backend (OpenAPI): `GET` i `POST /users/me/favorites`, i
/// `DELETE /users/me/favorites/{eventId}`. Vegeu [HttpFavoritesApi].
abstract interface class FavoritesApi {
  /// Preferits de l'usuari, el més recent primer.
  Future<List<Event>> fetchFavorites();

  /// Afegeix [event] als preferits. Si ja hi és, no fa res.
  Future<void> addFavorite(Event event);

  /// Treu l'esdeveniment dels preferits. Si no hi és, no fa res.
  Future<void> removeFavorite(String eventId);

  Future<bool> isFavorite(String eventId);
}

/// Instància que fa servir l'app: el backend real (tasca #207).
FavoritesApi createFavoritesApi({AuthSessionStore? session}) =>
    HttpFavoritesApi(FavoritesHttpClient(session: session));

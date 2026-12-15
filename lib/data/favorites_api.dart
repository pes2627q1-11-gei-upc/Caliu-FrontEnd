import 'auth_session.dart';
import 'event.dart';
import 'favorites_http_api.dart';

class FavoritesApiException implements Exception {
  const FavoritesApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// The user has no session: the UI must ask for login (task #191).
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Favorites of the authenticated user (H.U #16).
///
/// Backend endpoints (OpenAPI): `GET` and `POST /users/me/favorites`, and
/// `DELETE /users/me/favorites/{eventId}`. See [HttpFavoritesApi].
abstract interface class FavoritesApi {
  /// The user's favorites, most recent first.
  Future<List<Event>> fetchFavorites();

  /// Adds [event] to the favorites. If it is already there, does nothing.
  Future<void> addFavorite(Event event);

  /// Removes the event from the favorites. If it is not there, does nothing.
  Future<void> removeFavorite(String eventId);

  Future<bool> isFavorite(String eventId);
}

/// Instance used by the app: the real backend (task #207).
FavoritesApi createFavoritesApi({AuthSessionStore? session}) =>
    HttpFavoritesApi(FavoritesHttpClient(session: session));

import 'auth_session.dart';
import 'favorites_http_api.dart';

/// Alerts of saved events: they can be muted one by one
/// (H.U #52). By default, all favorites have alerts enabled.
///
/// Backend endpoints (OpenAPI): each item of `GET /users/me/favorites`
/// includes `notificacionsActives`, and it is changed with
/// `PATCH /users/me/favorites/{eventId}`. See [HttpFavoriteAlertsApi].
abstract interface class FavoriteAlertsApi {
  /// Ids of the favorites with muted alerts.
  Future<Set<String>> fetchMuted();

  /// Enables or mutes the alerts of a single favorite.
  Future<void> setAlertsEnabled(String eventId, {required bool enabled});
}

/// Instance used by the app: the real backend (task #207).
FavoriteAlertsApi createFavoriteAlertsApi({AuthSessionStore? session}) =>
    HttpFavoriteAlertsApi(FavoritesHttpClient(session: session));

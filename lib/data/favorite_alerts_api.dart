import 'auth_session.dart';
import 'favorites_http_api.dart';

/// Alertes dels esdeveniments guardats: es poden silenciar d'un en un
/// (H.U #52). Per defecte, tots els preferits tenen les alertes actives.
///
/// Endpoints del backend (OpenAPI): cada item de `GET /users/me/favorites`
/// inclou `notificacionsActives`, i es canvia amb
/// `PATCH /users/me/favorites/{eventId}`. Vegeu [HttpFavoriteAlertsApi].
abstract interface class FavoriteAlertsApi {
  /// Ids dels preferits que tenen les alertes silenciades.
  Future<Set<String>> fetchMuted();

  /// Activa o silencia les alertes d'un sol preferit.
  Future<void> setAlertsEnabled(String eventId, {required bool enabled});
}

/// Instància que fa servir l'app: el backend real (tasca #207).
FavoriteAlertsApi createFavoriteAlertsApi({AuthSessionStore? session}) =>
    HttpFavoriteAlertsApi(FavoritesHttpClient(session: session));

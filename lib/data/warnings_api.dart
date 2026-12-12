import 'auth_session.dart';
import 'users_http_api.dart';

/// Avís de moderació que un administrador ha enviat a l'usuari (H.U de
/// moderació, tasques #323 al backend i #326/#327 a l'app).
class UserWarning {
  const UserWarning({required this.id, required this.text, this.createdAt});

  final String id;
  final String text;

  /// Quan es va enviar (hora local). Null si el servidor no l'envia.
  final DateTime? createdAt;

  /// Null si falta l'id o el text: aquest avís no es pot mostrar ni marcar.
  static UserWarning? fromJson(Map<String, dynamic> json) {
    final id = json['_id'] ?? json['id'];
    final text = json['text'];
    if (id is! String || id.isEmpty || text is! String || text.isEmpty) {
      return null;
    }
    final createdAt = json['createdAt'];
    return UserWarning(
      id: id,
      text: text,
      createdAt: createdAt is String
          ? DateTime.tryParse(createdAt)?.toLocal()
          : null,
    );
  }
}

/// Avisos pendents del compte autenticat (tasca #326).
///
/// Endpoints (OpenAPI del backend, tasca #323):
/// - `GET /users/me/warnings` → `{ items: [{ _id, text, createdAt }] }`,
///   només els no llegits, del més recent al més antic
/// - `PUT /users/me/warnings/{id}/read` → 204 (404 si no és seu o no existeix)
/// - 401 sense JWT vàlid
abstract interface class WarningsApi {
  /// Avisos que l'usuari encara no ha llegit, del més antic al més recent.
  Future<List<UserWarning>> fetchPendingWarnings();

  /// Marca l'avís com a llegit perquè no torni a sortir.
  Future<void> markWarningRead(String warningId);
}

/// Instància que fa servir l'app: el repositori d'usuari contra el backend.
WarningsApi createWarningsApi({AuthSessionStore? session}) =>
    HttpUsersApi(session: session);

import 'auth_session.dart';
import 'users_http_api.dart';

/// Moderation warning an administrator has sent to the user (moderation
/// H.U, backend task #323 and app tasks #326/#327).
class UserWarning {
  const UserWarning({required this.id, required this.text, this.createdAt});

  final String id;
  final String text;

  /// When it was sent (local time). Null if the server does not send it.
  final DateTime? createdAt;

  /// Null if the id or the text is missing: this warning cannot be shown or
  /// marked.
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

/// Pending warnings of the authenticated account (task #326).
///
/// Endpoints (backend OpenAPI, task #323):
/// - `GET /users/me/warnings` → `{ items: [{ _id, text, createdAt }] }`,
///   only unread ones, from most recent to oldest
/// - `PUT /users/me/warnings/{id}/read` → 204 (404 if it is not theirs or does
///   not exist)
/// - 401 without a valid JWT
abstract interface class WarningsApi {
  /// Warnings the user has not read yet, from oldest to most recent.
  Future<List<UserWarning>> fetchPendingWarnings();

  /// Marks the warning as read so it does not appear again.
  Future<void> markWarningRead(String warningId);
}

/// Instance used by the app: the user repository against the backend.
WarningsApi createWarningsApi({AuthSessionStore? session}) =>
    HttpUsersApi(session: session);

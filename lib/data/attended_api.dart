import 'activity_api.dart';
import 'activity_http_api.dart';
import 'auth_session.dart';
import 'event.dart';

class AttendedApiException implements Exception {
  const AttendedApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Past events the authenticated user has attended (H.U #51).
///
/// Backend endpoint (OpenAPI), see [HttpAttendedApi]:
/// - `GET /users/me/attended` → `{ "items": [Event, ...] }`, only
///   ended events, from most recent to oldest
abstract interface class AttendedApi {
  /// Past events they have attended, most recent first.
  Future<List<Event>> fetchAttended();
}

/// Instance used by the app: the real backend (task #229).
AttendedApi createAttendedApi({AuthSessionStore? session}) =>
    HttpAttendedApi(AttendanceHttpClient(session: session));

/// Implementation with mocked data, for tests.
class MockAttendedApi implements AttendedApi {
  MockAttendedApi({
    this.session,
    List<Event>? seed,
    this.latency = const Duration(milliseconds: 300),
    DateTime Function()? clock,
  }) : _events = List.of(seed ?? sampleAttended()),
       _clock = clock ?? DateTime.now;

  /// If null, the session is not checked.
  final AuthSessionStore? session;

  /// Artificial delay to simulate the network (zero in tests).
  final Duration latency;

  final List<Event> _events;
  final DateTime Function() _clock;

  @override
  Future<List<Event>> fetchAttended() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final session = this.session;
    if (session != null) {
      final token = await session.readToken();
      if (token == null || token.isEmpty) {
        throw const AttendedApiException(
          'Cal iniciar sessió per veure el teu historial',
          statusCode: 401,
        );
      }
    }
    // Like the backend: only events that have already passed.
    final now = _clock();
    final past =
        _events
            .where((e) => e.startDate != null && e.startDate!.isBefore(now))
            .toList()
          ..sort((a, b) => b.startDate!.compareTo(a.startDate!));
    return List.unmodifiable(past);
  }
}

/// Mocked history: the same events as the mocked activity,
/// so the two profile tabs are consistent.
List<Event> sampleAttended({DateTime? now}) =>
    sampleActivity(now: now).map((entry) => entry.event).toList();

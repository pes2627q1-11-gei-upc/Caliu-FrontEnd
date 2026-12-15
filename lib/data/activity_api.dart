import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'activity_http_api.dart';
import 'auth_session.dart';
import 'event.dart';

class ActivityApiException implements Exception {
  const ActivityApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// An attendance of the user's activity history (H.U #36).
class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.event,
    required this.at,
  });

  final String id;
  final Event event;

  /// When they attended.
  final DateTime at;
}

/// Attendance history of the authenticated user (H.U #36).
///
/// **Attendances cannot be real yet.** Knowing whether the user has gone
/// to an event depends on GPS attendance validation (`HaAssistit`), which
/// does not exist yet. Until then, the app only shows mocked data
/// ([MockActivityApi]).
///
/// Backend endpoint (OpenAPI), see [HttpActivityApi]:
/// - `GET /users/me/activity` →
///   `{ "items": [{ "id", "event": Event, "attendedAt" }] }`,
///   most recent first. It must only include attendances validated by
///   GPS (`HaAssistit`).
abstract interface class ActivityApi {
  /// The user's attendances, most recent first.
  Future<List<ActivityEntry>> fetchActivity();
}

/// Instance used by the app: the real backend (task #229).
ActivityApi createActivityApi({AuthSessionStore? session}) =>
    HttpActivityApi(AttendanceHttpClient(session: session));

/// Implementation with mocked data, for tests.
class MockActivityApi implements ActivityApi {
  MockActivityApi({
    this.session,
    List<ActivityEntry>? seed,
    this.latency = const Duration(milliseconds: 300),
  }) : _entries = List.of(seed ?? sampleActivity());

  /// If null, the session is not checked.
  final AuthSessionStore? session;

  /// Artificial delay to simulate the network (zero in tests).
  final Duration latency;

  final List<ActivityEntry> _entries;

  @override
  Future<List<ActivityEntry>> fetchActivity() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final session = this.session;
    if (session != null) {
      final token = await session.readToken();
      if (token == null || token.isEmpty) {
        throw const ActivityApiException(
          'Cal iniciar sessió per veure la teva activitat',
          statusCode: 401,
        );
      }
    }
    final sorted = List.of(_entries)..sort((a, b) => b.at.compareTo(a.at));
    return List.unmodifiable(sorted);
  }
}

/// Mocked attendances relative to [now] (by default, now): some
/// recent and some old ones, so both sections appear.
List<ActivityEntry> sampleActivity({DateTime? now}) {
  final today = now ?? DateTime.now();
  ActivityEntry attended(
    String id,
    int daysAgo,
    String title, {
    String? venue,
    required String municipality,
    required String comarca,
    required LatLng location,
    required String category,
  }) {
    final at = today.subtract(Duration(days: daysAgo));
    return ActivityEntry(
      id: 'mock-act-$id',
      at: at,
      event: Event(
        id: 'mock-past-$id',
        title: title,
        venue: venue,
        municipality: municipality,
        comarca: comarca,
        location: location,
        categories: [category],
        startDate: at,
      ),
    );
  }

  return [
    attended(
      '1',
      2,
      'Concert de Sant Esteve',
      venue: 'Palau de la Música Catalana',
      municipality: 'Barcelona',
      comarca: 'Barcelonès',
      location: const LatLng(41.3875, 2.1753),
      category: 'música',
    ),
    attended(
      '2',
      12,
      'Fira Modernista de Terrassa',
      municipality: 'Terrassa',
      comarca: 'Vallès Occidental',
      location: const LatLng(41.5633, 2.0089),
      category: 'fires',
    ),
    attended(
      '3',
      45,
      'Exposició: Dalí i la ciència',
      venue: 'Teatre-Museu Dalí',
      municipality: 'Figueres',
      comarca: 'Alt Empordà',
      location: const LatLng(42.2681, 2.9592),
      category: 'exposicions',
    ),
    attended(
      '4',
      150,
      'Fira de Sant Ponç',
      venue: 'Carrer de l\'Hospital',
      municipality: 'Barcelona',
      comarca: 'Barcelonès',
      location: const LatLng(41.3809, 2.1700),
      category: 'fires',
    ),
    attended(
      '5',
      240,
      'Festival Grec: nit de dansa',
      venue: 'Teatre Grec',
      municipality: 'Barcelona',
      comarca: 'Barcelonès',
      location: const LatLng(41.3689, 2.1586),
      category: 'dansa',
    ),
  ];
}

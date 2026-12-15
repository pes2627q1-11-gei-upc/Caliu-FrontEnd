import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/favorite_alerts_api.dart';
import 'package:caliu/data/favorites_api.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// In-memory mocked favorites and alerts, for tests only. The app always
// uses the backend (tasks #207 and #291): it does not store favorites or
// preferences on the device (task #292).

/// In-memory implementation with mocked data, for tests.
class MockFavoritesApi implements FavoritesApi {
  MockFavoritesApi({
    this.session,
    List<Event>? seed,
    this.latency = const Duration(milliseconds: 300),
  }) {
    for (final event in (seed ?? sampleFavorites).reversed) {
      _favorites[event.id] = event;
    }
  }

  /// If null, the session is not checked.
  final AuthSessionStore? session;

  /// Artificial delay to simulate the network (zero in tests).
  final Duration latency;

  /// Insertion order: the last added is the most recent.
  final Map<String, Event> _favorites = {};

  @override
  Future<List<Event>> fetchFavorites() async {
    await _simulateRequest();
    return _favorites.values.toList().reversed.toList(growable: false);
  }

  @override
  Future<void> addFavorite(Event event) async {
    await _simulateRequest();
    if (event.id.isEmpty) {
      throw const FavoritesApiException(
        'Esdeveniment sense identificador',
        statusCode: 400,
      );
    }
    _favorites.putIfAbsent(event.id, () => event);
  }

  @override
  Future<void> removeFavorite(String eventId) async {
    await _simulateRequest();
    _favorites.remove(eventId);
  }

  @override
  Future<bool> isFavorite(String eventId) async {
    await _simulateRequest();
    return _favorites.containsKey(eventId);
  }

  Future<void> _simulateRequest() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final session = this.session;
    if (session == null) return;
    final token = await session.readToken();
    if (token == null || token.isEmpty) {
      throw const FavoritesApiException(
        'Cal iniciar sessió per gestionar els preferits',
        statusCode: 401,
      );
    }
  }
}

/// Initial mocked favorites, so the tab does not appear empty.
final List<Event> sampleFavorites = [
  Event(
    id: 'mock-fav-1',
    title: 'Exposició: Modernisme a Barcelona',
    description: 'Recorregut per obres i objectes del modernisme català.',
    startDate: DateTime(2026, 11, 1),
    endDate: DateTime(2027, 2, 28),
    venue: 'Museu Nacional d\'Art de Catalunya',
    municipality: 'Barcelona',
    comarca: 'Barcelonès',
    location: const LatLng(41.3685, 2.1534),
    categories: const ['exposicions'],
    price: 12,
  ),
  Event(
    id: 'mock-fav-2',
    title: 'Fira de Santa Llúcia',
    description: 'Fira tradicional de Nadal amb parades d\'artesania.',
    startDate: DateTime(2026, 11, 27),
    endDate: DateTime(2026, 12, 23),
    venue: 'Pla de la Seu',
    municipality: 'Barcelona',
    comarca: 'Barcelonès',
    location: const LatLng(41.3840, 2.1762),
    categories: const ['fires'],
    price: 0,
  ),
  Event(
    id: 'mock-fav-3',
    title: 'Fira de l\'Oli de Les Borges Blanques',
    startDate: DateTime(2027, 1, 15),
    endDate: DateTime(2027, 1, 17),
    municipality: 'Les Borges Blanques',
    comarca: 'Garrigues',
    location: const LatLng(41.5225, 0.8689),
    categories: const ['fires'],
  ),
];

/// In-memory implementation, for tests.
class MockFavoriteAlertsApi implements FavoriteAlertsApi {
  MockFavoriteAlertsApi({
    this.session,
    Set<String>? muted,
    this.latency = const Duration(milliseconds: 300),
  }) : _muted = {...?muted};

  /// If null, the session is not checked.
  final AuthSessionStore? session;

  /// Artificial delay to simulate the network (zero in tests).
  final Duration latency;

  final Set<String> _muted;

  @override
  Future<Set<String>> fetchMuted() async {
    await _simulateRequest();
    return Set.unmodifiable(_muted);
  }

  @override
  Future<void> setAlertsEnabled(String eventId, {required bool enabled}) async {
    await _simulateRequest();
    if (enabled) {
      _muted.remove(eventId);
    } else {
      _muted.add(eventId);
    }
  }

  Future<void> _simulateRequest() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final session = this.session;
    if (session == null) return;
    final token = await session.readToken();
    if (token == null || token.isEmpty) {
      throw const FavoritesApiException(
        'Cal iniciar sessió per gestionar les alertes',
        statusCode: 401,
      );
    }
  }
}

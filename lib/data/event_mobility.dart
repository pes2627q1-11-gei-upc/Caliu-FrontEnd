import 'dart:convert';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

/// Type of sustainable mobility point returned by WayGo.
enum MobilityPointType { bikeStation, chargingPoint }

/// A «Com arribar-hi» point (HU #239): a Bicing/AMBici station or a
/// charging point near the event.
class MobilityPoint {
  const MobilityPoint({
    required this.id,
    required this.type,
    required this.name,
    required this.address,
    required this.distanceMeters,
    this.mapsUrl,
    this.position,
    this.system = '',
    this.electricBikes = 0,
    this.mechanicalBikes = 0,
    this.freeSlots = 0,
    this.chargers = 0,
    this.availableChargers = 0,
  });

  final String id;
  final MobilityPointType type;
  final String name;
  final String address;
  final int distanceMeters;

  /// Google Maps route (https only). Null if the backend has not given one.
  final Uri? mapsUrl;

  /// Coordinates for the mini-map. Null if WayGo has not given them.
  final LatLng? position;

  // Bike stations only.
  final String system;
  final int electricBikes;
  final int mechanicalBikes;
  final int freeSlots;

  // Charging points only.
  final int chargers;
  final int availableChargers;

  bool get isBikeStation => type == MobilityPointType.bikeStation;

  /// Reads a point from `GET /events/{id}/mobility`. Returns null if the type
  /// is unknown, so nothing we do not know how to paint is shown.
  static MobilityPoint? fromJson(Map<String, dynamic> json) {
    final type = switch (json['type']) {
      'bike_station' => MobilityPointType.bikeStation,
      'charging_point' => MobilityPointType.chargingPoint,
      _ => null,
    };
    if (type == null) return null;

    final rawUrl = json['mapsUrl'];
    final mapsUrl = rawUrl is String && rawUrl.startsWith('https://')
        ? Uri.tryParse(rawUrl)
        : null;
    final lat = _double(json['lat']);
    final lng = _double(json['lng']);

    return MobilityPoint(
      id: _string(json['id']),
      type: type,
      name: _string(json['name']),
      address: _string(json['address']),
      distanceMeters: _int(json['distanceMeters']),
      mapsUrl: mapsUrl,
      position: lat != null && lng != null ? LatLng(lat, lng) : null,
      system: _string(json['system']),
      electricBikes: _int(json['electricBikes']),
      mechanicalBikes: _int(json['mechanicalBikes']),
      freeSlots: _int(json['freeSlots']),
      chargers: _int(json['chargers']),
      availableChargers: _int(json['availableChargers']),
    );
  }
}

/// Detail summary: points within [withinMeters] meters.
class MobilitySummary {
  const MobilitySummary({
    required this.bikeStations,
    required this.freeSlots,
    required this.chargingPoints,
    required this.withinMeters,
  });

  final int bikeStations;
  final int freeSlots;
  final int chargingPoints;
  final int withinMeters;

  /// Summary distance when the backend does not specify it.
  static const int defaultWithinMeters = 500;

  bool get isEmpty => bikeStations == 0 && chargingPoints == 0;
}

/// Response of `GET /events/{id}/mobility` when there is data (available:
/// true).
class EventMobility {
  const EventMobility({
    required this.summary,
    required this.points,
    required this.total,
    this.origin,
  });

  /// Event coordinates, center of the mini-map.
  final LatLng? origin;
  final MobilitySummary summary;

  /// The nearest points, sorted by distance.
  final List<MobilityPoint> points;

  /// Total points found by WayGo (may be more than [points]).
  final int total;

  /// Null if the response says there is no mobility or does not have the
  /// expected format: in both cases the detail hides the section.
  static EventMobility? fromJson(Object? json) {
    if (json is! Map<String, dynamic> || json['available'] != true) {
      return null;
    }
    final rawSummary = json['summary'];
    final rawPoints = json['points'];
    if (rawSummary is! Map<String, dynamic> || rawPoints is! List) return null;

    final points =
        rawPoints
            .whereType<Map<String, dynamic>>()
            .map(MobilityPoint.fromJson)
            .whereType<MobilityPoint>()
            .toList()
          ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    if (points.isEmpty) return null;

    final rawOrigin = json['origin'];
    final originLat = rawOrigin is Map ? _double(rawOrigin['lat']) : null;
    final originLng = rawOrigin is Map ? _double(rawOrigin['lng']) : null;

    return EventMobility(
      origin: originLat != null && originLng != null
          ? LatLng(originLat, originLng)
          : null,
      summary: MobilitySummary(
        bikeStations: _int(rawSummary['bikeStations']),
        freeSlots: _int(rawSummary['freeSlots']),
        chargingPoints: _int(rawSummary['chargingPoints']),
        // Without a value (or 0), the backend's one: «a menys de 500 m».
        withinMeters: _int(rawSummary['withinMeters']) > 0
            ? _int(rawSummary['withinMeters'])
            : MobilitySummary.defaultWithinMeters,
      ),
      points: points,
      total: _int(json['total']) > points.length
          ? _int(json['total'])
          : points.length,
    );
  }
}

/// Client of `GET /events/{id}/mobility` (WayGo data through the backend).
///
/// It never throws: if the call fails, takes too long or there is no data, it
/// returns null and the detail is shown anyway, without the section (RNF-08,
/// task #350).
class EventMobilityApi {
  EventMobilityApi({
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 8),
  }) : _client = client,
       _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client? _client;
  final String _baseUrl;

  /// Maximum wait time. The backend already cuts WayGo at 5 s.
  final Duration timeout;

  /// Default number of points requested (the backend allows up to 30).
  static const int defaultLimit = 10;

  Future<EventMobility?> fetchForEvent(
    String eventId, {
    int limit = defaultLimit,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/events/${Uri.encodeComponent(eventId)}/mobility',
    ).replace(queryParameters: {'limit': '$limit'});
    // Created here (and not in the constructor) so tests can use
    // http.runWithClient.
    final client = _client ?? http.Client();
    try {
      final response = await client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
      if (response.statusCode != 200) return null;
      return EventMobility.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)),
      );
    } catch (_) {
      return null;
    } finally {
      if (_client == null) client.close();
    }
  }
}

String _string(Object? value) => value is String ? value.trim() : '';

int _int(Object? value) =>
    value is num && value.isFinite && value >= 0 ? value.round() : 0;

double? _double(Object? value) =>
    value is num && value.isFinite ? value.toDouble() : null;

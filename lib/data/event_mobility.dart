import 'dart:convert';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

/// Tipus de punt de mobilitat sostenible que retorna WayGo.
enum MobilityPointType { bikeStation, chargingPoint }

/// Un punt de «Com arribar-hi» (HU #239): una estació de Bicing/AMBici o un
/// punt de recàrrega proper a l'esdeveniment.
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

  /// Ruta a Google Maps (només https). Null si el backend no n'ha donat cap.
  final Uri? mapsUrl;

  /// Coordenades per al mini-mapa. Null si WayGo no les ha donat.
  final LatLng? position;

  // Només estacions de bici.
  final String system;
  final int electricBikes;
  final int mechanicalBikes;
  final int freeSlots;

  // Només punts de recàrrega.
  final int chargers;
  final int availableChargers;

  bool get isBikeStation => type == MobilityPointType.bikeStation;

  /// Llegeix un punt de `GET /events/{id}/mobility`. Retorna null si el tipus
  /// és desconegut, per no mostrar res que no sapiguem pintar.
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

/// Resum de la fitxa: punts a menys de [withinMeters] metres.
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

  /// Distància del resum quan el backend no la indica.
  static const int defaultWithinMeters = 500;

  bool get isEmpty => bikeStations == 0 && chargingPoints == 0;
}

/// Resposta de `GET /events/{id}/mobility` quan hi ha dades (available: true).
class EventMobility {
  const EventMobility({
    required this.summary,
    required this.points,
    required this.total,
    this.origin,
  });

  /// Coordenades de l'esdeveniment, centre del mini-mapa.
  final LatLng? origin;
  final MobilitySummary summary;

  /// Els punts més propers, ordenats per distància.
  final List<MobilityPoint> points;

  /// Punts totals que ha trobat WayGo (pot ser més que [points]).
  final int total;

  /// Null si la resposta diu que no hi ha mobilitat o no té el format esperat:
  /// en tots dos casos la fitxa amaga la secció.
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
        // Sense valor (o 0), el del backend: «a menys de 500 m».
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

/// Client de `GET /events/{id}/mobility` (dades de WayGo a través del backend).
///
/// No llança mai: si la crida falla, tarda massa o no hi ha dades, retorna
/// null i la fitxa es mostra igualment, sense la secció (RNF-08, tasca #350).
class EventMobilityApi {
  EventMobilityApi({
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 8),
  }) : _client = client,
       _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client? _client;
  final String _baseUrl;

  /// Temps màxim d'espera. El backend ja talla WayGo als 5 s.
  final Duration timeout;

  /// Punts per defecte que es demanen (el backend n'admet fins a 30).
  static const int defaultLimit = 10;

  Future<EventMobility?> fetchForEvent(
    String eventId, {
    int limit = defaultLimit,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/events/${Uri.encodeComponent(eventId)}/mobility',
    ).replace(queryParameters: {'limit': '$limit'});
    // Es crea aquí (i no al constructor) perquè els tests puguin fer servir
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

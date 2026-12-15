import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'event.dart';

/// One-day itinerary proposed by the assistant (H.U #13, task #141).
///
/// It arrives when `POST /chat/messages` responds with `type: "plan"`: the
/// `plan` field carries the steps sorted by time and distance (backend
/// #139/#140).
class ChatPlan {
  const ChatPlan({required this.steps, this.date});

  /// Day of the itinerary (without time).
  final DateTime? date;
  final List<ChatPlanStep> steps;

  /// Null if it is not a valid plan (no steps or an unexpected format).
  static ChatPlan? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final rawSteps = json['steps'];
    if (rawSteps is! List) return null;
    final steps = <ChatPlanStep>[];
    for (final raw in rawSteps) {
      final step = ChatPlanStep.fromJson(raw);
      if (step != null) steps.add(step);
    }
    if (steps.isEmpty) return null;
    steps.sort((a, b) => a.order.compareTo(b.order));
    final date = json['date'];
    return ChatPlan(
      steps: List.unmodifiable(steps),
      date: date is String ? DateTime.tryParse(date) : null,
    );
  }

  /// Steps with coordinates, in order (to draw the route).
  List<ChatPlanStep> get locatedSteps =>
      steps.where((step) => step.location != null).toList();

  /// Walking route in Google Maps between the steps with coordinates. Null if
  /// there are fewer than two.
  Uri? get directionsUri {
    final points = locatedSteps.map((s) => s.location!).toList();
    if (points.length < 2) return null;
    String format(LatLng p) => '${p.latitude},${p.longitude}';
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'origin': format(points.first),
      'destination': format(points.last),
      if (points.length > 2)
        'waypoints': points.sublist(1, points.length - 1).map(format).join('|'),
      'travelmode': 'walking',
    });
  }
}

/// A step of the itinerary.
class ChatPlanStep {
  const ChatPlanStep({
    required this.order,
    required this.title,
    this.id,
    this.start,
    this.end,
    this.venue,
    this.address,
    this.municipality,
    this.location,
    this.distanceKm,
    this.travelMinutes,
    this.url,
  });

  final int order;
  final String title;

  /// Event id (`GET /events/{id}`); null if it has none.
  final String? id;
  final DateTime? start;
  final DateTime? end;
  final String? venue;
  final String? address;
  final String? municipality;
  final LatLng? location;

  /// Distance and time from the previous step (null on the first step).
  final double? distanceKm;
  final int? travelMinutes;
  final String? url;

  bool get canOpen => id != null;

  /// Venue and municipality on one line.
  String get place => [
    ?venue,
    if (municipality != null && !(venue ?? '').contains(municipality!))
      municipality!,
  ].join(', ');

  /// Minimal event to open its detail (which is then completed with
  /// `GET /events/{id}`).
  Event toEvent() => Event(
    id: id ?? '',
    title: title,
    startDate: start,
    endDate: end,
    venue: venue,
    address: address,
    municipality: municipality,
    location: location,
    url: url,
  );

  static ChatPlanStep? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final title = json['title'];
    if (title is! String || title.trim().isEmpty) return null;

    String? text(Object? value) =>
        value is String && value.trim().isNotEmpty ? value.trim() : null;
    DateTime? date(Object? value) =>
        value is String ? DateTime.tryParse(value) : null;

    LatLng? location;
    final coords = json['coordinates'];
    if (coords is List && coords.length >= 2) {
      final lng = coords[0];
      final lat = coords[1];
      if (lng is num && lat is num) {
        location = LatLng(lat.toDouble(), lng.toDouble());
      }
    }

    final order = json['order'];
    final distance = json['distanceKm'];
    final minutes = json['travelMinutes'];
    return ChatPlanStep(
      order: order is num ? order.toInt() : 0,
      title: title.trim(),
      id: text(json['id']),
      start: date(json['start']),
      end: date(json['end']),
      venue: text(json['venue']),
      address: text(json['address']),
      municipality: text(json['municipality']),
      location: location,
      distanceKm: distance is num ? distance.toDouble() : null,
      travelMinutes: minutes is num ? minutes.toInt() : null,
      url: text(json['url']),
    );
  }
}

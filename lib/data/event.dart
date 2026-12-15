import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'madrid_time.dart';

class Event {
  const Event({
    required this.id,
    required this.title,
    this.description,
    this.startDate,
    this.endDate,
    this.schedule,
    this.venue,
    this.address,
    this.municipality,
    this.comarca,
    this.location,
    this.categories = const [],
    this.tags = const [],
    this.price,
    this.url,
    this.images = const [],
    this.distanceMeters,
    this.archivedAt,
  });

  final String id;
  final String title;
  final String? description;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? schedule;
  final String? venue;
  final String? address;
  final String? municipality;
  final String? comarca;
  final LatLng? location;
  final List<String> categories;
  final List<String> tags;
  final double? price;
  final String? url;
  final List<String> images;
  final int? distanceMeters;

  /// When the backend archived it because it has already ended (tasks
  /// #285/#286). It only reaches favorites, the history and the detail: the
  /// lists do not return archived events.
  final DateTime? archivedAt;

  bool get hasLocation => location != null;

  String? get imageUrl => images.isNotEmpty ? images.first : null;

  String get placeLine {
    final parts = <String>[
      if (venue != null && venue!.trim().isNotEmpty) venue!.trim(),
      if (address != null && address!.trim().isNotEmpty) address!.trim(),
      if (municipality != null && municipality!.trim().isNotEmpty)
        municipality!.trim(),
    ];
    if (parts.isEmpty && comarca != null && comarca!.trim().isNotEmpty) {
      return comarca!.trim();
    }
    return parts.join(', ');
  }

  /// Place on a short line (venue and municipality), for the marker popup.
  /// It does not repeat the municipality if it already appears in the venue
  /// name or the address.
  String get shortPlace {
    String? clean(String? value) =>
        value == null || value.trim().isEmpty ? null : value.trim();
    final where = clean(venue) ?? clean(address);
    final town = clean(municipality) ?? clean(comarca);
    if (where == null) return town ?? '';
    if (town == null || where.toLowerCase().contains(town.toLowerCase())) {
      return where;
    }
    return '$where, $town';
  }

  /// Link to open the location in Google Maps (null if it has no coordinates).
  Uri? get googleMapsUri {
    final point = location;
    if (point == null) return null;
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${point.latitude},${point.longitude}',
    });
  }

  Uri? get googleMapsDirectionsUri {
    final point = location;
    final hasVenue = venue?.trim().isNotEmpty == true;
    final hasAddress = address?.trim().isNotEmpty == true;
    if (point == null && !hasVenue && !hasAddress) return null;

    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': point == null
          ? placeLine
          : '${point.latitude},${point.longitude}',
    });
  }

  Uri? googleCalendarUri({DateTime? now, AppLocalizations? strings}) {
    final start = startDate;
    final end = endDate;
    if (start == null || (end != null && end.isBefore(start))) return null;

    String formatUtc(DateTime date) {
      final isoDate = date.toUtc().toIso8601String().split('.').first;
      return '${isoDate.replaceAll('-', '').replaceAll(':', '')}Z';
    }

    String formatDay(DateTime date) =>
        date.toIso8601String().split('T').first.replaceAll('-', '');

    const maxSpan = Duration(days: 14);
    final startInMadrid = madridWallClock(start);
    final firstDay = DateTime.utc(
      startInMadrid.year,
      startInMadrid.month,
      startInMadrid.day,
    );
    final referenceNow = now ?? DateTime.now();
    final todayInMadrid = madridWallClock(referenceNow);
    final today = DateTime.utc(
      todayInMadrid.year,
      todayInMadrid.month,
      todayInMadrid.day,
    );
    final String dates;
    // The agenda represents days without a start time with local midnight.
    if (startInMadrid == firstDay) {
      final lastDay = madridWallClock(end ?? start);
      final exclusiveEnd = DateTime.utc(
        lastDay.year,
        lastDay.month,
        lastDay.day + 1,
      );
      var dayStart = firstDay;
      var dayEnd = exclusiveEnd;
      if (exclusiveEnd.difference(firstDay) >= maxSpan) {
        if (!today.isBefore(exclusiveEnd)) return null;
        // An ongoing exhibition can be visited today, not on the opening day.
        if (today.isAfter(firstDay)) dayStart = today;
        dayEnd = DateTime.utc(dayStart.year, dayStart.month, dayStart.day + 1);
      }
      dates = '${formatDay(dayStart)}/${formatDay(dayEnd)}';
    } else {
      // The backend may also repeat the start when it has no end date.
      final calendarEnd = end == null || end.isAtSameMomentAs(start)
          ? start.add(const Duration(hours: 2))
          : end;
      var eventStart = start;
      var eventEnd = calendarEnd;
      if (calendarEnd.difference(start) >= maxSpan) {
        if (referenceNow.isAfter(calendarEnd)) return null;
        if (today.isAfter(firstDay)) {
          eventStart = utcFromMadrid(
            DateTime.utc(
              today.year,
              today.month,
              today.day,
              startInMadrid.hour,
              startInMadrid.minute,
              startInMadrid.second,
              startInMadrid.millisecond,
              startInMadrid.microsecond,
            ),
          );
        }
        // 2 h proposal, without going past the real end of the activity.
        eventEnd = eventStart.add(const Duration(hours: 2));
        if (eventEnd.isAfter(calendarEnd)) eventEnd = calendarEnd;
        if (!eventEnd.isAfter(eventStart)) return null;
      }
      dates = '${formatUtc(eventStart)}/${formatUtc(eventEnd)}';
    }

    final place = placeLine;
    final officialUrl = Uri.tryParse(url?.trim() ?? '');
    // `/calendar/render` (not `/r/eventedit`): on Android the Calendar app
    // intercepts eventedit without passing the TEMPLATE and opens the empty
    // view.
    return Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': localizeMessage(strings ?? defaultAppLocalizations, title),
      'dates': dates,
      'stz': 'Europe/Madrid',
      'etz': 'Europe/Madrid',
      if (place.isNotEmpty) 'location': place,
      if (officialUrl != null &&
          officialUrl.host.isNotEmpty &&
          (officialUrl.isScheme('https') || officialUrl.isScheme('http')))
        'details': officialUrl.toString(),
    });
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    LatLng? location;
    final rawLocation = json['location'];
    if (rawLocation is Map<String, dynamic>) {
      final coords = rawLocation['coordinates'];
      if (coords is List && coords.length >= 2) {
        final lng = (coords[0] as num).toDouble();
        final lat = (coords[1] as num).toDouble();
        location = LatLng(lat, lng);
      }
    }

    DateTime? parseDate(dynamic value) {
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    List<String> parseStringList(dynamic value) {
      if (value is List) {
        return value
            .map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return const [];
    }

    double? price;
    final rawPrice = json['price'];
    if (rawPrice is num) price = rawPrice.toDouble();

    return Event(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'i18n.eventUntitled',
      description: json['description']?.toString(),
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      schedule: json['schedule']?.toString(),
      venue: json['venue']?.toString(),
      address: json['address']?.toString(),
      municipality: json['municipality']?.toString(),
      comarca: json['comarca']?.toString(),
      location: location,
      categories: parseStringList(json['categories']),
      tags: parseStringList(json['tags']),
      price: price,
      url: json['url']?.toString(),
      images: parseStringList(json['images']),
      distanceMeters: json['distanceMeters'] is num
          ? (json['distanceMeters'] as num).toInt()
          : null,
      archivedAt: parseDate(json['archivedAt']),
    );
  }
}

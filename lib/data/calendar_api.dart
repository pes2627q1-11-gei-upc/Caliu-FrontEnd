import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_session.dart';
import 'event.dart';
import 'events_api.dart';

class CalendarApiException implements Exception {
  const CalendarApiException({this.statusCode});

  final int? statusCode;
  bool get isUnauthorized => statusCode == 401;
}

enum CalendarEventSource { favorite, going }

class CalendarEvent {
  CalendarEvent({
    required this.event,
    required Iterable<CalendarEventSource> sources,
  }) : sources = Set.unmodifiable(sources);

  final Event event;

  /// Buit si el backend no proporciona cap origen reconegut.
  final Set<CalendarEventSource> sources;
}

/// Calendari personal: preferits i «Hi aniré», sense assistències passades.
class CalendarApi {
  CalendarApi({http.Client? client, String? baseUrl, AuthSessionStore? session})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? apiBaseUrl,
      _session = session ?? AuthSession();

  final http.Client _client;
  final String _baseUrl;
  final AuthSessionStore _session;

  /// Dies [from, to) en hora de Barcelona. L'API retorna els actes que se
  /// solapen amb el rang, també si van començar abans del primer dia.
  Future<List<CalendarEvent>> fetchEvents({
    required DateTime from,
    required DateTime to,
  }) async {
    if (!to.isAfter(from)) throw ArgumentError('to must be after from');
    try {
      final token = await _session.readToken();
      if (token == null || token.isEmpty) {
        throw const CalendarApiException(statusCode: 401);
      }
      final uri = Uri.parse('$_baseUrl/users/me/calendar').replace(
        queryParameters: {
          'lang': defaultEventsLanguageCode(),
          'from': calendarDateKey(from),
          'to': calendarDateKey(to),
        },
      );
      final response = await _client
          .get(uri, headers: {'authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw CalendarApiException(statusCode: response.statusCode);
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['items'] is! List) {
        throw const CalendarApiException();
      }
      final events = <CalendarEvent>[];
      for (final item in decoded['items'] as List) {
        if (item is! Map<String, dynamic> ||
            item['_id'] is! String ||
            (item['_id'] as String).trim().isEmpty ||
            item['title'] is! String ||
            item['startDate'] is! String) {
          throw const CalendarApiException();
        }
        final start = DateTime.tryParse(item['startDate'] as String);
        final rawEnd = item['endDate'];
        final end = rawEnd is String ? DateTime.tryParse(rawEnd) : null;
        if (start == null ||
            (rawEnd != null && end == null) ||
            (end != null && end.isBefore(start))) {
          throw const CalendarApiException();
        }
        // Aquest endpoint fa servir _id, mentre que Event espera id.
        final rawSources = item['sources'];
        events.add(
          CalendarEvent(
            event: Event.fromJson({...item, 'id': item['_id']}),
            sources: {
              if (rawSources is List)
                for (final source in rawSources)
                  if (source == 'favorite')
                    CalendarEventSource.favorite
                  else if (source == 'going')
                    CalendarEventSource.going,
            },
          ),
        );
      }
      return List.unmodifiable(events);
    } on CalendarApiException {
      rethrow;
    } on Exception {
      // No mostrem cossos d'error ni detalls de la connexió a la interfície.
      throw const CalendarApiException();
    }
  }

  void close() => _client.close();
}

String calendarDateKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

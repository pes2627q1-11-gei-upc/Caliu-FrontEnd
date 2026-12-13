import 'package:caliu/l10n/message_code.dart';
import 'package:caliu/l10n/resolve_app_locale.dart';

import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import 'event.dart';
import 'event_query.dart';
import 'locale_controller.dart';

/// Idiomes que accepta `?lang=` a GET /events i GET /events/{id}.
const List<Locale> eventsApiLocales = <Locale>[
  Locale('ca'),
  Locale('es'),
  Locale('en'),
];

/// Codi curt `ca|es|en` a partir del locale de l'app (o del dispositiu).
///
/// Mateix criteri que [MaterialApp.localeResolutionCallback] a `main.dart`.
String defaultEventsLanguageCode() {
  final forced = LocaleController.shared.locale;
  return resolveAppLocale(
    forced ?? PlatformDispatcher.instance.locale,
    eventsApiLocales,
  ).languageCode;
}

class EventsApiException implements Exception {
  EventsApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class EventPageResult {
  const EventPageResult({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  final List<Event> items;
  final int page;
  final int limit;
  final int total;
}

class ApiHealth {
  const ApiHealth({
    required this.ok,
    required this.baseUrl,
    this.status,
    this.service,
    this.error,
  });

  final bool ok;
  final String baseUrl;
  final String? status;
  final String? service;
  final String? error;
}

class EventLocation {
  const EventLocation({required this.comarca, required this.municipality});
  final String comarca;
  final String municipality;
}

class EventsApi {
  EventsApi({
    http.Client? client,
    String? baseUrl,
    String Function()? languageCode,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? apiBaseUrl,
       _languageCode = languageCode ?? defaultEventsLanguageCode;

  final http.Client _client;
  final String _baseUrl;
  final String Function() _languageCode;

  String get baseUrl => _baseUrl;

  /// Sempre un codi curt `ca`, `es` o `en` (mai `es-ES`).
  String get languageCode {
    final raw = _languageCode().split(RegExp('[-_]')).first;
    return resolveAppLocale(Locale(raw), eventsApiLocales).languageCode;
  }

  Future<List<EventLocation>> fetchLocations() async {
    final decoded = await _getJson(Uri.parse('$_baseUrl/events/locations'));
    if (decoded is! Map<String, dynamic> || decoded['locations'] is! List) {
      throw EventsApiException('i18n.eventsLocationsFormatError');
    }
    return (decoded['locations'] as List)
        .whereType<Map<String, dynamic>>()
        .map(
          (row) => EventLocation(
            comarca: (row['comarca'] as String? ?? '').trim(),
            municipality: (row['municipality'] as String? ?? '').trim(),
          ),
        )
        .where((row) => row.comarca.isNotEmpty || row.municipality.isNotEmpty)
        .toList();
  }

  /// URL que l'API fa servir per comprovar el xatbot.
  String get chatbotHealthUrl => '$_baseUrl/health/chatbot';

  /// GET /health — útil per veure si el mòbil arriba a l’API.
  Future<ApiHealth> fetchHealth() => _fetchHealthAt(
    Uri.parse('$_baseUrl/health'),
    baseUrl: _baseUrl,
    timeout: const Duration(seconds: 8),
  );

  /// GET /health/chatbot — l'API comprova el servei de Python i en retorna
  /// l'estat. L'app no parla mai directament amb Python.
  ///
  /// El timeout és més llarg perquè a Render el servei de Python pot estar
  /// adormit i trigar a despertar-se.
  Future<ApiHealth> fetchChatbotHealth() => _fetchHealthAt(
    Uri.parse(chatbotHealthUrl),
    baseUrl: chatbotHealthUrl,
    timeout: const Duration(seconds: 30),
  );

  Future<ApiHealth> _fetchHealthAt(
    Uri uri, {
    required String baseUrl,
    required Duration timeout,
  }) async {
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        return ApiHealth(
          ok: false,
          baseUrl: baseUrl,
          error: localMessageCode('eventsHttpStatus', {
            'status': response.statusCode,
          }),
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return ApiHealth(
          ok: false,
          baseUrl: baseUrl,
          error: 'i18n.eventsUnexpectedResponse',
        );
      }
      return ApiHealth(
        ok: true,
        baseUrl: baseUrl,
        status: decoded['status']?.toString(),
        service: decoded['service']?.toString(),
      );
    } on Exception catch (e) {
      return ApiHealth(ok: false, baseUrl: baseUrl, error: e.toString());
    }
  }

  Future<EventPageResult> fetchEvents(EventQuery query) async {
    final params = Map<String, String>.from(query.toQueryParameters());
    params['lang'] = languageCode;
    final uri = Uri.parse('$_baseUrl/events').replace(queryParameters: params);

    final decoded = await _getJson(uri);
    if (decoded is! Map<String, dynamic>) {
      throw EventsApiException('i18n.eventsListFormatError');
    }

    final items = decoded['items'];
    final list = items is List
        ? items.whereType<Map<String, dynamic>>().map(Event.fromJson).toList()
        : <Event>[];

    return EventPageResult(
      items: list,
      page: decoded['page'] is num ? (decoded['page'] as num).toInt() : 1,
      limit: decoded['limit'] is num
          ? (decoded['limit'] as num).toInt()
          : query.limit,
      total: decoded['total'] is num
          ? (decoded['total'] as num).toInt()
          : list.length,
    );
  }

  Future<List<Event>> fetchNearby({
    required double lat,
    required double lng,
    double radiusKm = 15,
    int limit = 50,
    String? price,
  }) async {
    final page = await fetchEvents(
      EventQuery(
        lat: lat,
        lng: lng,
        radiusKm: radiusKm,
        limit: limit,
        price: price,
      ),
    );
    return page.items;
  }

  Future<Event> fetchById(String id) async {
    final uri = Uri.parse('$_baseUrl/events/$id')
        .replace(queryParameters: {'lang': languageCode});
    final decoded = await _getJson(uri);
    if (decoded is! Map<String, dynamic>) {
      throw EventsApiException(
        localMessageCode('eventsDetailFormatError', {'id': id}),
      );
    }
    return Event.fromJson(decoded);
  }

  Future<List<String>> fetchCategories() async {
    final uri = Uri.parse('$_baseUrl/events/categories');
    final decoded = await _getJson(uri);
    if (decoded is! Map<String, dynamic>) {
      throw EventsApiException('i18n.eventsCategoriesFormatError');
    }
    final categories = decoded['categories'];
    if (categories is! List) return const [];
    return categories.map((e) => e.toString()).toList();
  }

  Future<dynamic> _getJson(Uri uri) async {
    late final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 15));
    } on Exception catch (e) {
      throw EventsApiException(
        localMessageCode('eventsConnectionError', {
          'url': _baseUrl,
          'detail': e.toString(),
        }),
      );
    }

    if (response.statusCode == 404) {
      throw EventsApiException('i18n.eventsNotFound');
    }

    if (response.statusCode != 200) {
      String detail = response.body;
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body['error'] != null) {
          detail = body['error'].toString();
        }
      } on FormatException {
        // ignore
      }
      throw EventsApiException(
        localMessageCode('eventsApiError', {
          'status': response.statusCode,
          'detail': detail,
        }),
      );
    }

    return jsonDecode(response.body);
  }
}

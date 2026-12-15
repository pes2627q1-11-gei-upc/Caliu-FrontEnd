import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import 'event.dart';
import 'events_api.dart';

class RecommendationsApiException implements Exception {
  const RecommendationsApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// Expired or invalid token: the user must sign in again.
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Client of `GET /recommendations` (H.U #8, backend #120): events
/// recommended for the authenticated user, sorted by score.
///
/// With `lat` and `lng`, only within the user's activity radius and with
/// `distanceMeters`; without a location, the upcoming ones by date. The backend
/// already excludes the favorites it has saved; the app's ones are filtered on
/// the screen.
class RecommendationsApi {
  RecommendationsApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? apiBaseUrl;

  /// Maximum the backend allows (the same as `GET /events`).
  static const maxLimit = 100;

  final http.Client _client;
  final String _baseUrl;

  Future<EventPageResult> fetchRecommendations({
    required String token,
    double? lat,
    double? lng,
    int page = 1,
    int limit = 40,
  }) async {
    final safeLimit = limit.clamp(1, maxLimit);
    late final http.Response response;
    try {
      final uri = Uri.parse('$_baseUrl/recommendations').replace(
        queryParameters: {
          // 4 decimals (~10 m) are enough to sort by proximity.
          if (lat != null && lng != null) ...{
            'lat': lat.toStringAsFixed(4),
            'lng': lng.toStringAsFixed(4),
          },
          'lang': defaultEventsLanguageCode(),
          'page': '$page',
          'limit': '$safeLimit',
        },
      );
      response = await _client
          .get(uri, headers: {'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const RecommendationsApiException('i18n.recommendationsTimeout');
    } catch (_) {
      throw const RecommendationsApiException(
        'i18n.recommendationsConnectionError',
      );
    }

    final decoded = _decode(response.body);
    if (response.statusCode != 200) {
      throw RecommendationsApiException(
        _errorMessage(response.statusCode, decoded),
        statusCode: response.statusCode,
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw const RecommendationsApiException(
        'i18n.recommendationsResponseError',
      );
    }

    final items = <Event>[];
    final raw = decoded['items'];
    if (raw is List) {
      for (final item in raw.whereType<Map<String, dynamic>>()) {
        try {
          final event = Event.fromJson(item);
          if (event.id.isNotEmpty) items.add(event);
        } catch (_) {
          // A malformed event must not break the whole list.
        }
      }
    }
    int number(String key, int fallback) =>
        decoded[key] is num ? (decoded[key] as num).toInt() : fallback;
    return EventPageResult(
      items: items,
      page: number('page', page),
      limit: number('limit', safeLimit),
      total: number('total', items.length),
    );
  }

  static dynamic _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  static String _errorMessage(int status, dynamic decoded) {
    if (status == 401) return 'i18n.recommendationsSessionExpired';
    if (status == 400) {
      // A 400 can only be the app's fault: the details go to the logs.
      final detail = decoded is Map ? decoded['error'] : null;
      debugPrint('GET /recommendations 400: $detail');
    }
    return 'i18n.recommendationsUnavailable';
  }
}

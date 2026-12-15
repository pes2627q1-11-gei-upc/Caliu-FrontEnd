import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../l10n/app_localizations.dart';
import 'auth_session.dart';
import 'event.dart';
import 'events_api.dart';

/// Maximum events per link, the same limit as the backend (#341).
const shareLinkMaxEvents = 50;

/// Format of the link codes, the same the backend validates (#341).
final _shareCodePattern = RegExp(r'^[A-Za-z0-9_-]{10}$');

bool isShareCode(String value) => _shareCodePattern.hasMatch(value);

enum ShareLinkFailure {
  /// No session or expired session (401).
  unauthorized,

  /// Empty, too long, repeated list or with invalid ids (400).
  invalidEventIds,

  /// None of the events exists (404 `EVENTS_NOT_FOUND`).
  eventsNotFound,

  /// Too many links in a short time (429 `RATE_LIMITED`).
  rateLimited,

  /// The server found no free code (503); it can be retried.
  unavailable,

  /// The opened link does not exist (404 `SHARE_LINK_NOT_FOUND`, #346).
  linkNotFound,
  network,
  invalidResponse,
  unknown,
}

class ShareLinkException implements Exception {
  const ShareLinkException(this.failure);

  final ShareLinkFailure failure;

  @override
  String toString() => 'ShareLinkException($failure)';
}

/// Shared link created in the backend. [eventIds] are the ones saved in it:
/// those that no longer exist are discarded.
class ShareLink {
  const ShareLink({
    required this.code,
    required this.url,
    required this.eventIds,
    required this.createdAt,
  });

  final String code;
  final String url;
  final List<String> eventIds;
  final DateTime createdAt;
}

/// Shared plan as returned by `GET /share-links/{code}` (#342).
class SharedPlan {
  const SharedPlan({
    required this.code,
    required this.events,
    required this.missing,
  });

  final String code;

  /// Events that still exist, in the link's order. Those that have already
  /// passed are still there (see `eventHasEnded`).
  final List<Event> events;

  /// How many events of the link have been deleted.
  final int missing;
}

/// POST /share-links (#341, HU #238) creates a single public link with several
/// events, only with a signed-in session. GET /share-links/{code} (#342)
/// queries it without a session, to open it in the app (#346).
class ShareLinksApi {
  ShareLinksApi({
    http.Client? client,
    String? baseUrl,
    AuthSessionStore? session,
    String Function()? languageCode,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _baseUrl = baseUrl ?? apiBaseUrl,
       _session = session ?? AuthSession(),
       _languageCode = languageCode ?? defaultEventsLanguageCode;

  final http.Client _client;
  final bool _ownsClient;
  final String _baseUrl;
  final AuthSessionStore _session;
  final String Function() _languageCode;
  final Duration timeout;

  Future<ShareLink> create(List<String> eventIds) async {
    // The backend compares ids case-insensitively and rejects
    // repeated ones: they are removed here so as not to lose the whole request
    // over a duplicate.
    final seen = <String>{};
    final ids = [
      for (final id in eventIds.map((id) => id.trim()))
        if (id.isNotEmpty && seen.add(id.toLowerCase())) id,
    ];
    if (ids.isEmpty || ids.length > shareLinkMaxEvents) {
      throw const ShareLinkException(ShareLinkFailure.invalidEventIds);
    }
    // If the session cannot be read, it is treated as if there were none.
    final token = await _session.readToken().catchError(
      (_) => null,
      test: (error) => error is Exception,
    );
    if (token == null || token.isEmpty) {
      throw const ShareLinkException(ShareLinkFailure.unauthorized);
    }

    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$_baseUrl/share-links'),
            headers: {
              'authorization': 'Bearer $token',
              'content-type': 'application/json',
            },
            body: jsonEncode({'eventIds': ids}),
          )
          .timeout(timeout);
    } on Exception {
      throw const ShareLinkException(ShareLinkFailure.network);
    }

    final data = _json(response);
    if (response.statusCode == 201 || response.statusCode == 200) {
      return _parse(data);
    }
    throw ShareLinkException(switch (response.statusCode) {
      400 => ShareLinkFailure.invalidEventIds,
      401 => ShareLinkFailure.unauthorized,
      404 => ShareLinkFailure.eventsNotFound,
      429 => ShareLinkFailure.rateLimited,
      503 => ShareLinkFailure.unavailable,
      _ => ShareLinkFailure.unknown,
    });
  }

  /// Public query of a link (#342), to open it in the app (#346). The
  /// titles arrive in the app language.
  Future<SharedPlan> fetch(String code) async {
    if (!isShareCode(code)) {
      throw const ShareLinkException(ShareLinkFailure.linkNotFound);
    }
    final http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse('$_baseUrl/share-links/$code')
                .replace(queryParameters: {'lang': _languageCode()}),
          )
          .timeout(timeout);
    } on Exception {
      throw const ShareLinkException(ShareLinkFailure.network);
    }
    final data = _json(response);
    return switch (response.statusCode) {
      200 => _parsePlan(code, data),
      404 => throw const ShareLinkException(ShareLinkFailure.linkNotFound),
      _ => throw const ShareLinkException(ShareLinkFailure.unknown),
    };
  }

  /// JSON body of the response, or an empty map if it is not one (e.g. an HTTP
  /// error from a proxy).
  Map<String, dynamic> _json(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) return body;
    } on FormatException {
      // Without JSON: it is decided only by the HTTP status.
    }
    return <String, dynamic>{};
  }

  SharedPlan _parsePlan(String code, Map<String, dynamic> data) {
    final items = data['events'];
    if (items is! List) {
      throw const ShareLinkException(ShareLinkFailure.invalidResponse);
    }
    final events = <Event>[];
    var missing = 0;
    for (final item in items.whereType<Map<String, dynamic>>()) {
      if (item['status'] == 'missing' || item['id'] is! String) {
        missing++;
        continue;
      }
      final imageUrl = item['imageUrl'];
      events.add(
        Event.fromJson({
          ...item,
          if (imageUrl is String) 'images': [imageUrl],
        }),
      );
    }
    return SharedPlan(
      code: code,
      events: List.unmodifiable(events),
      missing: missing,
    );
  }

  ShareLink _parse(Map<String, dynamic> data) {
    final code = data['code'];
    final rawUrl = data['url'];
    final ids = data['eventIds'];
    final createdAt = data['createdAt'] is String
        ? DateTime.tryParse(data['createdAt'] as String)
        : null;
    final url = rawUrl is String ? Uri.tryParse(rawUrl.trim()) : null;
    if (code is! String ||
        code.isEmpty ||
        url == null ||
        url.host.isEmpty ||
        !(url.isScheme('https') || url.isScheme('http')) ||
        ids is! List ||
        ids.isEmpty ||
        ids.any((id) => id is! String) ||
        createdAt == null) {
      throw const ShareLinkException(ShareLinkFailure.invalidResponse);
    }
    return ShareLink(
      code: code,
      url: url.toString(),
      eventIds: List.unmodifiable(ids.cast<String>()),
      createdAt: createdAt,
    );
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}

/// Translated message for each error when creating the link.
String shareLinkErrorMessage(ShareLinkFailure failure, AppLocalizations s) =>
    switch (failure) {
      ShareLinkFailure.unauthorized => s.shareLinkSessionExpired,
      ShareLinkFailure.invalidEventIds => s.shareLinkInvalidEvents,
      ShareLinkFailure.eventsNotFound => s.shareLinkEventsNotFound,
      ShareLinkFailure.rateLimited => s.shareLinkRateLimited,
      ShareLinkFailure.unavailable => s.shareLinkUnavailable,
      ShareLinkFailure.linkNotFound => s.sharedPlanNotFound,
      ShareLinkFailure.network => s.shareLinkNetworkError,
      ShareLinkFailure.invalidResponse ||
      ShareLinkFailure.unknown => s.shareLinkError,
    };

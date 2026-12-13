import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../l10n/app_localizations.dart';
import 'auth_session.dart';
import 'event.dart';
import 'events_api.dart';

/// Màxim d'esdeveniments per enllaç, el mateix límit que el backend (#341).
const shareLinkMaxEvents = 50;

/// Format dels codis dels enllaços, el mateix que valida el backend (#341).
final _shareCodePattern = RegExp(r'^[A-Za-z0-9_-]{10}$');

bool isShareCode(String value) => _shareCodePattern.hasMatch(value);

enum ShareLinkFailure {
  /// Sense sessió o sessió caducada (401).
  unauthorized,

  /// Llista buida, massa llarga, repetida o amb ids no vàlids (400).
  invalidEventIds,

  /// Cap dels esdeveniments existeix (404 `EVENTS_NOT_FOUND`).
  eventsNotFound,

  /// Massa enllaços en poc temps (429 `RATE_LIMITED`).
  rateLimited,

  /// El servidor no ha trobat cap codi lliure (503); es pot tornar a provar.
  unavailable,

  /// L'enllaç que s'obre no existeix (404 `SHARE_LINK_NOT_FOUND`, #346).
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

/// Enllaç compartit creat al backend. [eventIds] són els que s'hi han desat:
/// els que ja no existeixen es descarten.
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

/// Pla compartit tal com el retorna `GET /share-links/{code}` (#342).
class SharedPlan {
  const SharedPlan({
    required this.code,
    required this.events,
    required this.missing,
  });

  final String code;

  /// Esdeveniments que encara existeixen, en l'ordre de l'enllaç. Els que ja
  /// han passat hi continuen (vegeu `eventHasEnded`).
  final List<Event> events;

  /// Quants esdeveniments de l'enllaç s'han esborrat.
  final int missing;
}

/// POST /share-links (#341, HU #238) crea un únic enllaç públic amb diversos
/// esdeveniments, només amb sessió iniciada. GET /share-links/{code} (#342)
/// el consulta sense sessió, per obrir-lo a l'app (#346).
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
    // El backend compara els ids sense distingir majúscules i rebutja els
    // repetits: es treuen aquí per no perdre tota la petició per un duplicat.
    final seen = <String>{};
    final ids = [
      for (final id in eventIds.map((id) => id.trim()))
        if (id.isNotEmpty && seen.add(id.toLowerCase())) id,
    ];
    if (ids.isEmpty || ids.length > shareLinkMaxEvents) {
      throw const ShareLinkException(ShareLinkFailure.invalidEventIds);
    }
    // Si no es pot llegir la sessió, es tracta com si no n'hi hagués.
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

  /// Consulta pública d'un enllaç (#342), per obrir-lo a l'app (#346). Els
  /// títols arriben en l'idioma de l'app.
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

  /// Cos JSON de la resposta, o un mapa buit si no n'és (p. ex., un error
  /// HTTP d'un proxy).
  Map<String, dynamic> _json(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) return body;
    } on FormatException {
      // Sense JSON: es decideix només per l'estat HTTP.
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

/// Missatge traduït per a cada error en crear l'enllaç.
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

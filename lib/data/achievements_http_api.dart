import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'achievements_api.dart';
import 'auth_session.dart';

/// Achievement catalog against the real backend (task #230), replaces
/// [MockAchievementsApi]: `GET /achievements` → `{ items: [{ id, title,
/// description, icon, target, progress, unlocked }] }`.
class HttpAchievementsApi implements AchievementsApi {
  HttpAchievementsApi({
    http.Client? client,
    String? baseUrl,
    AuthSessionStore? session,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? apiBaseUrl,
       _session = session ?? AuthSession();

  final http.Client _client;
  final String _baseUrl;
  final AuthSessionStore _session;

  static const _unauthorized = AchievementsApiException(
    'i18n.achievementsSessionRequired',
    statusCode: 401,
  );

  @override
  Future<List<Achievement>> fetchAchievements() async {
    final String? token;
    try {
      token = await _session.readToken();
    } on Exception {
      throw _unauthorized;
    }
    // Without a session there is no need to even make the request.
    if (token == null || token.isEmpty) throw _unauthorized;

    final http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse('$_baseUrl/achievements'),
            headers: {'authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 15));
    } on Exception {
      throw const AchievementsApiException('i18n.achievementsNetworkError');
    }

    if (response.statusCode == 401) throw _unauthorized;
    if (response.statusCode != 200) {
      throw AchievementsApiException(
        'i18n.achievementsApiLoadError',
        statusCode: response.statusCode,
      );
    }
    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const AchievementsApiException('i18n.achievementsResponseError');
    }
    final items = decoded is Map<String, dynamic> ? decoded['items'] : null;
    if (items is! List) {
      throw const AchievementsApiException('i18n.achievementsResponseError');
    }
    return List.unmodifiable(
      items.whereType<Map<String, dynamic>>().map(Achievement.fromJson),
    );
  }
}

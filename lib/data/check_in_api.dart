import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_session.dart';

enum CheckInFailure {
  tooFar,
  outsideTimeWindow,
  lowAccuracy,
  noLocation,
  invalidRequest,
  unauthorized,
  notFound,
  network,
  invalidResponse,
  unknown,
}

class CheckInException implements Exception {
  const CheckInException(this.failure);

  final CheckInFailure failure;
}

class CheckInResult {
  const CheckInResult({
    required this.eventId,
    required this.checkedInAt,
    required this.distanceMeters,
    required this.alreadyCheckedIn,
  });

  final String eventId;
  final DateTime checkedInAt;
  final num distanceMeters;
  final bool alreadyCheckedIn;
}

/// Si l'usuari ja ha fet check-in a un esdeveniment
/// (`GET /events/{id}/check-in`, seguiment de #434).
class CheckInStatus {
  const CheckInStatus({required this.checkedIn, this.checkedInAt});

  final bool checkedIn;
  final DateTime? checkedInAt;
}

/// POST /events/{id}/check-in (#244). Sense persistència de coordenades.
class CheckInApi {
  CheckInApi({
    http.Client? client,
    String? baseUrl,
    AuthSessionStore? session,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _baseUrl = baseUrl ?? apiBaseUrl,
       _session = session ?? AuthSession();

  final http.Client _client;
  final bool _ownsClient;
  final String _baseUrl;
  final AuthSessionStore _session;
  final Duration timeout;

  Future<String?> _token() async {
    try {
      return await _session.readToken();
    } on Exception {
      throw const CheckInException(CheckInFailure.unauthorized);
    }
  }

  Future<bool> hasSession() async => (await _token())?.isNotEmpty == true;

  Future<CheckInResult> checkIn(
    String eventId, {
    required double lat,
    required double lng,
    required double accuracy,
  }) async {
    final token = await _token();
    if (token == null || token.isEmpty) {
      throw const CheckInException(CheckInFailure.unauthorized);
    }
    if (eventId.isEmpty ||
        !lat.isFinite ||
        lat < -90 ||
        lat > 90 ||
        !lng.isFinite ||
        lng < -180 ||
        lng > 180 ||
        !accuracy.isFinite ||
        accuracy < 0 ||
        accuracy > 100000) {
      throw const CheckInException(CheckInFailure.invalidRequest);
    }

    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse(
              '$_baseUrl/events/${Uri.encodeComponent(eventId)}/check-in',
            ),
            headers: {
              'authorization': 'Bearer $token',
              'content-type': 'application/json',
            },
            body: jsonEncode({'lat': lat, 'lng': lng, 'accuracy': accuracy}),
          )
          .timeout(timeout);
    } on Exception {
      throw const CheckInException(CheckInFailure.network);
    }

    Object? body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      // Un error HTTP pot arribar sense JSON (p. ex., un proxy).
    }
    final data = body is Map<String, dynamic> ? body : <String, dynamic>{};
    if (response.statusCode == 200 || response.statusCode == 201) {
      final date = data['checkedInAt'];
      final distance = data['distanceMeters'];
      final checkedInAt = date is String ? DateTime.tryParse(date) : null;
      if (data['eventId'] != eventId ||
          checkedInAt == null ||
          distance is! num ||
          !distance.isFinite ||
          distance < 0 ||
          data['alreadyCheckedIn'] is! bool) {
        throw const CheckInException(CheckInFailure.invalidResponse);
      }
      return CheckInResult(
        eventId: eventId,
        checkedInAt: checkedInAt,
        distanceMeters: distance,
        alreadyCheckedIn: data['alreadyCheckedIn'] as bool,
      );
    }
    final failure = switch (response.statusCode) {
      400 => CheckInFailure.invalidRequest,
      401 => CheckInFailure.unauthorized,
      404 => CheckInFailure.notFound,
      422 => switch (data['code']) {
        'CHECK_IN_TOO_FAR' => CheckInFailure.tooFar,
        'CHECK_IN_OUTSIDE_TIME_WINDOW' => CheckInFailure.outsideTimeWindow,
        'CHECK_IN_LOW_ACCURACY' => CheckInFailure.lowAccuracy,
        'CHECK_IN_NO_LOCATION' => CheckInFailure.noLocation,
        _ => CheckInFailure.unknown,
      },
      _ => CheckInFailure.unknown,
    };
    throw CheckInException(failure);
  }

  /// `GET /events/{id}/check-in`: si l'usuari autenticat ja hi ha fet
  /// check-in. Una petició petita, sense dades de l'esdeveniment. Llança
  /// [CheckInException] sense sessió (`unauthorized`), si l'esdeveniment no
  /// existeix (`notFound`), sense connexió (`network`) o amb una resposta
  /// inesperada.
  Future<CheckInStatus> fetchStatus(String eventId) async {
    final token = await _token();
    if (token == null || token.isEmpty) {
      throw const CheckInException(CheckInFailure.unauthorized);
    }
    final http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse(
              '$_baseUrl/events/${Uri.encodeComponent(eventId)}/check-in',
            ),
            headers: {'authorization': 'Bearer $token'},
          )
          .timeout(timeout);
    } on Exception {
      throw const CheckInException(CheckInFailure.network);
    }
    if (response.statusCode != 200) {
      throw CheckInException(switch (response.statusCode) {
        401 => CheckInFailure.unauthorized,
        404 => CheckInFailure.notFound,
        _ => CheckInFailure.unknown,
      });
    }
    Object? body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      body = null;
    }
    final checkedIn = body is Map<String, dynamic> ? body['checkedIn'] : null;
    if (checkedIn is! bool) {
      throw const CheckInException(CheckInFailure.invalidResponse);
    }
    final date = (body as Map<String, dynamic>)['checkedInAt'];
    return CheckInStatus(
      checkedIn: checkedIn,
      checkedInAt: date is String ? DateTime.tryParse(date) : null,
    );
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}

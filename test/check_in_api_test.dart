import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/check_in_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/check_in_fakes.dart';

Future<CheckInResult> _send(CheckInApi api) =>
    api.checkIn('event-1', lat: 41.387, lng: 2.1701, accuracy: 12);

Matcher _failure(CheckInFailure failure) => throwsA(
  isA<CheckInException>().having((error) => error.failure, 'failure', failure),
);

void main() {
  for (final status in [201, 200]) {
    test('POST autenticat: $status, coordenades i precisió reals', () async {
      final api = CheckInApi(
        session: CheckInSession(),
        baseUrl: 'http://localhost:3000',
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(
            request.url.toString(),
            'http://localhost:3000/events/event-1/check-in',
          );
          expect(request.headers['authorization'], 'Bearer jwt-test');
          expect(request.headers['content-type'], 'application/json');
          expect(jsonDecode(request.body), {
            'lat': 41.387,
            'lng': 2.1701,
            'accuracy': 12,
          });
          return http.Response(
            jsonEncode(checkInResponse(alreadyCheckedIn: status == 200)),
            status,
          );
        }),
      );
      final result = await _send(api);
      expect(result.eventId, 'event-1');
      expect(result.checkedInAt, DateTime.utc(2026, 12, 4, 18, 5));
      expect(result.distanceMeters, 14);
      expect(result.alreadyCheckedIn, status == 200);
    });
  }

  for (final token in [null, '']) {
    test('sense token ($token) no fa HTTP', () async {
      final api = CheckInApi(
        session: CheckInSession(token),
        client: MockClient((_) async => fail('No ha de fer HTTP')),
      );
      expect(await api.hasSession(), isFalse);
      await expectLater(_send(api), _failure(CheckInFailure.unauthorized));
    });
  }

  final failures = [
    (400, '', CheckInFailure.invalidRequest),
    (401, '', CheckInFailure.unauthorized),
    (404, '', CheckInFailure.notFound),
    (422, 'CHECK_IN_TOO_FAR', CheckInFailure.tooFar),
    (422, 'CHECK_IN_OUTSIDE_TIME_WINDOW', CheckInFailure.outsideTimeWindow),
    (422, 'CHECK_IN_LOW_ACCURACY', CheckInFailure.lowAccuracy),
    (422, 'CHECK_IN_NO_LOCATION', CheckInFailure.noLocation),
    (422, 'NEW_CODE', CheckInFailure.unknown),
    (500, '', CheckInFailure.unknown),
  ];
  for (final (status, code, failure) in failures) {
    test('$status $code: interpreta el codi sense dependre del text', () async {
      final api = CheckInApi(
        session: CheckInSession(),
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'code': code, 'error': 'Text arbitrari del servidor'}),
            status,
          ),
        ),
      );
      await expectLater(_send(api), _failure(failure));
    });
  }

  test('un error HTTP sense JSON conserva el significat de l’estat', () async {
    for (final (status, failure) in [
      (401, CheckInFailure.unauthorized),
      (503, CheckInFailure.unknown),
    ]) {
      final api = CheckInApi(
        session: CheckInSession(),
        client: MockClient(
          (_) async => http.Response('<html>Error</html>', status),
        ),
      );
      await expectLater(_send(api), _failure(failure));
    }
  });

  for (final body in [
    'invalid',
    '[]',
    '{}',
    jsonEncode({...checkInResponse(), 'eventId': 'other-event'}),
    jsonEncode({...checkInResponse(), 'checkedInAt': 'invalid'}),
    jsonEncode({...checkInResponse(), 'distanceMeters': -1}),
    jsonEncode({...checkInResponse(), 'alreadyCheckedIn': 'false'}),
  ]) {
    test('no confirma una resposta malformada: $body', () async {
      final api = CheckInApi(
        session: CheckInSession(),
        client: MockClient((_) async => http.Response(body, 201)),
      );
      await expectLater(_send(api), _failure(CheckInFailure.invalidResponse));
    });
  }

  test('error de connexió', () async {
    final api = CheckInApi(
      session: CheckInSession(),
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    await expectLater(_send(api), _failure(CheckInFailure.network));
  });

  test('temps d’espera limitat', () async {
    final api = CheckInApi(
      session: CheckInSession(),
      timeout: const Duration(milliseconds: 1),
      client: MockClient((_) => Completer<http.Response>().future),
    );
    await expectLater(_send(api), _failure(CheckInFailure.network));
  });

  test('no envia coordenades ni precisió invàlides', () async {
    final api = CheckInApi(
      session: CheckInSession(),
      client: MockClient((_) async => fail('No ha de fer HTTP')),
    );
    for (final (lat, lng, accuracy) in [
      (double.nan, 2.0, 12.0),
      (91.0, 2.0, 12.0),
      (41.0, -181.0, 12.0),
      (41.0, 2.0, -1.0),
      (41.0, 2.0, double.infinity),
      (41.0, 2.0, 100001.0),
    ]) {
      await expectLater(
        api.checkIn('event-1', lat: lat, lng: lng, accuracy: accuracy),
        _failure(CheckInFailure.invalidRequest),
      );
    }
  });
}

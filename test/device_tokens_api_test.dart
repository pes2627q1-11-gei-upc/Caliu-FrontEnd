import 'dart:convert';

import 'package:caliu/data/device_tokens_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

HttpDeviceTokensApi _api(Future<http.Response> Function(http.Request) handler) {
  final client = MockClient(handler);
  addTearDown(client.close);
  return HttpDeviceTokensApi(client: client, baseUrl: 'http://localhost:3000');
}

Future<void> _register(HttpDeviceTokensApi api, {String auth = 'jwt-prova'}) =>
    api.register(
      authToken: auth,
      deviceToken: 'fcm-token',
      platform: DevicePlatform.ios,
    );

void main() {
  test('PUT /users/me/devices amb el JWT, el token i la plataforma', () async {
    late http.Request sent;
    final api = _api((request) async {
      sent = request;
      return http.Response('', 204);
    });

    await _register(api);

    expect(sent.method, 'PUT');
    expect(sent.url.toString(), 'http://localhost:3000/users/me/devices');
    expect(sent.headers['authorization'], 'Bearer jwt-prova');
    expect(sent.headers['content-type'], startsWith('application/json'));
    expect(jsonDecode(sent.body), {'token': 'fcm-token', 'platform': 'ios'});
  });

  for (final status in [400, 401, 500]) {
    test('un $status llança DeviceTokensException amb el codi', () async {
      final api = _api((_) async => http.Response('{}', status));

      await expectLater(
        _register(api),
        throwsA(
          isA<DeviceTokensException>()
              .having((e) => e.statusCode, 'statusCode', status)
              .having((e) => e.isUnauthorized, 'isUnauthorized', status == 401),
        ),
      );
    });
  }

  test('un error de xarxa llança DeviceTokensException sense codi', () async {
    final api = _api((_) async => throw http.ClientException('sense xarxa'));

    await expectLater(
      _register(api),
      throwsA(
        isA<DeviceTokensException>().having(
          (e) => e.statusCode,
          'statusCode',
          isNull,
        ),
      ),
    );
  });

  test('sense sessió no fa cap petició', () async {
    var requests = 0;
    final api = _api((_) async {
      requests++;
      return http.Response('', 204);
    });

    await expectLater(
      _register(api, auth: ''),
      throwsA(
        isA<DeviceTokensException>().having(
          (e) => e.isUnauthorized,
          'isUnauthorized',
          isTrue,
        ),
      ),
    );
    expect(requests, 0);
  });

  test('el missatge de l\'excepció no inclou cap token', () {
    expect(
      const DeviceTokensException(statusCode: 400).toString(),
      'DeviceTokensException(statusCode: 400)',
    );
  });
}

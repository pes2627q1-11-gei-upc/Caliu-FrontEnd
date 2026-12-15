import 'dart:convert';

import 'package:caliu/data/notification_settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _settingsBody =
    '{"language":"ca","nearbyEvents":true,"chatMessages":false,"eventReminders":false}';

HttpNotificationSettingsRepository _repository(
  Future<http.Response> Function(http.Request) handler,
) {
  final client = MockClient(handler);
  addTearDown(client.close);
  return HttpNotificationSettingsRepository(
    client: client,
    baseUrl: 'http://localhost:3000',
  );
}

void main() {
  test('GET consulta els tres tipus amb el JWT i ignora l’idioma', () async {
    final repository = _repository((request) async {
      expect(request.method, 'GET');
      expect(request.url.toString(), 'http://localhost:3000/users/me/settings');
      expect(request.headers['authorization'], 'Bearer jwt-prova');
      return http.Response(_settingsBody, 200);
    });

    final settings = await repository.fetch('jwt-prova');
    expect(settings.nearbyEvents, isTrue);
    expect(settings.chatMessages, isFalse);
    expect(settings.eventReminders, isFalse);
  });

  for (final type in NotificationType.values) {
    for (final enabled in [false, true]) {
      test('PATCH ${type.name}=$enabled només envia aquell camp', () async {
        final repository = _repository((request) async {
          expect(request.method, 'PATCH');
          expect(request.url.path, '/users/me/settings');
          expect(request.headers['authorization'], 'Bearer jwt-prova');
          expect(request.headers['content-type'], contains('application/json'));
          expect(jsonDecode(request.body), {type.name: enabled});
          return http.Response(_settingsBody, 200);
        });

        await repository.update('jwt-prova', type, enabled);
      });
    }
  }

  for (final status in [400, 401, 404, 503]) {
    test('GET i PATCH propaguen l’estat HTTP $status', () async {
      final repository = _repository((_) async => http.Response('{}', status));
      final matcher = throwsA(
        isA<NotificationSettingsException>()
            .having((error) => error.statusCode, 'statusCode', status)
            .having(
              (error) => error.isUnauthorized,
              'isUnauthorized',
              status == 401,
            ),
      );

      await expectLater(repository.fetch('jwt-prova'), matcher);
      await expectLater(
        repository.update('jwt-prova', NotificationType.chatMessages, true),
        matcher,
      );
    });
  }

  for (final body in [
    'no és JSON',
    '[]',
    '{}',
    '{"nearbyEvents":true}',
    '{"nearbyEvents":"true","chatMessages":false}',
    '{"nearbyEvents":true,"chatMessages":null}',
  ]) {
    test('GET i PATCH rebutgen resposta invàlida: $body', () async {
      final repository = _repository((_) async => http.Response(body, 200));
      await expectLater(
        repository.fetch('jwt-prova'),
        throwsA(isA<NotificationSettingsException>()),
      );
      await expectLater(
        repository.update('jwt-prova', NotificationType.nearbyEvents, false),
        throwsA(isA<NotificationSettingsException>()),
      );
    });
  }

  test(
    'els errors de xarxa es converteixen en errors del repositori',
    () async {
      final repository = _repository((_) async {
        throw http.ClientException('Sense connexió');
      });
      await expectLater(
        repository.fetch('jwt-prova'),
        throwsA(isA<NotificationSettingsException>()),
      );
      await expectLater(
        repository.update('jwt-prova', NotificationType.chatMessages, false),
        throwsA(isA<NotificationSettingsException>()),
      );
    },
  );

  test('sense token no fa peticions i retorna 401', () async {
    final repository = _repository((_) async {
      fail('No ha de contactar amb el servidor sense sessió');
    });
    final matcher = throwsA(
      isA<NotificationSettingsException>().having(
        (error) => error.isUnauthorized,
        'isUnauthorized',
        isTrue,
      ),
    );
    await expectLater(repository.fetch(''), matcher);
    await expectLater(
      repository.update('', NotificationType.nearbyEvents, false),
      matcher,
    );
  });
}

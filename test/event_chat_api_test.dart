import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event_chat_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _Session implements AuthSessionStore {
  _Session([this.token = 'jwt-test']);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

HttpEventChatApi _api(
  Future<http.Response> Function(http.Request request) handler, {
  String? token = 'jwt-test',
}) => HttpEventChatApi(
  client: MockClient(handler),
  baseUrl: 'http://api.test',
  session: _Session(token),
);

Map<String, Object?> messageJson({
  String id = 'm1',
  String text = 'Ens veiem a l’entrada!',
  String? deletedAt,
  String? username = 'anna',
  String? avatarUrl = 'https://img.test/anna.png',
}) => {
  'id': id,
  'eventId': 'e1',
  'sender': {'id': 'u1', 'username': username, 'avatarUrl': avatarUrl},
  'text': deletedAt == null ? text : null,
  'createdAt': '2026-12-04T18:05:00.000Z',
  'deletedAt': deletedAt,
};

http.Response _json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

String _jwt(Map<String, Object> payload) {
  String part(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.${part(payload)}.signatura';
}

void main() {
  group('EventChatMessage.fromJson', () {
    test('llegeix l’autor amb la foto de perfil', () {
      final message = EventChatMessage.fromJson(messageJson())!;
      expect(message.id, 'm1');
      expect(message.sender.username, 'anna');
      expect(message.sender.avatarUrl, 'https://img.test/anna.png');
      expect(message.text, 'Ens veiem a l’entrada!');
      expect(message.isDeleted, isFalse);
      expect(message.createdAt.isUtc, isFalse);
    });

    test('un missatge esborrat no porta text', () {
      final message = EventChatMessage.fromJson(
        messageJson(deletedAt: '2026-12-04T18:10:00.000Z'),
      )!;
      expect(message.isDeleted, isTrue);
      expect(message.text, isNull);
    });

    test('autor sense compte ni foto', () {
      final message = EventChatMessage.fromJson(
        messageJson(username: null, avatarUrl: null),
      )!;
      expect(message.sender.username, isNull);
      expect(message.sender.avatarUrl, isNull);
    });

    test('rebutja els missatges mal formats', () {
      expect(EventChatMessage.fromJson('no'), isNull);
      expect(
        EventChatMessage.fromJson({...messageJson(), 'sender': 3}),
        isNull,
      );
      expect(
        EventChatMessage.fromJson({...messageJson(), 'text': null}),
        isNull,
      );
      expect(
        EventChatMessage.fromJson({...messageJson(), 'createdAt': 'ahir'}),
        isNull,
      );
    });
  });

  group('HttpEventChatApi', () {
    test('fetchRoom envia el JWT i llegeix la sala', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return _json({'id': 'r1', 'eventId': 'e1', 'memberCount': 12}, 200);
      });

      final room = await api.fetchRoom('e1');

      expect(seen.method, 'GET');
      expect(seen.url.toString(), 'http://api.test/events/e1/chat');
      expect(seen.headers['Authorization'], 'Bearer jwt-test');
      expect(room.id, 'r1');
      expect(room.memberCount, 12);
    });

    test('sense «Hi aniré» és NOT_A_MEMBER', () async {
      final api = _api(
        (_) async => _json({'error': 'No', 'code': 'NOT_A_MEMBER'}, 403),
      );
      await expectLater(
        api.fetchRoom('e1'),
        throwsA(
          isA<EventChatException>().having(
            (e) => e.failure,
            'failure',
            EventChatFailure.notMember,
          ),
        ),
      );
    });

    test('sense sessió no fa cap petició', () async {
      var calls = 0;
      final api = _api((_) async {
        calls++;
        return _json({}, 200);
      }, token: null);
      await expectLater(
        api.fetchRoom('e1'),
        throwsA(
          isA<EventChatException>().having(
            (e) => e.isUnauthorized,
            'isUnauthorized',
            isTrue,
          ),
        ),
      );
      expect(calls, 0);
    });

    test('fetchMessages demana la pàgina i salta els mal formats', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return _json({
          'items': [
            messageJson(id: 'm1'),
            {'id': 'trencat'},
            messageJson(id: 'm2'),
          ],
          'nextCursor': 'm1',
        }, 200);
      });

      final page = await api.fetchMessages('e1', before: 'm9', limit: 20);

      expect(seen.url.path, '/events/e1/messages');
      expect(seen.url.queryParameters, {'limit': '20', 'before': 'm9'});
      expect(page.items.map((m) => m.id), ['m1', 'm2']);
      expect(page.nextCursor, 'm1');
    });

    test('fetchMessages sense before demana els més recents', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return _json({'items': [], 'nextCursor': null}, 200);
      });

      final page = await api.fetchMessages('e1');

      expect(seen.url.queryParameters, {'limit': '$eventChatPageSize'});
      expect(page.items, isEmpty);
      expect(page.nextCursor, isNull);
    });

    test('sendMessage envia el text net i retorna el missatge', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return _json(messageJson(text: 'Hola'), 201);
      });

      final message = await api.sendMessage('e1', '  Hola  ');

      expect(seen.method, 'POST');
      expect(seen.url.path, '/events/e1/messages');
      expect(jsonDecode(seen.body), {'text': 'Hola'});
      expect(seen.headers['Content-Type'], startsWith('application/json'));
      expect(message.text, 'Hola');
    });

    test('sendMessage no envia un text buit ni massa llarg', () async {
      final api = _api((_) async => fail('No s’ha de fer cap petició'));
      for (final text in ['   ', 'a' * (maxEventChatMessageLength + 1)]) {
        await expectLater(
          api.sendMessage('e1', text),
          throwsA(
            isA<EventChatException>().having(
              (e) => e.failure,
              'failure',
              EventChatFailure.invalidText,
            ),
          ),
        );
      }
    });

    test('sendMessage tradueix els codis d’error', () async {
      final cases = {
        429: (null, EventChatFailure.rateLimited),
        400: ('INVALID_TEXT', EventChatFailure.invalidText),
        401: (null, EventChatFailure.unauthorized),
        404: (null, EventChatFailure.notFound),
        500: (null, EventChatFailure.unknown),
      };
      for (final MapEntry(key: status, value: (code, failure))
          in cases.entries) {
        final api = _api(
          (_) async =>
              _json({'error': 'x', if (code != null) 'code': code}, status),
        );
        await expectLater(
          api.sendMessage('e1', 'Hola'),
          throwsA(
            isA<EventChatException>().having(
              (e) => e.failure,
              'failure',
              failure,
            ),
          ),
          reason: 'HTTP $status',
        );
      }
    });

    test('deleteMessage fa DELETE i accepta 204', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return http.Response('', 204);
      });

      await api.deleteMessage('e1', 'm1');

      expect(seen.method, 'DELETE');
      expect(seen.url.path, '/events/e1/messages/m1');
    });

    test('deleteMessage d’un altre és NOT_MESSAGE_OWNER', () async {
      final api = _api(
        (_) async => _json({'error': 'x', 'code': 'NOT_MESSAGE_OWNER'}, 403),
      );
      await expectLater(
        api.deleteMessage('e1', 'm1'),
        throwsA(
          isA<EventChatException>().having(
            (e) => e.failure,
            'failure',
            EventChatFailure.notOwner,
          ),
        ),
      );
    });

    test('sense connexió és un error de xarxa', () async {
      final api = _api((_) async => throw http.ClientException('offline'));
      await expectLater(
        api.fetchMessages('e1'),
        throwsA(
          isA<EventChatException>().having(
            (e) => e.failure,
            'failure',
            EventChatFailure.network,
          ),
        ),
      );
    });

    test('una resposta sense el format esperat és invalidResponse', () async {
      final api = _api((_) async => http.Response('<html>', 200));
      await expectLater(
        api.fetchRoom('e1'),
        throwsA(
          isA<EventChatException>().having(
            (e) => e.failure,
            'failure',
            EventChatFailure.invalidResponse,
          ),
        ),
      );
    });

    test('currentUserId llegeix el sub del JWT', () async {
      final api = HttpEventChatApi(
        client: MockClient((_) async => fail('Sense peticions')),
        baseUrl: 'http://api.test',
        session: _Session(_jwt({'sub': 'u42', 'jti': 'x'})),
      );
      expect(await api.currentUserId(), 'u42');
    });
  });

  test('userIdFromToken ignora els tokens mal formats', () {
    expect(userIdFromToken('no-es-un-jwt'), isNull);
    expect(userIdFromToken('a.b.c'), isNull);
    expect(userIdFromToken(_jwt({'sub': 'u1'})), 'u1');
  });

  group('MockEventChatApi', () {
    test('només hi entren els membres', () async {
      final api = MockEventChatApi(memberOf: {'e1'});
      expect((await api.fetchRoom('e1')).eventId, 'e1');
      await expectLater(
        api.fetchRoom('e2'),
        throwsA(isA<EventChatException>()),
      );
      api.setMember('e2', member: true);
      expect((await api.fetchRoom('e2')).eventId, 'e2');
    });

    test('envia, pagina i esborra', () async {
      final api = MockEventChatApi();
      for (var i = 0; i < 5; i++) {
        await api.sendMessage('e1', 'Missatge $i');
      }

      final last = await api.fetchMessages('e1', limit: 2);
      expect(last.items.map((m) => m.text), ['Missatge 3', 'Missatge 4']);
      final older = await api.fetchMessages(
        'e1',
        before: last.nextCursor,
        limit: 10,
      );
      expect(older.items.map((m) => m.text), [
        'Missatge 0',
        'Missatge 1',
        'Missatge 2',
      ]);
      expect(older.nextCursor, isNull);

      await api.deleteMessage('e1', last.items.first.id);
      final after = await api.fetchMessages('e1', limit: 2);
      expect(after.items.first.isDeleted, isTrue);
      expect(after.items.first.text, isNull);
    });

    test('no deixa esborrar missatges dels altres', () async {
      final api = MockEventChatApi(
        seed: {
          'e1': [EventChatMessage.fromJson(messageJson())!],
        },
      );
      await expectLater(
        api.deleteMessage('e1', 'm1'),
        throwsA(
          isA<EventChatException>().having(
            (e) => e.failure,
            'failure',
            EventChatFailure.notOwner,
          ),
        ),
      );
    });
  });
}

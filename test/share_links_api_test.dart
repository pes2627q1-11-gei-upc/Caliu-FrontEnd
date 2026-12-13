import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/share_links_api.dart';
import 'package:caliu/l10n/app_localizations_ca.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _Session implements AuthSessionStore {
  _Session(this.token, {this.fails = false});

  String? token;
  final bool fails;

  @override
  Future<String?> readToken() async {
    if (fails) throw Exception('keychain');
    return token;
  }

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

const _a = '6710f1c2a1b2c3d4e5f60718';
const _b = '6710f1c2a1b2c3d4e5f60740';

Map<String, dynamic> _ok(List<String> ids) => {
  'code': 'Ab3_d-Ef9Z',
  'url': 'https://caliu.example/s/Ab3_d-Ef9Z',
  'eventIds': ids,
  'createdAt': '2026-12-07T10:00:00.000Z',
};

ShareLinksApi _api(MockClientHandler handler, {AuthSessionStore? session}) =>
    ShareLinksApi(
      client: MockClient(handler),
      baseUrl: 'https://api.test',
      session: session ?? _Session('jwt'),
    );

Future<ShareLinkFailure> _failure(Future<Object?> future) async {
  try {
    await future;
  } on ShareLinkException catch (e) {
    return e.failure;
  }
  fail('Havia de llançar ShareLinkException');
}

void main() {
  group('ShareLinksApi.create', () {
    test('envia els ids amb el token i retorna l’enllaç', () async {
      late http.Request sent;
      final api = _api((request) async {
        sent = request;
        return http.Response(jsonEncode(_ok([_a, _b])), 201);
      });

      final link = await api.create([_a, _b]);

      expect(sent.method, 'POST');
      expect(sent.url.toString(), 'https://api.test/share-links');
      expect(sent.headers['authorization'], 'Bearer jwt');
      expect(sent.headers['content-type'], startsWith('application/json'));
      expect(jsonDecode(sent.body), {
        'eventIds': [_a, _b],
      });
      expect(link.code, 'Ab3_d-Ef9Z');
      expect(link.url, 'https://caliu.example/s/Ab3_d-Ef9Z');
      expect(link.eventIds, [_a, _b]);
      expect(link.createdAt, DateTime.utc(2026, 12, 7, 10));
    });

    test('treu repetits sense distingir majúscules abans d’enviar', () async {
      late Object? body;
      final api = _api((request) async {
        body = jsonDecode(request.body);
        return http.Response(jsonEncode(_ok([_a])), 201);
      });

      await api.create([_a, _a.toUpperCase(), ' $_b ', '']);

      expect(body, {
        'eventIds': [_a, _b],
      });
    });

    test('retorna només els ids desats si se n’han descartat', () async {
      final api = _api((_) async => http.Response(jsonEncode(_ok([_b])), 201));

      final link = await api.create([_a, _b]);

      expect(link.eventIds, [_b]);
    });

    test('llista buida o de més de 50: no fa cap petició', () async {
      var calls = 0;
      final api = _api((_) async {
        calls++;
        return http.Response('{}', 201);
      });

      expect(await _failure(api.create([])), ShareLinkFailure.invalidEventIds);
      expect(
        await _failure(api.create([for (var i = 0; i < 51; i++) 'id-$i'])),
        ShareLinkFailure.invalidEventIds,
      );
      expect(calls, 0);
    });

    test('sense sessió o si no es pot llegir: unauthorized', () async {
      var calls = 0;
      Future<http.Response> handler(http.Request _) async {
        calls++;
        return http.Response('{}', 201);
      }

      expect(
        await _failure(_api(handler, session: _Session(null)).create([_a])),
        ShareLinkFailure.unauthorized,
      );
      expect(
        await _failure(_api(handler, session: _Session('')).create([_a])),
        ShareLinkFailure.unauthorized,
      );
      expect(
        await _failure(
          _api(handler, session: _Session('jwt', fails: true)).create([_a]),
        ),
        ShareLinkFailure.unauthorized,
      );
      expect(calls, 0);
    });

    final errors = {
      400: (
        {'error': 'x', 'code': 'INVALID_EVENT_IDS'},
        ShareLinkFailure.invalidEventIds,
      ),
      401: ({'error': 'x'}, ShareLinkFailure.unauthorized),
      404: (
        {'error': 'x', 'code': 'EVENTS_NOT_FOUND'},
        ShareLinkFailure.eventsNotFound,
      ),
      429: (
        {'error': 'x', 'code': 'RATE_LIMITED'},
        ShareLinkFailure.rateLimited,
      ),
      503: (
        {'error': 'x', 'code': 'SHARE_CODE_UNAVAILABLE'},
        ShareLinkFailure.unavailable,
      ),
      500: ({'error': 'x'}, ShareLinkFailure.unknown),
    };
    for (final MapEntry(key: status, value: (body, expected))
        in errors.entries) {
      test('$status → $expected', () async {
        final api = _api((_) async => http.Response(jsonEncode(body), status));
        expect(await _failure(api.create([_a])), expected);
      });
    }

    test('error sense JSON (p. ex., un proxy) no peta', () async {
      final api = _api((_) async => http.Response('<html>502</html>', 502));
      expect(await _failure(api.create([_a])), ShareLinkFailure.unknown);
    });

    test('error de xarxa o temps esgotat: network', () async {
      final api = _api((_) async => throw http.ClientException('offline'));
      expect(await _failure(api.create([_a])), ShareLinkFailure.network);

      final slow = ShareLinksApi(
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return http.Response(jsonEncode(_ok([_a])), 201);
        }),
        baseUrl: 'https://api.test',
        session: _Session('jwt'),
        timeout: const Duration(milliseconds: 1),
      );
      expect(await _failure(slow.create([_a])), ShareLinkFailure.network);
    });

    final badBodies = <String, Object?>{
      'no és JSON': null,
      'sense url': {
        ..._ok([_a]),
      }..remove('url'),
      'url sense esquema web': {
        ..._ok([_a]),
        'url': 'ftp://x/s/1',
      },
      'url relativa': {
        ..._ok([_a]),
        'url': '/s/Ab3_d-Ef9Z',
      },
      'sense code': {
        ..._ok([_a]),
        'code': '',
      },
      'eventIds buit': {..._ok([]), 'eventIds': <String>[]},
      'eventIds amb números': {
        ..._ok([_a]),
        'eventIds': [1],
      },
      'createdAt no vàlid': {
        ..._ok([_a]),
        'createdAt': 'ahir',
      },
    };
    for (final MapEntry(key: name, value: body) in badBodies.entries) {
      test('resposta 201 incorrecta ($name): invalidResponse', () async {
        final api = _api(
          (_) async =>
              http.Response(body == null ? 'hola' : jsonEncode(body), 201),
        );
        expect(
          await _failure(api.create([_a])),
          ShareLinkFailure.invalidResponse,
        );
      });
    }
  });

  test('cada error té un missatge traduït', () {
    final strings = AppLocalizationsCa();
    final messages = {
      for (final failure in ShareLinkFailure.values)
        failure: shareLinkErrorMessage(failure, strings),
    };
    expect(messages.values, everyElement(isNotEmpty));
    expect(
      messages[ShareLinkFailure.rateLimited],
      strings.shareLinkRateLimited,
    );
    expect(
      messages[ShareLinkFailure.eventsNotFound],
      strings.shareLinkEventsNotFound,
    );
    expect(messages[ShareLinkFailure.network], strings.shareLinkNetworkError);
    expect(
      messages[ShareLinkFailure.unavailable],
      strings.shareLinkUnavailable,
    );
  });

  test('close no tanca un client injectat', () {
    var closed = false;
    final client = _TrackingClient(() => closed = true);
    ShareLinksApi(client: client, session: _Session('jwt')).close();
    expect(closed, isFalse);
  });
}

class _TrackingClient extends http.BaseClient {
  _TrackingClient(this.onClose);

  final void Function() onClose;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      throw UnimplementedError();

  @override
  void close() => onClose();
}

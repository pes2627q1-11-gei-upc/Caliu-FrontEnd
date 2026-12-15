import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/going_api.dart';
import 'package:caliu/data/going_controller.dart';
import 'package:caliu/data/going_http_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _MemorySession implements AuthSessionStore {
  _MemorySession([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

const _base = 'http://localhost:3000';
const _id = '64b7f0c2a1b2c3d4e5f60718';
final _event = Event(id: _id, title: 'Concert al Palau');

HttpGoingApi _api(
  Future<http.Response> Function(http.Request) handler, {
  String? token = 'tok',
}) => HttpGoingApi(
  client: MockClient(handler),
  baseUrl: _base,
  session: _MemorySession(token),
);

Matcher _throws(String message, int? status) => throwsA(
  isA<GoingApiException>()
      .having((e) => e.message, 'message', message)
      .having((e) => e.statusCode, 'statusCode', status),
);

void main() {
  group('GET /users/me/going', () {
    test('llegeix els actes amb el token i conserva l\'ordre', () async {
      late http.Request sent;
      final api = _api((request) async {
        sent = request;
        return http.Response(
          jsonEncode({
            'items': [
              {'id': _id, 'title': 'Concert al Palau'},
              {'id': 'b', 'title': 'Fira', 'venue': 'Plaça Major'},
            ],
          }),
          200,
        );
      });

      final events = await api.fetchGoing();

      expect(sent.method, 'GET');
      expect(sent.url.toString(), '$_base/users/me/going');
      expect(sent.headers['authorization'], 'Bearer tok');
      expect(events.map((e) => e.id), [_id, 'b']);
      expect(events[1].venue, 'Plaça Major');
    });

    test('una resposta sense items és un error de càrrega', () async {
      final api = _api((_) async => http.Response('{"foo":1}', 200));
      await expectLater(api.fetchGoing(), _throws('i18n.goingLoadError', null));
    });

    test('un cos que no és JSON és un error de càrrega', () async {
      final api = _api((_) async => http.Response('<html>', 200));
      await expectLater(api.fetchGoing(), _throws('i18n.goingLoadError', null));
    });

    test('401 demana sessió', () async {
      final api = _api((_) async => http.Response('', 401));
      await expectLater(
        api.fetchGoing(),
        _throws('i18n.goingSessionRequired', 401),
      );
    });

    test('sense token no fa cap petició', () async {
      var calls = 0;
      final api = _api((_) async {
        calls++;
        return http.Response('{"items":[]}', 200);
      }, token: null);
      await expectLater(
        api.fetchGoing(),
        _throws('i18n.goingSessionRequired', 401),
      );
      expect(calls, 0);
    });

    test('500 és un error de càrrega', () async {
      final api = _api((_) async => http.Response('', 500));
      await expectLater(api.fetchGoing(), _throws('i18n.goingLoadError', 500));
    });

    test('sense xarxa: error de connexió', () async {
      final api = _api((_) async => throw http.ClientException('offline'));
      await expectLater(
        api.fetchGoing(),
        _throws('i18n.goingNetworkError', null),
      );
    });
  });

  group('PUT/DELETE /events/{id}/going', () {
    test('marcar fa PUT i desmarcar fa DELETE, sense cos', () async {
      final sent = <http.Request>[];
      final api = _api((request) async {
        sent.add(request);
        return http.Response('', 204);
      });

      await api.setGoing(_event, going: true);
      await api.setGoing(_event, going: false);

      expect(sent.map((r) => r.method), ['PUT', 'DELETE']);
      for (final request in sent) {
        expect(request.url.toString(), '$_base/events/$_id/going');
        expect(request.headers['authorization'], 'Bearer tok');
        expect(request.body, isEmpty);
      }
    });

    test('409: l\'acte ja ha acabat o està arxivat', () async {
      final api = _api((_) async => http.Response('{"error":"x"}', 409));
      await expectLater(
        api.setGoing(_event, going: true),
        _throws('i18n.goingEventEnded', 409),
      );
    });

    test('404: l\'acte ja no existeix', () async {
      final api = _api((_) async => http.Response('{"error":"x"}', 404));
      await expectLater(
        api.setGoing(_event, going: false),
        _throws('i18n.goingEventNotFound', 404),
      );
    });

    test('401 demana sessió', () async {
      final api = _api((_) async => http.Response('', 401));
      await expectLater(
        api.setGoing(_event, going: true),
        _throws('i18n.goingSessionRequired', 401),
      );
    });

    test('un altre error és genèric', () async {
      final api = _api((_) async => http.Response('', 500));
      await expectLater(
        api.setGoing(_event, going: true),
        _throws('i18n.goingUpdateError', 500),
      );
    });

    test('un acte sense id no fa cap petició', () async {
      var calls = 0;
      final api = _api((_) async {
        calls++;
        return http.Response('', 204);
      });
      await expectLater(
        api.setGoing(Event(id: '', title: 'x'), going: true),
        _throws('i18n.goingEventMissing', 400),
      );
      expect(calls, 0);
    });
  });

  test('createGoingApi fa servir el backend', () {
    expect(createGoingApi(session: _MemorySession()), isA<HttpGoingApi>());
  });

  test('amb el controlador: un 409 desfà el canvi optimista', () async {
    final going = GoingController(
      _api((_) async => http.Response('{"error":"x"}', 409)),
    );

    await expectLater(going.toggle(_event), throwsA(isA<GoingApiException>()));

    expect(going.isGoing(_id), isFalse);
    expect(going.isPending(_id), isFalse);
  });

  group('GoingController: un GET antic no trepitja un canvi confirmat', () {
    const listed = {'id': _id, 'title': 'Concert al Palau'};

    /// Mocked backend: each GET responds, in order, when its gate completes
    /// and with its list. The PUT and the DELETE respond 204 instantly.
    GoingController controller(
      List<(Completer<void>, List<Map<String, Object>>)> gets,
    ) {
      var calls = 0;
      return GoingController(
        _api((request) async {
          if (request.method != 'GET') return http.Response('', 204);
          final (gate, items) = gets[calls++];
          await gate.future;
          return http.Response(jsonEncode({'items': items}), 200);
        }),
      );
    }

    test('un pla desmarcat no torna a aparèixer', () async {
      final slow = Completer<void>();
      final going = controller([
        (Completer<void>()..complete(), [listed]),
        (slow, [listed]),
      ]);
      await going.load();
      expect(going.isGoing(_id), isTrue);

      // The GET goes out before the DELETE, but responds afterwards with the
      // plan.
      final loading = going.load();
      expect(await going.toggle(_event), isFalse);
      slow.complete();
      await loading;

      expect(going.isGoing(_id), isFalse);
      expect(going.events, isEmpty);
    });

    test('un pla marcat no desapareix', () async {
      final slow = Completer<void>();
      final going = controller([(slow, [])]);

      // The GET goes out before the PUT, but responds afterwards without the
      // plan.
      final loading = going.load();
      expect(await going.toggle(_event), isTrue);
      slow.complete();
      await loading;

      expect(going.isGoing(_id), isTrue);
      expect(going.events.map((e) => e.id), [_id]);
    });

    test('un GET que surt després del canvi sí que mana', () async {
      final going = controller([
        (Completer<void>()..complete(), []),
        (Completer<void>()..complete(), []),
      ]);
      expect(await going.toggle(_event), isTrue);

      // Another device has unmarked it: the new GET must reflect it.
      await going.load();

      expect(going.isGoing(_id), isFalse);
    });
  });
}

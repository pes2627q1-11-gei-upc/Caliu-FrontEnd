import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/event_chat_api.dart';
import 'package:caliu/data/gif_api.dart';
import 'package:caliu/event_chat_screen.dart';
import 'package:caliu/widgets/event_chat/event_chat_message_tile.dart';
import 'package:caliu/widgets/event_chat/gif_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/event_chat_fakes.dart';
import 'support/localized_test_app.dart';

const _gifUrl = 'https://static.klipy.com/ii/abc/18/ce/u2T4lKAV.gif';

String _url(String id, String format) =>
    'https://static.klipy.com/ii/$id/$format.gif';

Map<String, dynamic> _result(String id, {String? description}) => {
  'id': id,
  'content_description': description ?? 'GIF $id',
  'media_formats': {
    'tinygif': {'url': _url(id, 'tiny')},
    'mediumgif': {'url': _url(id, 'medium')},
    'gif': {'url': _url(id, 'full')},
  },
};

Gif _gif(String id) =>
    Gif(id: id, previewUrl: _url(id, 'tiny'), url: _url(id, 'medium'));

/// Mocked search: remembers the calls and lets the test decide the responses.
class _FakeGifApi implements GifApi {
  final List<String> calls = [];

  /// Unexpected error (not GifApiException) instead of a response.
  Object? throwOther;
  GifPage trendingPage = GifPage([_gif('t1'), _gif('t2')], next: 'p2');
  GifPage morePage = GifPage([_gif('t3')]);
  GifPage searchPage = GifPage([_gif('s1')]);
  bool fail = false;

  @override
  Future<GifPage> trending({String? pos}) async {
    calls.add('trending:${pos ?? ''}');
    if (throwOther case final error?) throw error;
    if (fail) throw const GifApiException('network');
    return pos == null ? trendingPage : morePage;
  }

  @override
  Future<GifPage> search(String query, {String? pos}) async {
    calls.add('search:$query:${pos ?? ''}');
    if (fail) throw const GifApiException('network');
    return searchPage;
  }
}

/// Chat repository that remembers the sent texts.
class _RecordingChatApi extends MockEventChatApi {
  _RecordingChatApi() : super(userId: 'me');

  final List<String> sent = [];

  @override
  Future<EventChatMessage> sendMessage(String eventId, String text) {
    sent.add(text);
    return super.sendMessage(eventId, text);
  }
}

Future<void> _pumpPicker(WidgetTester tester, GifApi api) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: Scaffold(
        body: GifPicker(api: api, debounce: const Duration(milliseconds: 10)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('isGifMessage', () {
    test('accepta un sol URL https de KLIPY', () {
      expect(isGifMessage(_gifUrl), isTrue);
      expect(isGifMessage('  $_gifUrl  '), isTrue);
      expect(isGifMessage('https://klipy.com/gifs/hola'), isTrue);
    });

    test('rebutja text, altres dominis i URL disfressats', () {
      expect(isGifMessage(null), isFalse);
      expect(isGifMessage(''), isFalse);
      expect(isGifMessage('Hola!'), isFalse);
      expect(isGifMessage('mira $_gifUrl'), isFalse);
      expect(isGifMessage('http://static.klipy.com/a.gif'), isFalse);
      expect(isGifMessage('https://example.com/a.gif'), isFalse);
      expect(isGifMessage('https://klipy.com.evil.com/a.gif'), isFalse);
      expect(isGifMessage('https://evilklipy.com/a.gif'), isFalse);
      expect(isGifMessage('https://user@static.klipy.com/a.gif'), isFalse);
      expect(isGifMessage('https://static.klipy.com:8443/a.gif'), isFalse);
      expect(isGifMessage('https://klipy.com/'), isFalse);
    });
  });

  test('klipyLocale segueix l’idioma de l’app', () {
    expect(klipyLocale('ca'), 'ca_ES');
    expect(klipyLocale('es_ES'), 'es_ES');
    expect(klipyLocale('en'), 'en_US');
    expect(klipyLocale('fr'), 'en_US');
  });

  group('parseGifPage', () {
    test('tria la mida mitjana per enviar i la petita per a la graella', () {
      final page = parseGifPage({
        'results': [_result('a', description: 'hola')],
        'next': 'xyz',
      });
      final gif = page.items.single;
      expect(gif.id, 'a');
      expect(gif.url, _url('a', 'medium'));
      expect(gif.previewUrl, _url('a', 'tiny'));
      expect(gif.description, 'hola');
      expect(page.next, 'xyz');
    });

    test(
      'sense mida mitjana fa servir l’original i descarta els no vàlids',
      () {
        final page = parseGifPage({
          'results': [
            {
              'id': 'b',
              'title': 'títol',
              'media_formats': {
                'gif': {'url': _url('b', 'full')},
              },
            },
            {
              'id': 'c',
              'media_formats': {
                'gif': {'url': 'https://example.com/c.gif'},
              },
            },
            {'id': 'd'},
            'no és un objecte',
          ],
          'next': '0',
        });
        expect(page.items.single.url, _url('b', 'full'));
        expect(page.items.single.previewUrl, _url('b', 'full'));
        expect(page.items.single.description, 'títol');
        expect(page.next, isNull);
      },
    );

    test('una resposta sense resultats és un error de format', () {
      expect(() => parseGifPage({'foo': 1}), throwsFormatException);
      expect(() => parseGifPage([]), throwsFormatException);
    });
  });

  group('KlipyGifApi', () {
    test('demana les tendències i la cerca amb els paràmetres', () async {
      final requests = <Uri>[];
      final api = KlipyGifApi(
        apiKey: 'k',
        localeName: 'es',
        client: MockClient((request) async {
          requests.add(request.url);
          return http.Response(
            jsonEncode({
              'results': [_result('a')],
              'next': 'n',
            }),
            200,
          );
        }),
      );

      expect((await api.trending()).items.single.id, 'a');
      await api.search('  hola  ', pos: 'n');
      await api.search('   ');

      expect(requests[0].path, '/v2/featured');
      expect(requests[0].queryParameters, containsPair('key', 'k'));
      expect(requests[0].queryParameters, containsPair('locale', 'es_ES'));
      expect(requests[0].queryParameters, containsPair('limit', '24'));
      expect(requests[0].queryParameters.containsKey('pos'), isFalse);
      expect(requests[1].path, '/v2/search');
      expect(requests[1].queryParameters, containsPair('q', 'hola'));
      expect(requests[1].queryParameters, containsPair('pos', 'n'));
      // An empty search goes back to the trending ones.
      expect(requests[2].path, '/v2/featured');
    });

    test('els errors de xarxa i de resposta són GifApiException', () async {
      Future<void> expectFailure(MockClient client) => expectLater(
        KlipyGifApi(apiKey: 'k', client: client).trending(),
        throwsA(isA<GifApiException>()),
      );

      await expectFailure(MockClient((_) async => http.Response('', 401)));
      await expectFailure(MockClient((_) async => http.Response('{', 200)));
      await expectFailure(
        MockClient((_) async => throw http.ClientException('offline')),
      );
      // Errors that are not from `http` (e.g. TLS on the phone).
      await expectFailure(
        MockClient((_) async => throw StateError('handshake')),
      );
      // Valid JSON but with unexpected types.
      await expectFailure(
        MockClient((_) async => http.Response('{"results": 1}', 200)),
      );
      await expectLater(
        KlipyGifApi(
          apiKey: 'k',
          timeout: const Duration(milliseconds: 1),
          client: MockClient((_) => Completer<http.Response>().future),
        ).trending(),
        throwsA(isA<GifApiException>()),
      );
    });
  });

  group('GifPicker', () {
    testWidgets('mostra les tendències i cerca en escriure', (tester) async {
      final api = _FakeGifApi();
      await _pumpPicker(tester, api);

      expect(find.byKey(const ValueKey('gif-picker-item-t1')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('gif-picker-attribution')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('gif-picker-search')),
        'hola',
      );
      await tester.pumpAndSettle();
      expect(api.calls.last, 'search:hola:');
      expect(find.byKey(const ValueKey('gif-picker-item-s1')), findsOneWidget);
      expect(find.byKey(const ValueKey('gif-picker-item-t1')), findsNothing);
    });

    testWidgets('en arribar al final carrega la pàgina següent', (
      tester,
    ) async {
      final api = _FakeGifApi()
        ..trendingPage = GifPage([
          for (var i = 0; i < 12; i++) _gif('t$i'),
        ], next: 'p2')
        ..morePage = GifPage([_gif('t11'), _gif('extra')]);
      await _pumpPicker(tester, api);

      await tester.drag(
        find.byKey(const ValueKey('gif-picker-grid')),
        const Offset(0, -3000),
      );
      await tester.pumpAndSettle();
      expect(api.calls, contains('trending:p2'));
      await tester.drag(
        find.byKey(const ValueKey('gif-picker-grid')),
        const Offset(0, -3000),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('gif-picker-item-extra')),
        findsOneWidget,
      );
      // The repeated one is not duplicated and there are no more pages.
      expect(find.byKey(const ValueKey('gif-picker-item-t11')), findsOneWidget);
      expect(api.calls.where((c) => c == 'trending:p2'), hasLength(1));
    });

    testWidgets('si falla mostra l’error i es pot tornar a provar', (
      tester,
    ) async {
      final api = _FakeGifApi()..fail = true;
      await _pumpPicker(tester, api);
      expect(find.byKey(const ValueKey('gif-picker-error')), findsOneWidget);

      api.fail = false;
      await tester.tap(find.byKey(const ValueKey('gif-picker-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('gif-picker-item-t1')), findsOneWidget);
    });

    testWidgets('un error inesperat també mostra l’error', (tester) async {
      final api = _FakeGifApi()..throwOther = StateError('tls');
      await _pumpPicker(tester, api);
      expect(find.byKey(const ValueKey('gif-picker-error')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('un GIF sense descripció s’anuncia com a «GIF»', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final api = _FakeGifApi()
        ..trendingPage = const GifPage([
          Gif(id: 'x', previewUrl: _gifUrl, url: _gifUrl),
        ]);
      await _pumpPicker(tester, api);
      expect(find.bySemanticsLabel('GIF'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('sense resultats ho indica', (tester) async {
      final api = _FakeGifApi()..trendingPage = const GifPage([]);
      await _pumpPicker(tester, api);
      expect(find.byKey(const ValueKey('gif-picker-empty')), findsOneWidget);
    });
  });

  group('Xat de l’esdeveniment amb GIFs', () {
    testWidgets('sense API de GIFs no hi ha botó', (tester) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: EventChatScreen(
            eventId: 'e1',
            eventTitle: 'Jazz',
            api: MockEventChatApi(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('event-chat-gif')), findsNothing);
    });

    testWidgets('triar un GIF n’envia l’URL i es veu com a imatge', (
      tester,
    ) async {
      final chatApi = _RecordingChatApi();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: EventChatScreen(
            eventId: 'e1',
            eventTitle: 'Jazz',
            api: chatApi,
            gifApi: _FakeGifApi(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('event-chat-gif')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('gif-picker-item-t2')));
      await tester.pumpAndSettle();

      expect(chatApi.sent, [_url('t2', 'medium')]);
      expect(find.byType(GifPicker), findsNothing);
      final gifBubble = find.byType(EventChatGifBubble);
      expect(gifBubble, findsOneWidget);
      expect(tester.widget<EventChatGifBubble>(gifBubble).url, chatApi.sent[0]);
      // The URL is not shown as text.
      expect(find.text(chatApi.sent[0]), findsNothing);
    });

    testWidgets('tancar el selector no envia res', (tester) async {
      final chatApi = _RecordingChatApi();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: EventChatScreen(
            eventId: 'e1',
            eventTitle: 'Jazz',
            api: chatApi,
            gifApi: _FakeGifApi(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-chat-gif')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(chatApi.sent, isEmpty);
    });
  });

  group('EventChatMessageTile', () {
    Future<void> pumpTile(WidgetTester tester, String text) =>
        tester.pumpWidget(
          LocalizedTestApp(
            home: Scaffold(
              body: EventChatMessageTile(
                message: chatMessage('m1', text: text),
                isMine: false,
                sendState: EventChatSendState.failed,
              ),
            ),
          ),
        );

    testWidgets('un URL de KLIPY es pinta com a GIF', (tester) async {
      await pumpTile(tester, _gifUrl);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('event-chat-gif-m1')), findsOneWidget);
      expect(find.text(_gifUrl), findsNothing);
      // In tests the network fails: the GIF unavailable notice is shown.
      expect(find.text('GIF no disponible'), findsOneWidget);
    });

    testWidgets('un URL d’un altre domini es queda com a text', (tester) async {
      const other = 'https://example.com/a.gif';
      await pumpTile(tester, other);
      await tester.pumpAndSettle();
      expect(find.byType(EventChatGifBubble), findsNothing);
      expect(find.text(other), findsOneWidget);
    });
  });
}

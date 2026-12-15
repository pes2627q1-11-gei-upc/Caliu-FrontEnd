import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/data/share_links_api.dart';
import 'package:caliu/favorites_list.dart';
import 'package:caliu/l10n/app_localizations_ca.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/favorites_mocks.dart';
import 'support/localized_test_app.dart';

final _ca = AppLocalizationsCa();

const _concert = Event(id: 'evt-1', title: 'Concert al Parc');
const _fira = Event(id: 'evt-2', title: 'Fira del Llibre');
const _teatre = Event(id: 'evt-3', title: 'Teatre al Carrer');

class _MemorySession implements AuthSessionStore {
  _MemorySession(this.token);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

http.Response _created(List<String> ids) => http.Response(
  jsonEncode({
    'code': 'Ab3_d-Ef9Z',
    'url': 'https://caliu.example/s/Ab3_d-Ef9Z',
    'eventIds': ids,
    'createdAt': '2026-12-07T10:00:00.000Z',
  }),
  201,
);

/// Stores the requests and the shared texts of each test.
class _Harness {
  _Harness({
    List<Event> seed = const [_fira, _concert, _teatre],
    String? token = 'jwt',
    MockClientHandler? handler,
    this.shareFails = false,
  }) : session = _MemorySession(token),
       favorites = FavoritesController(
         MockFavoritesApi(
           session: _MemorySession('jwt'),
           seed: seed,
           latency: Duration.zero,
         ),
       ) {
    shareLinks = ShareLinksApi(
      client: MockClient((request) {
        requests.add(jsonDecode(request.body) as Map<String, dynamic>);
        if (handler != null) return handler(request);
        final ids = (requests.last['eventIds'] as List).cast<String>();
        return Future.value(_created(ids));
      }),
      baseUrl: 'https://api.test',
      session: session,
    );
  }

  final _MemorySession session;
  final FavoritesController favorites;
  late final ShareLinksApi shareLinks;
  final bool shareFails;
  final requests = <Map<String, dynamic>>[];
  final shared = <String>[];

  Future<void> shareText(String text, Rect origin) async {
    if (shareFails) throw Exception('sense full de compartir');
    shared.add(text);
  }

  Future<void> pump(WidgetTester tester, {WidgetBuilder? loginBuilder}) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: FavoritesList(
            favorites: favorites,
            now: DateTime(2026, 11, 18),
            shareLinks: shareLinks,
            shareText: shareText,
            loginBuilder: loginBuilder,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

Finder get _shareButton => find.byKey(const Key('favorites-share-selected'));

bool _enabled(WidgetTester tester) =>
    tester.widget<ButtonStyleButton>(_shareButton).onPressed != null;

Future<void> _select(WidgetTester tester, List<String> titles) async {
  await tester.tap(find.byKey(const Key('favorites-select')));
  await tester.pump();
  for (final title in titles) {
    await tester.tap(find.text(title));
    await tester.pump();
  }
}

void main() {
  group('Selecció múltiple als preferits (#345)', () {
    testWidgets('«Selecciona» mostra caselles i el recompte', (tester) async {
      final h = _Harness();
      await h.pump(tester);

      expect(find.byType(Checkbox), findsNothing);
      await tester.tap(find.byKey(const Key('favorites-select')));
      await tester.pump();

      expect(find.byType(Checkbox), findsNWidgets(3));
      expect(find.text(_ca.favoritesSelectedCount(0)), findsOneWidget);
      expect(_enabled(tester), isFalse);

      await tester.tap(find.text('Concert al Parc'));
      await tester.pump();
      expect(find.text(_ca.favoritesSelectedCount(1)), findsOneWidget);
      expect(_enabled(tester), isTrue);

      // Tapping it again unmarks it and does not open the detail.
      await tester.tap(find.text('Concert al Parc'));
      await tester.pumpAndSettle();
      expect(find.text(_ca.favoritesSelectedCount(0)), findsOneWidget);
      expect(find.byType(FavoritesList), findsOneWidget);
    });

    testWidgets('una pressió llarga entra en mode selecció amb la targeta', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);

      await tester.longPress(find.text('Fira del Llibre'));
      await tester.pump();

      expect(find.text(_ca.favoritesSelectedCount(1)), findsOneWidget);
      final boxes = tester.widgetList<Checkbox>(find.byType(Checkbox));
      expect(boxes.map((box) => box.value), [true, false, false]);
    });

    testWidgets('comparteix un sol enllaç amb els triats, en ordre de llista', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);

      await _select(tester, ['Teatre al Carrer', 'Fira del Llibre']);
      await tester.tap(_shareButton);
      await tester.pumpAndSettle();

      expect(h.requests, [
        {
          'eventIds': ['evt-2', 'evt-3'],
        },
      ]);
      expect(h.shared, [
        _ca.shareLinkText(2, 'https://caliu.example/s/Ab3_d-Ef9Z'),
      ]);
      // After sharing, the selection is closed.
      expect(find.byType(Checkbox), findsNothing);
      expect(find.byKey(const Key('favorites-select')), findsOneWidget);
    });

    testWidgets('«Selecciona-ho tot» i cancel·lar', (tester) async {
      final h = _Harness();
      await h.pump(tester);

      await _select(tester, []);
      await tester.tap(find.byKey(const Key('favorites-select-all')));
      await tester.pump();
      expect(find.text(_ca.favoritesSelectedCount(3)), findsOneWidget);

      await tester.tap(find.byKey(const Key('favorites-cancel-selection')));
      await tester.pump();
      expect(find.byType(Checkbox), findsNothing);
      expect(h.requests, isEmpty);
    });

    testWidgets('no deixa passar de 50 esdeveniments', (tester) async {
      final h = _Harness(
        seed: [
          for (var i = 0; i < 51; i++) Event(id: 'evt-$i', title: 'Acte $i'),
        ],
      );
      await h.pump(tester);

      await _select(tester, []);
      await tester.tap(find.byKey(const Key('favorites-select-all')));
      await tester.pump();

      expect(find.text(_ca.favoritesSelectedCount(50)), findsOneWidget);
      expect(find.text(_ca.favoritesSelectionLimit(50)), findsOneWidget);
    });

    testWidgets('mostra la càrrega i no envia dues vegades', (tester) async {
      final response = Completer<http.Response>();
      final h = _Harness(handler: (_) => response.future);
      await h.pump(tester);

      await _select(tester, ['Concert al Parc']);
      await tester.tap(_shareButton);
      await tester.pump();

      expect(
        find.descendant(
          of: _shareButton,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(_enabled(tester), isFalse);
      await tester.tap(_shareButton, warnIfMissed: false);
      await tester.pump();
      expect(h.requests, hasLength(1));

      response.complete(_created(['evt-1']));
      await tester.pumpAndSettle();
      expect(h.shared, hasLength(1));
    });

    final errors = {
      429: _ca.shareLinkRateLimited,
      404: _ca.shareLinkEventsNotFound,
      503: _ca.shareLinkUnavailable,
      400: _ca.shareLinkInvalidEvents,
      500: _ca.shareLinkError,
    };
    for (final MapEntry(key: status, value: message) in errors.entries) {
      testWidgets('error $status: avisa i conserva la selecció', (
        tester,
      ) async {
        final h = _Harness(
          handler: (_) async => http.Response('{"error":"x"}', status),
        );
        await h.pump(tester);

        await _select(tester, ['Concert al Parc']);
        await tester.tap(_shareButton);
        await tester.pumpAndSettle();

        expect(find.text(message), findsOneWidget);
        expect(h.shared, isEmpty);
        expect(find.text(_ca.favoritesSelectedCount(1)), findsOneWidget);
        expect(_enabled(tester), isTrue);
      });
    }

    testWidgets('sense connexió: avisa sense petar', (tester) async {
      final h = _Harness(
        handler: (_) async => throw http.ClientException('offline'),
      );
      await h.pump(tester);

      await _select(tester, ['Concert al Parc']);
      await tester.tap(_shareButton);
      await tester.pumpAndSettle();

      expect(find.text(_ca.shareLinkNetworkError), findsOneWidget);
    });

    testWidgets('si el full de compartir falla, avisa', (tester) async {
      final h = _Harness(shareFails: true);
      await h.pump(tester);

      await _select(tester, ['Concert al Parc']);
      await tester.tap(_shareButton);
      await tester.pumpAndSettle();

      expect(find.text(_ca.shareLinkError), findsOneWidget);
      expect(find.text(_ca.favoritesSelectedCount(1)), findsOneWidget);
    });

    testWidgets('avisa si el backend n’ha descartat algun', (tester) async {
      final h = _Harness(handler: (_) async => _created(['evt-2']));
      await h.pump(tester);

      await _select(tester, ['Fira del Llibre', 'Concert al Parc']);
      await tester.tap(_shareButton);
      await tester.pumpAndSettle();

      expect(h.shared, [
        _ca.shareLinkText(1, 'https://caliu.example/s/Ab3_d-Ef9Z'),
      ]);
      expect(find.text(_ca.shareLinkDropped(1)), findsOneWidget);
    });

    testWidgets('sense sessió demana iniciar-la; «Ara no» no comparteix', (
      tester,
    ) async {
      final h = _Harness(token: null);
      await h.pump(tester);

      await _select(tester, ['Concert al Parc']);
      await tester.tap(_shareButton);
      await tester.pumpAndSettle();

      expect(find.text(_ca.shareLinkLoginTitle), findsOneWidget);
      await tester.tap(find.text(_ca.favoritesNotNow));
      await tester.pumpAndSettle();

      expect(h.requests, isEmpty);
      expect(h.shared, isEmpty);
      expect(find.text(_ca.favoritesSelectedCount(1)), findsOneWidget);
    });

    testWidgets('sessió caducada: després del login ho torna a provar', (
      tester,
    ) async {
      var calls = 0;
      final h = _Harness(
        handler: (_) async => ++calls == 1
            ? http.Response('{"error":"x"}', 401)
            : _created(['evt-1']),
      );
      await h.pump(
        tester,
        loginBuilder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('fake-login'),
          ),
        ),
      );

      await _select(tester, ['Concert al Parc']);
      await tester.tap(_shareButton);
      await tester.pumpAndSettle();

      await tester.tap(find.text(_ca.favoritesLoginAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text('fake-login'));
      await tester.pumpAndSettle();

      expect(h.requests, hasLength(2));
      expect(h.shared, [
        _ca.shareLinkText(1, 'https://caliu.example/s/Ab3_d-Ef9Z'),
      ]);
    });

    testWidgets('en mode selecció no es pot lliscar per treure', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);

      await _select(tester, []);
      expect(find.byType(Dismissible), findsNothing);
      await tester.tap(find.byKey(const Key('favorites-cancel-selection')));
      await tester.pump();
      expect(find.byType(Dismissible), findsNWidgets(3));
    });
  });
}

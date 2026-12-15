import 'dart:async';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/going_api.dart';
import 'package:caliu/data/going_controller.dart';
import 'package:caliu/widgets/going_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';
import 'support/going_mocks.dart';

final _now = DateTime(2026, 12, 1, 12);

final _concert = Event(
  id: 'evt-1',
  title: 'Concert al Parc',
  startDate: DateTime(2026, 12, 5, 20),
);

class _MemorySession implements AuthSessionStore {
  _MemorySession();

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

/// API that keeps the request open until the test completes it, to see
/// the optimistic state and the rollback on error.
class _ManualGoingApi implements GoingApi {
  Completer<void>? pending;
  final List<bool> calls = [];
  List<Event> going = const [];
  Object? fetchError;

  @override
  Future<List<Event>> fetchGoing() async {
    if (fetchError case final error?) throw error;
    return going;
  }

  @override
  Future<void> setGoing(Event event, {required bool going}) {
    calls.add(going);
    return (pending = Completer<void>()).future;
  }
}

/// Fake login: "Entra" saves a token and returns `true`.
class _FakeLogin extends StatelessWidget {
  const _FakeLogin(this.session);

  final _MemorySession session;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TextButton(
        onPressed: () async {
          await session.saveToken('nou-token');
          if (context.mounted) Navigator.of(context).pop(true);
        },
        child: const Text('Entra'),
      ),
    );
  }
}

Widget _app(GoingButton button) => LocalizedTestApp(
  home: Scaffold(body: Center(child: button)),
);

void main() {
  group('GoingController', () {
    test('carrega, marca, desmarca i oblida', () async {
      final controller = GoingController(
        MockGoingApi(seed: [_concert], latency: Duration.zero),
      );

      await controller.load();
      expect(controller.isGoing('evt-1'), isTrue);

      expect(await controller.toggle(_concert), isFalse);
      expect(controller.isGoing('evt-1'), isFalse);

      await controller.toggle(_concert);
      controller.clear();
      expect(controller.events, isEmpty);
    });

    test('sense sessió la càrrega deixa la llista buida', () async {
      final session = _MemorySession();
      final controller = GoingController(
        MockGoingApi(
          session: session,
          seed: [_concert],
          latency: Duration.zero,
        ),
        session: session,
      );

      await controller.load();

      expect(controller.events, isEmpty);
      expect(await controller.hasSession(), isFalse);
    });

    test('cada compte té els seus plans (API simulada)', () async {
      final session = _MemorySession()..token = 'token-a';
      final api = MockGoingApi(session: session, latency: Duration.zero);
      final controller = GoingController(api, session: session);

      await controller.toggle(_concert);
      expect(controller.isGoing('evt-1'), isTrue);

      // A signs out and B signs in on the same phone.
      controller.clear();
      session.token = 'token-b';
      await controller.load();
      expect(controller.events, isEmpty);

      // A comes back: their plans are there.
      session.token = 'token-a';
      await controller.load();
      expect(controller.isGoing('evt-1'), isTrue);
    });

    test('si la càrrega falla per la xarxa conserva la llista', () async {
      final api = _ManualGoingApi()..going = [_concert];
      final controller = GoingController(api);
      await controller.load();
      expect(controller.isGoing('evt-1'), isTrue);

      api.fetchError = Exception('sense xarxa');
      await controller.load();

      expect(controller.isGoing('evt-1'), isTrue);
    });

    test(
      'una petició que falla després de tancar sessió no escriu res',
      () async {
        final api = _ManualGoingApi();
        final controller = GoingController(api);

        final toggle = controller.toggle(_concert);
        expect(controller.isGoing('evt-1'), isTrue);
        controller.clear();

        api.pending!.completeError(Exception('error'));
        await expectLater(toggle, throwsException);

        expect(controller.events, isEmpty);
        expect(controller.isPending('evt-1'), isFalse);
      },
    );

    test('els tocs repetits durant una petició s\'ignoren', () async {
      final api = _ManualGoingApi();
      final controller = GoingController(api);

      final first = controller.toggle(_concert);
      expect(await controller.toggle(_concert), isTrue);
      expect(api.calls, [true]);

      api.pending!.complete();
      expect(await first, isTrue);
    });

    test('avisa quan es confirma un «Hi aniré» nou (permís de push)', () async {
      final api = _ManualGoingApi();
      var marked = 0;
      final controller = GoingController(api, onMarkedGoing: () => marked++);

      final mark = controller.toggle(_concert);
      expect(marked, 0, reason: 'encara no l\'ha confirmat el servidor');
      api.pending!.complete();
      await mark;
      expect(marked, 1);

      // Unmarking or a failed request do not ask for it again.
      final unmark = controller.toggle(_concert);
      api.pending!.complete();
      await unmark;
      final failed = controller.toggle(_concert);
      api.pending!.completeError(Exception('error'));
      await expectLater(failed, throwsException);
      expect(marked, 1);
    });
  });

  group('GoingButton (tasca #242)', () {
    testWidgets('canvia a «Hi aniràs» a l\'instant i es pot desmarcar', (
      tester,
    ) async {
      final api = _ManualGoingApi();
      final controller = GoingController(api);
      await tester.pumpWidget(
        _app(GoingButton(event: _concert, controller: controller, now: _now)),
      );
      expect(find.text('Hi aniré'), findsOneWidget);

      await tester.tap(find.text('Hi aniré'));
      await tester.pump();

      // Optimistic: it changes before the server responds.
      expect(find.text('Hi aniràs'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
      api.pending!.complete();
      await tester.pumpAndSettle();
      expect(controller.isGoing('evt-1'), isTrue);

      await tester.tap(find.text('Hi aniràs'));
      await tester.pump();
      expect(find.text('Hi aniré'), findsOneWidget);
      api.pending!.complete();
      await tester.pumpAndSettle();
      expect(api.calls, [true, false]);
    });

    testWidgets('si la petició falla, torna enrere i ho explica', (
      tester,
    ) async {
      final api = _ManualGoingApi();
      final controller = GoingController(api);
      await tester.pumpWidget(
        _app(GoingButton(event: _concert, controller: controller, now: _now)),
      );

      await tester.tap(find.text('Hi aniré'));
      await tester.pump();
      expect(find.text('Hi aniràs'), findsOneWidget);

      api.pending!.completeError(
        const GoingApiException('Error del servidor', statusCode: 500),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hi aniré'), findsOneWidget);
      expect(find.text('Error del servidor'), findsOneWidget);
      expect(controller.isGoing('evt-1'), isFalse);
    });

    testWidgets('sense sessió demana login i després el marca', (tester) async {
      final session = _MemorySession();
      final controller = GoingController(
        MockGoingApi(session: session, latency: Duration.zero),
        session: session,
      );
      await tester.pumpWidget(
        _app(
          GoingButton(
            event: _concert,
            controller: controller,
            now: _now,
            loginBuilder: (_) => _FakeLogin(session),
          ),
        ),
      );

      await tester.tap(find.text('Hi aniré'));
      await tester.pumpAndSettle();
      expect(find.text('Hi aniràs?'), findsOneWidget);

      await tester.tap(find.text('Inicia sessió'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entra'));
      await tester.pumpAndSettle();

      expect(controller.isGoing('evt-1'), isTrue);
      expect(find.text('Hi aniràs'), findsOneWidget);
    });

    testWidgets('si no vol iniciar sessió no es marca res', (tester) async {
      final session = _MemorySession();
      final controller = GoingController(
        MockGoingApi(session: session, latency: Duration.zero),
        session: session,
      );
      await tester.pumpWidget(
        _app(
          GoingButton(
            event: _concert,
            controller: controller,
            now: _now,
            loginBuilder: (_) => _FakeLogin(session),
          ),
        ),
      );

      await tester.tap(find.text('Hi aniré'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ara no'));
      await tester.pumpAndSettle();

      expect(controller.isGoing('evt-1'), isFalse);
      expect(find.text('Hi aniré'), findsOneWidget);
    });

    testWidgets('no es mostra si l\'esdeveniment ja ha acabat', (tester) async {
      final past = Event(
        id: 'evt-past',
        title: 'Fira passada',
        startDate: DateTime(2026, 11, 20, 10),
        endDate: DateTime(2026, 11, 22, 20),
      );
      await tester.pumpWidget(
        _app(
          GoingButton(
            event: past,
            controller: GoingController(MockGoingApi(latency: Duration.zero)),
            now: _now,
          ),
        ),
      );

      expect(find.text('Hi aniré'), findsNothing);
    });

    testWidgets('un esdeveniment d\'avui sense hora encara es pot marcar', (
      tester,
    ) async {
      final today = Event(
        id: 'evt-today',
        title: 'Mercat d\'avui',
        startDate: DateTime(2026, 12, 1),
      );
      await tester.pumpWidget(
        _app(
          GoingButton(
            event: today,
            controller: GoingController(MockGoingApi(latency: Duration.zero)),
            now: _now,
          ),
        ),
      );

      expect(find.text('Hi aniré'), findsOneWidget);
    });
  });
}

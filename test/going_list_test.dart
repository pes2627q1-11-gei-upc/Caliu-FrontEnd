import 'dart:async';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/data/event_when.dart';
import 'package:caliu/data/going_api.dart';
import 'package:caliu/data/going_controller.dart';
import 'package:caliu/going_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';
import 'support/going_mocks.dart';

final _now = DateTime(2026, 12, 1, 12);

final _concert = Event(
  id: 'evt-concert',
  title: 'Concert al Parc',
  startDate: DateTime(2026, 12, 20, 20),
);

final _fira = Event(
  id: 'evt-fira',
  title: 'Fira de Santa Llúcia',
  startDate: DateTime(2026, 12, 3, 10),
  endDate: DateTime(2026, 12, 23, 20),
);

final _passat = Event(
  id: 'evt-passat',
  title: 'Mercat de novembre',
  startDate: DateTime(2026, 11, 20, 10),
  endDate: DateTime(2026, 11, 22, 20),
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

/// API that keeps `setGoing` open until the test completes it.
class _ManualGoingApi implements GoingApi {
  _ManualGoingApi(this.going);

  final List<Event> going;
  Completer<void>? pending;

  @override
  Future<List<Event>> fetchGoing() async => going;

  @override
  Future<void> setGoing(Event event, {required bool going}) =>
      (pending = Completer<void>()).future;
}

/// Counts how many times the plans are requested.
class _CountingGoingApi extends _ManualGoingApi {
  _CountingGoingApi(super.going);

  int fetches = 0;

  /// While it is not completed, the load stays in progress.
  final gate = Completer<void>();

  @override
  Future<List<Event>> fetchGoing() async {
    fetches++;
    await gate.future;
    return super.fetchGoing();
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

Future<void> _pump(
  WidgetTester tester,
  GoingController going, {
  WidgetBuilder? loginBuilder,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: Scaffold(
        body: GoingList(going: going, now: _now, loginBuilder: loginBuilder),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('eventHasEnded', () {
    test('compta la data de fi i, si no té hora, tot el dia', () {
      expect(eventHasEnded(_passat, _now), isTrue);
      expect(eventHasEnded(_fira, _now), isFalse);
      final avui = Event(
        id: 'a',
        title: 'Avui',
        startDate: DateTime(2026, 12, 1),
      );
      expect(eventHasEnded(avui, _now), isFalse);
      expect(eventHasEnded(avui, DateTime(2026, 12, 2)), isTrue);
      expect(
        eventHasEnded(const Event(id: 'x', title: 'Sense data'), _now),
        isFalse,
      );
    });
  });

  group('GoingList (tasca #243)', () {
    testWidgets('mostra els plans per data i amaga els que ja han acabat', (
      tester,
    ) async {
      final going = GoingController(
        MockGoingApi(seed: [_concert, _passat, _fira], latency: Duration.zero),
      );
      await _pump(tester, going);

      expect(find.text('Mercat de novembre'), findsNothing);
      final fira = tester.getTopLeft(find.text('Fira de Santa Llúcia'));
      final concert = tester.getTopLeft(find.text('Concert al Parc'));
      expect(fira.dy, lessThan(concert.dy));
    });

    testWidgets('sense plans explica com afegir-ne', (tester) async {
      final going = GoingController(MockGoingApi(latency: Duration.zero));
      await _pump(tester, going);

      expect(find.text('Encara no tens cap pla'), findsOneWidget);
    });

    testWidgets('sense sessió demana login i després carrega els plans', (
      tester,
    ) async {
      final session = _MemorySession();
      final going = GoingController(
        MockGoingApi(
          session: session,
          seed: [_concert],
          // The plans belong to the account that signs in with the fake login.
          seedToken: 'nou-token',
          latency: Duration.zero,
        ),
        session: session,
      );
      await _pump(tester, going, loginBuilder: (_) => _FakeLogin(session));

      expect(
        find.text('Inicia sessió per veure els teus plans'),
        findsOneWidget,
      );
      await tester.tap(find.text('Inicia sessió'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entra'));
      await tester.pumpAndSettle();

      expect(find.text('Concert al Parc'), findsOneWidget);
    });

    testWidgets('es pot desmarcar un pla i desfer-ho', (tester) async {
      final going = GoingController(
        MockGoingApi(seed: [_concert], latency: Duration.zero),
      );
      await _pump(tester, going);

      await tester.tap(find.byKey(const ValueKey('going-remove-evt-concert')));
      await tester.pumpAndSettle();
      expect(find.text('Concert al Parc'), findsNothing);
      expect(find.text('Ja no hi aniràs'), findsOneWidget);

      await tester.tap(find.text('Desfer'));
      await tester.pumpAndSettle();
      expect(find.text('Concert al Parc'), findsOneWidget);
      expect(going.isGoing('evt-concert'), isTrue);
    });

    testWidgets('desfer espera que acabi la petició de treure-ho', (
      tester,
    ) async {
      final api = _ManualGoingApi([_concert]);
      final going = GoingController(api);
      await _pump(tester, going);

      await tester.tap(find.byKey(const ValueKey('going-remove-evt-concert')));
      // Lets the SnackBar in without completing the request.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      await tester.tap(find.text('Desfer'));
      await tester.pump();
      // It has not finished removing it yet: it is not marked again.
      expect(going.isGoing('evt-concert'), isFalse);

      final removal = api.pending!;
      removal.complete();
      await tester.pump();
      api.pending!.complete();
      await tester.pumpAndSettle();

      expect(going.isGoing('evt-concert'), isTrue);
      expect(find.text('Concert al Parc'), findsOneWidget);
    });

    testWidgets('si falla en desmarcar, el pla torna i s\'explica', (
      tester,
    ) async {
      final api = _ManualGoingApi([_concert]);
      final going = GoingController(api);
      await _pump(tester, going);

      await tester.tap(find.byKey(const ValueKey('going-remove-evt-concert')));
      await tester.pump();
      expect(find.text('Concert al Parc'), findsNothing);

      api.pending!.completeError(
        const GoingApiException('Error del servidor', statusCode: 500),
      );
      await tester.pumpAndSettle();

      expect(find.text('Concert al Parc'), findsOneWidget);
      expect(find.text('Error del servidor'), findsOneWidget);
    });

    testWidgets('desfer després de canviar de pestanya no peta', (
      tester,
    ) async {
      final going = GoingController(
        MockGoingApi(seed: [_concert], latency: Duration.zero),
      );
      var showList = true;
      late StateSetter setOuter;
      await tester.pumpWidget(
        LocalizedTestApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              setOuter = setState;
              return Scaffold(
                body: showList
                    ? GoingList(going: going, now: _now)
                    : const Text('Una altra pestanya'),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('going-remove-evt-concert')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      // The list is unmounted but the SnackBar is still visible.
      setOuter(() => showList = false);
      await tester.pump();
      expect(find.text('Una altra pestanya'), findsOneWidget);

      await tester.tap(find.text('Desfer'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(going.isGoing('evt-concert'), isTrue);
    });

    testWidgets('si el login ja carrega els plans, la llista no repeteix', (
      tester,
    ) async {
      final api = _CountingGoingApi([_concert]);
      final going = GoingController(api);
      // Load launched by the login (UserDataSync) right before mounting it.
      final loading = going.load();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: GoingList(going: going, now: _now),
          ),
        ),
      );
      await tester.pump();
      api.gate.complete();
      await loading;
      await tester.pumpAndSettle();

      expect(api.fetches, 1);
      expect(find.text('Concert al Parc'), findsOneWidget);
    });
  });

  group('GoingController amb peticions creuades', () {
    test('una càrrega que acaba durant un toc no el desfà', () async {
      final api = _ManualGoingApi([]);
      final going = GoingController(api);

      final toggle = going.toggle(_concert);
      expect(going.isGoing('evt-concert'), isTrue);
      // The response does not include yet the plan that has just been marked.
      await going.load();
      expect(going.isGoing('evt-concert'), isTrue);

      api.pending!.complete();
      await toggle;
      expect(going.isGoing('evt-concert'), isTrue);
    });
  });
}

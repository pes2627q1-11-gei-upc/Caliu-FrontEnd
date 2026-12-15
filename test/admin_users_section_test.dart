import 'dart:async';

import 'package:caliu/admin/admin_scope.dart';
import 'package:caliu/admin/admin_users_section.dart';
import 'package:caliu/data/admin_api.dart';
import 'package:caliu/data/auth_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/admin_fakes.dart';
import 'support/localized_test_app.dart';

Future<void> _pump(
  WidgetTester tester,
  FakeAdminApi api, {
  VoidCallback? onAccessLost,
}) async {
  tester.view.physicalSize = const Size(1000, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    LocalizedTestApp(
      home: AdminScope(
        admin: AuthenticatedProfile.fromJson(profileJson()),
        onAccessLost: onAccessLost ?? () {},
        child: Scaffold(
          body: AdminUsersSection(api: api, searchDebounce: Duration.zero),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _list = find.descendant(
  of: find.byType(ListView),
  matching: find.byType(Scrollable),
);

Future<void> _openActions(WidgetTester tester, String id) async {
  await tester.tap(find.byKey(ValueKey('admin-user-actions-$id')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('llista els usuaris amb el seu estat', (tester) async {
    final api = FakeAdminApi(
      users: [
        adminUser('laia'),
        adminUser('pau', blocked: true, reason: 'Spam al xat'),
        adminUser('anna', isAdmin: true),
      ],
    );
    await _pump(tester, api);

    expect(find.text('@laia'), findsOneWidget);
    expect(find.text('laia@caliu.cat'), findsOneWidget);
    expect(find.text('Actiu'), findsNWidgets(2));
    expect(find.text('Bloquejat'), findsOneWidget);
    expect(find.text('Motiu: Spam al xat'), findsOneWidget);
    expect(find.text('Administrador'), findsOneWidget);
    expect(find.text('Resultats: 3'), findsOneWidget);
  });

  testWidgets('cerca per nom o correu i filtra per estat', (tester) async {
    final api = FakeAdminApi(
      users: [adminUser('laia'), adminUser('pau', blocked: true)],
    );
    await _pump(tester, api);

    await tester.enterText(find.byKey(const Key('admin-users-search')), 'pau');
    await tester.pumpAndSettle();
    expect(find.text('@laia'), findsNothing);
    expect(find.text('@pau'), findsOneWidget);
    expect(api.calls.last, 'users q=pau status=null page=1');

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Actius'));
    await tester.pumpAndSettle();
    expect(api.calls.last, 'users q= status=active page=1');
    expect(find.text('@laia'), findsOneWidget);
    expect(find.text('@pau'), findsNothing);

    await tester.enterText(find.byKey(const Key('admin-users-search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('admin-users-empty')), findsOneWidget);
  });

  testWidgets('carrega més pàgines', (tester) async {
    final api = FakeAdminApi(
      users: [for (var i = 0; i < adminPageSize + 3; i++) adminUser('u$i')],
    );
    await _pump(tester, api);

    await tester.scrollUntilVisible(
      find.byKey(const Key('admin-users-more')),
      300,
      scrollable: _list,
    );
    await tester.tap(find.byKey(const Key('admin-users-more')));
    await tester.pumpAndSettle();

    expect(api.calls.last, 'users q= status=null page=2');
    expect(find.byKey(const Key('admin-users-more')), findsNothing);
    await tester.scrollUntilVisible(find.text('@u22'), 300, scrollable: _list);
    expect(find.text('@u22'), findsOneWidget);
  });

  testWidgets('bloquejar demana confirmació i motiu', (tester) async {
    final api = FakeAdminApi(users: [adminUser('laia')]);
    await _pump(tester, api);

    await _openActions(tester, 'id-laia');
    await tester.tap(find.text('Bloqueja'));
    await tester.pumpAndSettle();
    expect(find.text('Vols bloquejar @laia?'), findsOneWidget);

    // Without a reason it cannot be confirmed.
    await tester.tap(find.byKey(const Key('admin-dialog-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Aquest camp és obligatori.'), findsOneWidget);
    expect(api.calls.where((c) => c.startsWith('block')), isEmpty);

    // Cancelling does not block.
    await tester.tap(find.text('Cancel·la'));
    await tester.pumpAndSettle();
    expect(api.calls.where((c) => c.startsWith('block')), isEmpty);

    await _openActions(tester, 'id-laia');
    await tester.tap(find.text('Bloqueja'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('admin-dialog-text')), 'Spam');
    await tester.tap(find.byKey(const Key('admin-dialog-confirm')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('block id-laia Spam'));
    expect(find.text('Bloquejat'), findsOneWidget);
    expect(find.text('S\'ha bloquejat @laia.'), findsOneWidget);
  });

  testWidgets('desbloqueja i envia avisos', (tester) async {
    final api = FakeAdminApi(users: [adminUser('pau', blocked: true)]);
    await _pump(tester, api);

    await _openActions(tester, 'id-pau');
    await tester.tap(find.text('Desbloqueja'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('admin-dialog-text')), 'Ok');
    await tester.tap(find.byKey(const Key('admin-dialog-confirm')));
    await tester.pumpAndSettle();
    expect(api.calls, contains('unblock id-pau Ok'));
    expect(find.text('Bloquejat'), findsNothing);

    await _openActions(tester, 'id-pau');
    await tester.tap(find.text('Envia un avís'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('admin-dialog-text')),
      'Respecta les normes',
    );
    await tester.tap(find.byKey(const Key('admin-dialog-confirm')));
    await tester.pumpAndSettle();
    expect(api.calls.last, 'warn id-pau Respecta les normes');
    expect(find.text('S\'ha enviat l\'avís a @pau.'), findsOneWidget);
  });

  testWidgets('un administrador no es pot bloquejar', (tester) async {
    final api = FakeAdminApi(users: [adminUser('anna', isAdmin: true)]);
    await _pump(tester, api);

    await _openActions(tester, 'id-anna');
    expect(find.text('Envia un avís'), findsOneWidget);
    expect(find.text('Bloqueja'), findsNothing);
  });

  testWidgets('si un altre admin ja l’ha bloquejat, s’actualitza', (
    tester,
  ) async {
    final api = FakeAdminApi(users: [adminUser('laia')]);
    await _pump(tester, api);

    // Another administrator has already blocked them.
    api.users = [adminUser('laia', blocked: true)];
    api.nextError = const AdminApiException(
      statusCode: 409,
      code: 'USER_ALREADY_BLOCKED',
    );
    await _openActions(tester, 'id-laia');
    await tester.tap(find.text('Bloqueja'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('admin-dialog-text')), 'Spam');
    await tester.tap(find.byKey(const Key('admin-dialog-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Aquest usuari ja estava bloquejat.'), findsOneWidget);
    expect(find.text('Bloquejat'), findsOneWidget);
  });

  testWidgets('un error de càrrega es pot tornar a provar', (tester) async {
    final api = FakeAdminApi(users: [adminUser('laia')])
      ..nextError = const AdminApiException(statusCode: 500);
    await _pump(tester, api);

    expect(find.byKey(const Key('admin-users-error')), findsOneWidget);
    await tester.tap(find.text('Torna-ho a provar'));
    await tester.pumpAndSettle();
    expect(find.text('@laia'), findsOneWidget);
  });

  testWidgets('un 403 avisa que s’ha perdut l’accés', (tester) async {
    var lost = 0;
    final api = FakeAdminApi()
      ..nextError = const AdminApiException(statusCode: 403);
    await _pump(tester, api, onAccessLost: () => lost++);

    expect(lost, 1);
  });

  Future<void> moderate(
    WidgetTester tester,
    String id,
    String action, {
    bool settle = true,
  }) async {
    await _openActions(tester, id);
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('admin-dialog-text')), 'Motiu');
    await tester.tap(find.byKey(const Key('admin-dialog-confirm')));
    // With a pending request, the loading indicator never stops.
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  testWidgets('bloquejar amb «Actius» el treu del filtre i del recompte', (
    tester,
  ) async {
    final api = FakeAdminApi(users: [adminUser('laia'), adminUser('pau')]);
    await _pump(tester, api);
    await tester.tap(find.text('Actius'));
    await tester.pumpAndSettle();
    expect(find.text('Resultats: 2'), findsOneWidget);

    await moderate(tester, 'id-laia', 'Bloqueja');

    expect(api.calls.last, 'users q= status=active page=1');
    expect(find.text('@laia'), findsNothing);
    expect(find.text('@pau'), findsOneWidget);
    expect(find.text('Resultats: 1'), findsOneWidget);
  });

  testWidgets('desbloquejar amb «Bloquejats» el treu del filtre', (
    tester,
  ) async {
    final api = FakeAdminApi(
      users: [
        adminUser('laia', blocked: true),
        adminUser('pau', blocked: true),
      ],
    );
    await _pump(tester, api);
    await tester.tap(find.text('Bloquejats'));
    await tester.pumpAndSettle();

    await moderate(tester, 'id-pau', 'Desbloqueja');

    expect(find.text('@pau'), findsNothing);
    expect(find.text('Resultats: 1'), findsOneWidget);
  });

  testWidgets('un 409 recarrega la consulta amb l’estat real', (tester) async {
    final api = FakeAdminApi(users: [adminUser('laia'), adminUser('pau')]);
    await _pump(tester, api);
    await tester.tap(find.text('Actius'));
    await tester.pumpAndSettle();

    // Another administrator has already blocked them.
    api.users = [adminUser('laia', blocked: true), adminUser('pau')];
    api.nextError = const AdminApiException(
      statusCode: 409,
      code: 'USER_ALREADY_BLOCKED',
    );
    await moderate(tester, 'id-laia', 'Bloqueja');

    expect(find.text('Aquest usuari ja estava bloquejat.'), findsOneWidget);
    expect(find.text('@laia'), findsNothing);
    expect(find.text('Resultats: 1'), findsOneWidget);
  });

  testWidgets('una resposta que arriba després de sortir del panell s’ignora', (
    tester,
  ) async {
    final api = FakeAdminApi(users: [adminUser('laia')])
      ..hold = Completer<void>();
    await _pump(tester, api);

    await moderate(tester, 'id-laia', 'Bloqueja', settle: false);
    expect(api.calls.last, 'block id-laia Motiu');

    // Leaving the panel while the request is still pending.
    await tester.pumpWidget(const LocalizedTestApp(home: SizedBox()));
    api.hold!.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(api.calls.where((c) => c.startsWith('users')), hasLength(1));
  });

  testWidgets('un error en resposta tardana tampoc fa res', (tester) async {
    final api = FakeAdminApi(users: [adminUser('laia')])
      ..hold = Completer<void>();
    await _pump(tester, api);

    await moderate(tester, 'id-laia', 'Bloqueja', settle: false);
    api.nextError = const AdminApiException(statusCode: 500);
    await tester.pumpWidget(const LocalizedTestApp(home: SizedBox()));
    api.hold!.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

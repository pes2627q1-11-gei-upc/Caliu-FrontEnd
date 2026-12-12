import 'package:caliu/admin/admin_history_section.dart';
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
  Widget child, {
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
        child: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mostra qui ha fet cada acció, a qui, quan i per què', (
    tester,
  ) async {
    final api = FakeAdminApi(
      actions: [
        moderationAction('m1', ModerationActionType.block, reason: 'Spam'),
        moderationAction('m2', ModerationActionType.unblock),
        moderationAction(
          'm3',
          ModerationActionType.warning,
          user: 'esborrat',
          username: null,
          reason: 'Compte amb el llenguatge',
        ),
      ],
    );
    await _pump(tester, AdminHistorySection(api: api));

    expect(find.text('@anna_admin ha bloquejat @laia'), findsOneWidget);
    expect(find.text('Spam'), findsOneWidget);
    expect(find.text('@anna_admin ha desbloquejat @laia'), findsOneWidget);
    expect(
      find.text('@anna_admin ha enviat un avís a un compte eliminat'),
      findsOneWidget,
    );
    expect(find.textContaining('9 de des'), findsWidgets);
  });

  testWidgets('filtra per tipus d’acció', (tester) async {
    final api = FakeAdminApi(
      actions: [
        moderationAction('m1', ModerationActionType.block),
        moderationAction('m2', ModerationActionType.warning),
      ],
    );
    await _pump(tester, AdminHistorySection(api: api));

    await tester.tap(find.text('Avisos'));
    await tester.pumpAndSettle();

    expect(api.calls.last, 'history user=null type=warning page=1');
    expect(find.byKey(const ValueKey('admin-history-m1')), findsNothing);
    expect(find.byKey(const ValueKey('admin-history-m2')), findsOneWidget);

    await tester.tap(find.text('Desbloquejos'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('admin-history-empty')), findsOneWidget);
  });

  testWidgets('carrega més pàgines', (tester) async {
    final api = FakeAdminApi(
      actions: [
        for (var i = 0; i < adminPageSize + 1; i++)
          moderationAction('m$i', ModerationActionType.block),
      ],
    );
    await _pump(tester, AdminHistorySection(api: api));

    final list = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('admin-history-more')),
      300,
      scrollable: list,
    );
    await tester.tap(find.byKey(const Key('admin-history-more')));
    await tester.pumpAndSettle();

    expect(api.calls.last, 'history user=null type=null page=2');
    expect(find.byKey(const Key('admin-history-more')), findsNothing);
  });

  testWidgets('un error es pot tornar a provar', (tester) async {
    final api = FakeAdminApi(
      actions: [moderationAction('m1', ModerationActionType.block)],
    )..nextError = const AdminApiException();
    await _pump(tester, AdminHistorySection(api: api));

    expect(find.byKey(const Key('admin-history-error')), findsOneWidget);
    await tester.tap(find.text('Torna-ho a provar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin-history-m1')), findsOneWidget);
  });

  testWidgets('des del llistat s’obre l’historial d’un usuari', (tester) async {
    final api = FakeAdminApi(
      users: [adminUser('laia'), adminUser('pau')],
      actions: [
        moderationAction('m1', ModerationActionType.block),
        moderationAction('m2', ModerationActionType.warning, user: 'pau'),
      ],
    );
    await _pump(
      tester,
      AdminUsersSection(api: api, searchDebounce: Duration.zero),
    );

    await tester.tap(find.byKey(const ValueKey('admin-user-actions-id-laia')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial de moderació'));
    await tester.pumpAndSettle();

    expect(find.text('Historial de @laia'), findsOneWidget);
    expect(api.calls.last, 'history user=id-laia type=null page=1');
    expect(find.byKey(const ValueKey('admin-history-m1')), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-history-m2')), findsNothing);
  });

  testWidgets('si es perd l’accés a la fitxa, es tanca', (tester) async {
    var lost = 0;
    final api = FakeAdminApi(users: [adminUser('laia')]);
    await _pump(
      tester,
      AdminUsersSection(api: api, searchDebounce: Duration.zero),
      onAccessLost: () => lost++,
    );

    api.nextError = const AdminApiException(statusCode: 401);
    await tester.tap(find.byKey(const ValueKey('admin-user-actions-id-laia')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial de moderació'));
    await tester.pumpAndSettle();

    expect(lost, 1);
    expect(find.text('Historial de @laia'), findsNothing);
  });
}

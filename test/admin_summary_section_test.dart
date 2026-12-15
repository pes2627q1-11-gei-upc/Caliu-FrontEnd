import 'package:caliu/admin/admin_panel_screen.dart';
import 'package:caliu/admin/admin_scope.dart';
import 'package:caliu/admin/admin_summary_section.dart';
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
        child: Scaffold(body: AdminSummarySection(api: api)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mostra usuaris, catàleg i una sincronització correcta', (
    tester,
  ) async {
    final api = FakeAdminApi()
      ..stats = AdminStats(
        users: 1234,
        admins: 3,
        blockedUsers: 7,
        catalogEvents: 5821,
        archivedEvents: 140,
        lastSync: AdminSyncState(
          status: 'success',
          at: DateTime(2026, 12, 12, 6, 5),
          read: 5900,
          inserted: 25,
          updated: 310,
          errors: 0,
        ),
        generatedAt: DateTime(2026, 12, 12, 12, 30),
      );
    await _pump(tester, api);

    expect(find.text('1.234'), findsOneWidget);
    expect(find.text('3 administradors · 7 bloquejats'), findsOneWidget);
    expect(find.text('5.821'), findsOneWidget);
    expect(find.text('140 arxivats'), findsOneWidget);
    expect(find.text('Correcta'), findsOneWidget);
    expect(find.textContaining('12 de des'), findsOneWidget);
    expect(
      find.text('5.900 llegits · 25 nous · 310 actualitzats · 0 errors'),
      findsOneWidget,
    );
  });

  testWidgets('una sincronització fallida mostra l’error i el reintent', (
    tester,
  ) async {
    final api = FakeAdminApi()
      ..stats = AdminStats(
        users: 1,
        admins: 1,
        blockedUsers: 0,
        catalogEvents: 10,
        archivedEvents: 0,
        lastSync: AdminSyncState(
          status: 'retry_scheduled',
          at: DateTime(2026, 12, 12, 6),
          nextRetryAt: DateTime(2026, 12, 12, 7),
          error: 'Timeout de l’API',
        ),
      );
    await _pump(tester, api);

    expect(find.text('Pendent de reintent'), findsOneWidget);
    expect(find.textContaining('Proper intent:'), findsOneWidget);
    expect(find.text('Timeout de l’API'), findsOneWidget);
  });

  testWidgets('sense cap sincronització ho indica', (tester) async {
    await _pump(tester, FakeAdminApi());

    expect(
      find.text('Encara no s\'ha fet cap sincronització.'),
      findsOneWidget,
    );
  });

  testWidgets('es pot actualitzar i reintentar després d’un error', (
    tester,
  ) async {
    final api = FakeAdminApi()..nextError = const AdminApiException();
    await _pump(tester, api);

    expect(find.byKey(const Key('admin-summary-error')), findsOneWidget);
    await tester.tap(find.text('Torna-ho a provar'));
    await tester.pumpAndSettle();
    expect(find.text('1.234'), findsOneWidget);

    await tester.tap(find.byKey(const Key('admin-summary-refresh')));
    await tester.pumpAndSettle();
    expect(api.calls, ['stats', 'stats', 'stats']);
  });

  testWidgets('un 403 avisa que s’ha perdut l’accés', (tester) async {
    var lost = 0;
    final api = FakeAdminApi()
      ..nextError = const AdminApiException(statusCode: 403);
    await _pump(tester, api, onAccessLost: () => lost++);
    expect(lost, 1);
  });

  testWidgets('el panell obre el resum per defecte', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = FakeAdminApi();
    await tester.pumpWidget(
      LocalizedTestApp(
        home: AdminPanelScreen(
          sectionBuilder: (context, section) => section == AdminSection.summary
              ? AdminSummarySection(api: api)
              : const SizedBox(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Estat del sistema'), findsOneWidget);
  });
}

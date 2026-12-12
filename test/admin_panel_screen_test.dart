import 'package:caliu/admin/admin_panel_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

Future<List<AdminSection>> _pump(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final built = <AdminSection>[];
  await tester.pumpWidget(
    LocalizedTestApp(
      home: AdminPanelScreen(
        sectionBuilder: (context, section) {
          built.add(section);
          return Text('secció ${section.name}');
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return built;
}

void main() {
  testWidgets('al navegador fa servir el menú lateral', (tester) async {
    await _pump(tester, const Size(1280, 800));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Panell d\'administració'), findsOneWidget);
  });

  testWidgets('al mòbil fa servir la barra inferior', (tester) async {
    await _pump(tester, const Size(400, 800));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('cada secció es construeix en obrir-la i es conserva', (
    tester,
  ) async {
    final built = await _pump(tester, const Size(400, 800));
    expect(built.toSet(), {AdminSection.summary});
    expect(find.text('secció summary'), findsOneWidget);

    await tester.tap(find.text('Usuaris'));
    await tester.pumpAndSettle();
    expect(find.text('secció users'), findsOneWidget);

    await tester.tap(find.text('Resum'));
    await tester.pumpAndSettle();
    expect(built.toSet(), {AdminSection.summary, AdminSection.users});
    expect(find.text('secció history', skipOffstage: false), findsNothing);
  });

  testWidgets('les seccions sense contingut ho indiquen', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LocalizedTestApp(home: AdminPanelScreen()));
    await tester.pumpAndSettle();

    expect(
      find.text('Aquesta secció encara no està disponible.'),
      findsOneWidget,
    );
  });
}

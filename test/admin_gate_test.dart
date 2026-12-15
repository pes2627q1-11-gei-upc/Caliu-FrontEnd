import 'package:caliu/admin/admin_gate.dart';
import 'package:caliu/admin/admin_panel_screen.dart';
import 'package:caliu/admin/admin_scope.dart';
import 'package:caliu/data/auth_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'support/admin_fakes.dart';
import 'support/localized_test_app.dart';

Future<void> _pump(
  WidgetTester tester, {
  required AdminMemorySession session,
  required http.Response Function() me,
  List<String>? calls,
  WidgetBuilder? panelBuilder,
  WidgetBuilder? loginBuilder,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: AdminGate(
        authSession: session,
        authApi: fakeAuthApi(me, calls: calls),
        panelBuilder: panelBuilder ?? (_) => const Text('panell'),
        loginBuilder: loginBuilder,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('el perfil llegeix el rol i només «admin» dona accés', () {
    final admin = AuthenticatedProfile.fromJson(profileJson());
    final user = AuthenticatedProfile.fromJson(profileJson(role: 'user'));
    final legacy = AuthenticatedProfile.fromJson(profileJson()..remove('role'));
    final other = AuthenticatedProfile.fromJson(
      profileJson()..['role'] = 'superadmin',
    );

    expect(admin.isAdmin, isTrue);
    expect(user.isAdmin, isFalse);
    expect(legacy.role, 'user');
    expect(other.isAdmin, isFalse);
    expect(
      () => AuthenticatedProfile.fromJson(profileJson()..['role'] = 3),
      throwsA(isA<AuthApiException>()),
    );
  });

  testWidgets('un administrador veu el panell', (tester) async {
    late AdminScope scope;
    await _pump(
      tester,
      session: AdminMemorySession(),
      me: () => jsonResponse(profileJson()),
      panelBuilder: (context) {
        scope = AdminScope.maybeOf(context)!;
        return const Text('panell');
      },
    );

    expect(find.text('panell'), findsOneWidget);
    expect(scope.admin.username, 'anna_admin');
    // The gate is the initial screen (web): the session can be closed there.
    expect(scope.onSignOut, isNotNull);
  });

  testWidgets('un usuari normal no hi pot entrar', (tester) async {
    await _pump(
      tester,
      session: AdminMemorySession(),
      me: () => jsonResponse(profileJson(role: 'user')),
    );

    expect(find.text('panell'), findsNothing);
    expect(find.byKey(const Key('admin-gate-forbidden')), findsOneWidget);
    expect(find.text('Accés restringit'), findsOneWidget);
  });

  testWidgets('sense sessió demana iniciar-la i després hi entra', (
    tester,
  ) async {
    final session = AdminMemorySession(null);
    await _pump(
      tester,
      session: session,
      me: () => jsonResponse(profileJson()),
      loginBuilder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async {
            await session.saveToken('jwt-nou');
            if (context.mounted) Navigator.of(context).pop(true);
          },
          child: const Text('entra'),
        ),
      ),
    );

    expect(find.byKey(const Key('admin-gate-signed-out')), findsOneWidget);
    await tester.tap(find.byKey(const Key('admin-sign-in')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('entra'));
    await tester.pumpAndSettle();

    expect(find.text('panell'), findsOneWidget);
  });

  testWidgets('una sessió caducada (401) s’esborra', (tester) async {
    final session = AdminMemorySession();
    await _pump(
      tester,
      session: session,
      me: () => jsonResponse({'error': 'Sessió no vàlida'}, 401),
    );

    expect(session.token, isNull);
    expect(find.byKey(const Key('admin-gate-signed-out')), findsOneWidget);
  });

  testWidgets('un error de xarxa es pot tornar a provar', (tester) async {
    var fail = true;
    await _pump(
      tester,
      session: AdminMemorySession(),
      me: () => fail
          ? jsonResponse({'error': 'boom'}, 500)
          : jsonResponse(profileJson()),
    );

    expect(find.byKey(const Key('admin-gate-error')), findsOneWidget);
    fail = false;
    await tester.tap(find.byKey(const Key('admin-retry')));
    await tester.pumpAndSettle();
    expect(find.text('panell'), findsOneWidget);
  });

  testWidgets('si es perd l’accés es torna a comprovar el rol', (tester) async {
    var role = 'admin';
    late AdminScope scope;
    await _pump(
      tester,
      session: AdminMemorySession(),
      me: () => jsonResponse(profileJson(role: role)),
      panelBuilder: (context) {
        scope = AdminScope.maybeOf(context)!;
        return const Text('panell');
      },
    );

    role = 'user';
    scope.onAccessLost();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin-gate-forbidden')), findsOneWidget);
  });

  testWidgets('tancar la sessió avisa el backend i torna al login', (
    tester,
  ) async {
    final session = AdminMemorySession();
    final calls = <String>[];
    await _pump(
      tester,
      session: session,
      calls: calls,
      me: () => jsonResponse(profileJson()),
      panelBuilder: (_) =>
          AdminPanelScreen(sectionBuilder: (_, _) => const SizedBox()),
    );

    await tester.tap(find.byKey(const Key('admin-sign-out')));
    await tester.pumpAndSettle();

    expect(calls, contains('POST /auth/logout'));
    expect(session.token, isNull);
    expect(find.byKey(const Key('admin-gate-signed-out')), findsOneWidget);
  });

  testWidgets('un usuari normal pot canviar de compte', (tester) async {
    final session = AdminMemorySession();
    await _pump(
      tester,
      session: session,
      me: () => jsonResponse(profileJson(role: 'user')),
      loginBuilder: (_) => const Scaffold(body: Text('login')),
    );

    await tester.tap(find.byKey(const Key('admin-switch-account')));
    await tester.pumpAndSettle();

    expect(session.token, isNull);
    expect(find.text('login'), findsOneWidget);
  });

  testWidgets('si el rol continua sent admin, no torna a obrir el panell', (
    tester,
  ) async {
    late AdminScope scope;
    var built = 0;
    await _pump(
      tester,
      session: AdminMemorySession(),
      me: () => jsonResponse(profileJson()),
      panelBuilder: (context) {
        built++;
        scope = AdminScope.maybeOf(context)!;
        return const Text('panell');
      },
    );

    scope.onAccessLost();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin-gate-error')), findsOneWidget);
    await tester.tap(find.byKey(const Key('admin-retry')));
    await tester.pumpAndSettle();
    expect(find.text('panell'), findsOneWidget);
    expect(built, greaterThanOrEqualTo(2));
  });
}

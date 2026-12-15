import 'dart:ui' show Size;

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/profile_screen.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/localized_test_app.dart';

class _NoSession implements AuthSessionStore {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> saveToken(String value) async {}

  @override
  Future<void> clear() async {}
}

void main() {
  testWidgets('mostra l’estat del servidor quan !kReleaseMode és cert', (
    tester,
  ) async {
    expect(kReleaseMode, isFalse);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    var healthRequests = 0;
    final client = MockClient((_) async {
      healthRequests++;
      return http.Response('{"status":"ok","service":"test"}', 200);
    });
    addTearDown(client.close);
    final api = EventsApi(client: client, baseUrl: 'http://localhost:3000');

    await tester.pumpWidget(
      LocalizedTestApp(
        home: ProfileScreen(authSession: _NoSession(), eventsApi: api),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ProfileScreen)),
    );
    expect(find.text(l10n.profileServerTitle), findsOneWidget);
    expect(find.text(l10n.profileConnected), findsNWidgets(2));
    expect(healthRequests, 2);

    final retry = find.text(l10n.profileCheckAgain);
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(healthRequests, 4);
    expect(tester.takeException(), isNull);
  });
}

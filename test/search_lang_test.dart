import 'dart:convert';

import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/locale_controller.dart';
import 'package:caliu/data/search_radius.dart';
import 'package:caliu/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/localized_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('canviar LocaleController torna a cercar amb el nou lang', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final locales = LocaleController(preferences: prefs);
    await locales.setLocale(const Locale('es'));

    final eventUris = <Uri>[];
    final client = MockClient((request) async {
      final path = request.url.path;
      if (path == '/events/categories') {
        return http.Response(
          jsonEncode({'categories': <String>[]}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (path == '/events') {
        eventUris.add(request.url);
        return http.Response(
          jsonEncode({
            'items': <Map<String, dynamic>>[],
            'page': 1,
            'limit': 40,
            'total': 0,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('{}', 404);
    });
    final api = EventsApi(
      client: client,
      baseUrl: 'http://127.0.0.1:3000',
      languageCode: () => locales.locale?.languageCode ?? 'ca',
    );
    final radius = SearchRadius();

    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('es'),
        home: SearchScreen(api: api, radius: radius, localeController: locales),
      ),
    );
    await tester.pumpAndSettle();

    expect(eventUris, isNotEmpty);
    expect(eventUris.first.queryParameters['lang'], 'es');

    final before = eventUris.length;
    await locales.setLocale(const Locale('en'));
    await tester.pumpAndSettle();

    expect(eventUris.length, greaterThan(before));
    expect(eventUris.last.queryParameters['lang'], 'en');
    expect(
      eventUris.every(
        (uri) => ['ca', 'es', 'en'].contains(uri.queryParameters['lang']),
      ),
      isTrue,
    );

    radius.dispose();
    client.close();
  });
}

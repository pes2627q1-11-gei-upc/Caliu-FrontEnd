import 'dart:convert';

import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/locale_controller.dart';
import 'package:caliu/event_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/localized_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'canviar LocaleController torna a demanar el detall amb el nou lang',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final locales = LocaleController(preferences: prefs);
      await locales.setLocale(const Locale('ca'));

      final uris = <Uri>[];
      final client = MockClient((request) async {
        uris.add(request.url);
        return http.Response(
          jsonEncode({
            'id': 'evt-lang',
            'title': 'Títol ${request.url.queryParameters['lang']}',
            'description': 'Desc ${request.url.queryParameters['lang']}',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final api = EventsApi(
        client: client,
        baseUrl: 'http://127.0.0.1:3000',
        languageCode: () => locales.locale?.languageCode ?? 'ca',
      );

      await tester.pumpWidget(
        LocalizedTestApp(
          locale: const Locale('ca'),
          home: EventDetailScreen(
            eventId: 'evt-lang',
            api: api,
            localeController: locales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(uris, isNotEmpty);
      expect(uris.first.path, '/events/evt-lang');
      expect(uris.first.queryParameters['lang'], 'ca');
      expect(find.text('Títol ca'), findsOneWidget);

      await locales.setLocale(const Locale('en'));
      await tester.pumpAndSettle();

      expect(uris.length, greaterThanOrEqualTo(2));
      expect(uris.last.queryParameters['lang'], 'en');
      expect(find.text('Títol en'), findsOneWidget);
      expect(
        uris.every((uri) => !uri.queryParameters['lang']!.contains('-')),
        isTrue,
      );

      client.close();
    },
  );
}

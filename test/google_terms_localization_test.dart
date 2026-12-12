import 'dart:convert';

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/google_username_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

void main() {
  for (final (language, link, page) in [
    ('es', 'términos de uso', 'terminos-v1.0.html'),
    ('en', 'terms of use', 'terms-v1.0.html'),
  ]) {
    testWidgets('Google obre els termes en $language', (tester) async {
      final opened = <Uri>[];
      final api = AuthApi(
        baseUrl: 'https://api.example.test',
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/auth/terms');
          return http.Response(
            jsonEncode({
              'version': 'v1.0',
              'url': 'https://example.test/legal/termes-v1.0.html',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          home: GoogleUsernameScreen(
            idToken: 'test-only-token',
            authApi: api,
            openUrl: (url) async {
              opened.add(url);
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.textContaining(link));
      await tester.pumpAndSettle();
      await tester.tapOnText(find.textRange.ofSubstring(link));
      await tester.pumpAndSettle();
      expect(opened, [Uri.parse('https://example.test/legal/$page')]);
    });
  }
}

import 'package:caliu/data/auth_session.dart';
import 'package:http/http.dart' as http;

/// In-memory session for the chat tests.
class MemorySession implements AuthSessionStore {
  MemorySession([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

const eventJson = {
  'id': 'evt-1',
  'title': 'Concert al Parc',
  'categories': ['Música'],
  'venue': 'Parc de la Ciutadella',
  'municipality': 'Barcelona',
  'startDate': '2026-11-21T18:00:00.000Z',
};

/// When opening the chat the last conversation is recovered (`GET
/// /chat/sessions`, task #164). This wrapper answers it with an empty history
/// and passes the other requests to [handler], for the tests that only test
/// messages.
Future<http.Response> Function(http.Request) withoutHistory(
  Future<http.Response> Function(http.Request) handler,
) => (request) {
  if (request.method == 'GET' && request.url.path.endsWith('/chat/sessions')) {
    return Future.value(http.Response('{"items":[]}', 200));
  }
  return handler(request);
};

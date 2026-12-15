import 'package:caliu/l10n/message_code.dart';

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'chat_filters.dart';
import 'chat_message.dart';
import 'chat_plan.dart';
import 'event.dart';

class ChatApiException implements Exception {
  const ChatApiException(
    this.message, {
    this.statusCode,
    this.code,
    this.sessionLost = false,
  });

  final String message;
  final int? statusCode;

  /// Backend error code (`code`, backend task #143), e.g.
  /// `CHATBOT_TIMEOUT` or `EVENTS_UNAVAILABLE`. Null if it sends none.
  final String? code;

  /// Expired or invalid token: the user must sign in again.
  bool get isUnauthorized => statusCode == 401;

  /// The chat session no longer exists: a new one must be started.
  /// The backend indicates it with `SESSION_NOT_FOUND`; without a code, a 404
  /// only means that if a `sessionId` had been sent (otherwise, the chat route
  /// is missing).
  final bool sessionLost;
  bool get isSessionLost => sessionLost;

  @override
  String toString() => message;
}

/// Response of `POST /chat/messages`.
class ChatReply {
  const ChatReply({
    required this.sessionId,
    required this.reply,
    this.events = const [],
    this.filters,
    this.plan,
    this.isFallback = false,
  });

  /// May be null in an alternative answer of a new conversation: the
  /// backend does not create the session until the assistant really answers.
  final String? sessionId;
  final String reply;

  /// Alternative answer (`type: "fallback"`, backend task #142):
  /// the assistant could not answer and the backend sends a fixed text with
  /// some activities. The app offers to try again (task #144).
  final bool isFallback;

  /// Events mentioned by the answer (H.U #11, task #134).
  /// Optional field: if the backend does not send it, the list is empty.
  final List<Event> events;

  /// Filters the assistant interpreted from the message (task #138).
  /// Null if there are none or the backend does not send them.
  final ChatFilters? filters;

  /// Itinerary when the answer is of type `plan` (task #141).
  final ChatPlan? plan;
}

/// A conversation of the history (`GET /chat/sessions`, task #164).
class ChatSessionSummary {
  const ChatSessionSummary({required this.id, this.title, this.lastActivityAt});

  final String id;

  /// Beginning of the first message. Null if the session has no messages yet
  /// (e.g. a "Nova conversa" where nothing has been written yet).
  final String? title;

  /// Last saved message (or session creation), in local time.
  final DateTime? lastActivityAt;

  bool get isEmpty => title == null;

  static ChatSessionSummary? fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    final title = json['title'];
    final last = json['lastActivityAt'] ?? json['createdAt'];
    return ChatSessionSummary(
      id: id,
      title: title is String && title.trim().isNotEmpty ? title.trim() : null,
      lastActivityAt: last is String
          ? DateTime.tryParse(last)?.toLocal()
          : null,
    );
  }
}

/// Chatbot client (api-node, route protected with JWT).
class ChatApi {
  ChatApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? apiBaseUrl;

  /// Same limit the backend validates.
  static const maxMessageLength = 500;

  /// Gemini + a sleeping Render may take a while: more headroom than the rest
  /// of the API.
  static const timeout = Duration(seconds: 90);

  final http.Client _client;
  final String _baseUrl;

  /// [locale] is the app language (`ca`, `es` or `en`, task #147): the
  /// backend uses it when it cannot detect the message language.
  Future<ChatReply> sendMessage({
    required String token,
    required String message,
    String? sessionId,
    String? locale,
  }) async {
    final response = await _request(
      'POST',
      '/chat/messages',
      token: token,
      body: {'message': message, 'sessionId': ?sessionId, 'locale': ?locale},
    );
    if (response.statusCode != 200) {
      throw _failure(response, sessionId: sessionId);
    }

    final decoded = _decode(response.body);
    final reply = decoded is Map<String, dynamic> ? decoded['reply'] : null;
    final newSessionId = decoded is Map<String, dynamic>
        ? decoded['sessionId']
        : null;
    final isFallback =
        decoded is Map<String, dynamic> && decoded['type'] == 'fallback';
    final validSession =
        newSessionId is String || (isFallback && newSessionId == null);
    if (reply is! String || reply.trim().isEmpty || !validSession) {
      throw const ChatApiException(_unexpected);
    }
    final body = decoded as Map<String, dynamic>;
    return ChatReply(
      sessionId: newSessionId as String?,
      isFallback: isFallback,
      reply: reply.trim(),
      events: _parseEvents(body['events']),
      filters: ChatFilters.fromJson(body['filters']),
      plan: body['type'] == 'plan' ? ChatPlan.fromJson(body['plan']) : null,
    );
  }

  /// "Nova conversa" (`POST /chat/sessions`, task #162): creates an empty
  /// session and returns its id. Messages sent to it do not carry the
  /// context of previous conversations, which are kept in the history.
  Future<String> createSession({required String token}) async {
    final response = await _request(
      'POST',
      '/chat/sessions',
      token: token,
      body: const <String, Object>{},
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw _failure(response);
    }
    final decoded = _decode(response.body);
    final id = decoded is Map ? decoded['sessionId'] : null;
    if (id is! String || id.isEmpty) {
      throw const ChatApiException(_unexpected);
    }
    return id;
  }

  /// Conversation history (`GET /chat/sessions`, task #164), from most
  /// recent to oldest. Includes empty sessions.
  Future<List<ChatSessionSummary>> listSessions({required String token}) async {
    final response = await _request('GET', '/chat/sessions', token: token);
    if (response.statusCode != 200) throw _failure(response);
    final items = _items(response.body);
    return [for (final item in items) ?ChatSessionSummary.fromJson(item)];
  }

  /// Saved messages of a conversation (`GET /chat/sessions/{id}/messages`,
  /// task #164), in chronological order.
  ///
  /// Assistant answers may carry the same optional fields
  /// as `POST /chat/messages` (`type`, `events`, `filters` and `plan`), so
  /// the reopened conversation shows the cards and the itinerary (issue #385).
  /// If the backend does not send them, only the text is recovered.
  Future<List<ChatMessage>> fetchMessages({
    required String token,
    required String sessionId,
  }) async {
    final response = await _request(
      'GET',
      '/chat/sessions/${Uri.encodeComponent(sessionId)}/messages',
      token: token,
    );
    if (response.statusCode != 200) {
      throw _failure(response, sessionId: sessionId);
    }
    final messages = <ChatMessage>[];
    for (final item in _items(response.body)) {
      if (item is! Map<String, dynamic>) continue;
      final id = item['id'];
      final content = item['content'];
      final role = switch (item['role']) {
        'user' => ChatRole.user,
        'assistant' => ChatRole.assistant,
        _ => null,
      };
      if (id is! String || content is! String || role == null) continue;
      if (content.trim().isEmpty) continue;
      final isAssistant = role == ChatRole.assistant;
      messages.add(
        ChatMessage(
          id: 'h$id',
          role: role,
          text: content.trim(),
          events: isAssistant ? _parseEvents(item['events']) : const [],
          filters: isAssistant ? ChatFilters.fromJson(item['filters']) : null,
          plan: isAssistant && item['type'] == 'plan'
              ? ChatPlan.fromJson(item['plan'])
              : null,
        ),
      );
    }
    return messages;
  }

  /// `items` of a list response; if missing, the response is not valid.
  static List<dynamic> _items(String body) {
    final decoded = _decode(body);
    final items = decoded is Map ? decoded['items'] : null;
    if (items is! List) throw const ChatApiException(_unexpected);
    return items;
  }

  Future<http.Response> _request(
    String method,
    String path, {
    required String token,
    Map<String, Object?>? body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = {
      'Authorization': 'Bearer $token',
      if (body != null) 'Content-Type': 'application/json',
    };
    try {
      final request = method == 'GET'
          ? _client.get(uri, headers: headers)
          : _client.post(uri, headers: headers, body: jsonEncode(body));
      return await request.timeout(timeout);
    } on TimeoutException {
      throw const ChatApiException('i18n.chatRequestTimeout');
    } on Exception {
      throw const ChatApiException('i18n.chatConnectionError');
    }
  }

  /// Error of an incorrect response. [sessionId] is the session that had been
  /// sent: without a code, a 404 only means "lost session" if there was one.
  static ChatApiException _failure(
    http.Response response, {
    String? sessionId,
  }) {
    final error = _decode(response.body);
    final code = error is Map && error['code'] is String
        ? error['code'] as String
        : null;
    final sessionLost =
        code == 'SESSION_NOT_FOUND' ||
        (code == null && response.statusCode == 404 && sessionId != null);
    return ChatApiException(
      _errorMessage(response, code: code, hadSession: sessionId != null),
      statusCode: response.statusCode,
      code: code,
      sessionLost: sessionLost,
    );
  }

  static List<Event> _parseEvents(dynamic raw) {
    if (raw is! List) return const [];
    final events = <Event>[];
    for (final item in raw) {
      if (item is! Map<String, dynamic>) continue;
      try {
        final event = Event.fromJson(item);
        if (event.id.isNotEmpty) events.add(event);
      } catch (_) {
        // A malformed event must not break the whole response.
      }
    }
    return events;
  }

  static dynamic _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  static const _unexpected = 'i18n.chatUnexpectedResponse';

  static const _unavailable = 'i18n.chatUnavailable';

  static String _errorMessage(
    http.Response response, {
    required String? code,
    required bool hadSession,
  }) {
    final decoded = _decode(response.body);
    final serverMessage = decoded is Map && decoded['error'] is String
        ? decoded['error'] as String
        : null;
    // Chat error codes (backend OpenAPI, task #143).
    switch (code) {
      case 'CHATBOT_TIMEOUT':
        return 'i18n.chatResponseTimeout';
      case 'EVENTS_UNAVAILABLE':
        return 'i18n.chatEventsUnavailable';
      case 'CHATBOT_UNAVAILABLE':
      case 'CHATBOT_ERROR':
      case 'CHATBOT_INVALID_RESPONSE':
        return _unavailable;
      case 'SESSION_NOT_FOUND':
        return 'i18n.chatSessionMissing';
    }
    switch (response.statusCode) {
      case 400:
        return serverMessage ?? 'i18n.chatInvalidMessage';
      case 401:
        return 'i18n.chatApiSessionExpired';
      case 404:
        return hadSession
            ? 'i18n.chatSessionMissing'
            : 'i18n.chatRouteUnavailable';
      case 429:
        return serverMessage ?? 'i18n.chatRateLimited';
      case 502:
      case 503:
        return _unavailable;
      case 504:
        return 'i18n.chatResponseTimeout';
      default:
        return localMessageCode('chatHttpError', {
          'status': response.statusCode,
        });
    }
  }
}

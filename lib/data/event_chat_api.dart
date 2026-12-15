import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_session.dart';

/// Maximum length of an event chat message (backend #256).
const maxEventChatMessageLength = 1000;

/// Messages per history page (backend default, #257).
const eventChatPageSize = 30;

/// Example answers without a backend: `--dart-define=EVENT_CHAT_DEMO=true`.
const eventChatDemoMode = bool.fromEnvironment('EVENT_CHAT_DEMO');

/// Author of a message: only the public profile, never the email.
class EventChatSender {
  const EventChatSender({required this.id, this.username, this.avatarUrl});

  final String id;

  /// null if the author has deleted the account.
  final String? username;

  /// Profile photo URL, or null if there is none.
  final String? avatarUrl;

  static EventChatSender? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['id'];
    final username = json['username'];
    final avatarUrl = json['avatarUrl'];
    if (id is! String || id.isEmpty) return null;
    if (username != null && username is! String) return null;
    if (avatarUrl != null && avatarUrl is! String) return null;
    final url = (avatarUrl as String?)?.trim();
    return EventChatSender(
      id: id,
      username: username as String?,
      avatarUrl: url == null || url.isEmpty ? null : url,
    );
  }
}

/// Event chat message (`EventMessage` in the OpenAPI).
class EventChatMessage {
  const EventChatMessage({
    required this.id,
    required this.eventId,
    required this.sender,
    required this.text,
    required this.createdAt,
    this.deletedAt,
  });

  final String id;
  final String eventId;
  final EventChatSender sender;

  /// null if the author has deleted it (#266).
  final String? text;
  final DateTime createdAt;

  /// When the author deleted it, or null if it is not deleted.
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  /// Deleted copy: it is kept in its place, but without the text.
  EventChatMessage markDeleted(DateTime at) => EventChatMessage(
    id: id,
    eventId: eventId,
    sender: sender,
    text: null,
    createdAt: createdAt,
    deletedAt: deletedAt ?? at,
  );

  /// null if the JSON does not have the expected format.
  static EventChatMessage? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['id'];
    final eventId = json['eventId'];
    final sender = EventChatSender.fromJson(json['sender']);
    final text = json['text'];
    final createdAt = _date(json['createdAt']);
    final rawDeletedAt = json['deletedAt'];
    final deletedAt = _date(rawDeletedAt);
    if (id is! String || id.isEmpty || eventId is! String) return null;
    if (sender == null || createdAt == null) return null;
    if (rawDeletedAt != null && deletedAt == null) return null;
    if (deletedAt == null && text is! String) return null;
    return EventChatMessage(
      id: id,
      eventId: eventId,
      sender: sender,
      text: deletedAt == null ? text as String : null,
      createdAt: createdAt,
      deletedAt: deletedAt,
    );
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;
}

/// Chat room of an event (`EventChat`, #253).
class EventChatRoom {
  const EventChatRoom({
    required this.id,
    required this.eventId,
    required this.memberCount,
  });

  final String id;
  final String eventId;

  /// People who have marked «Hi aniré» or have checked in.
  final int memberCount;
}

/// History page, in chronological order (from oldest to newest).
class EventChatPage {
  const EventChatPage({required this.items, this.nextCursor});

  final List<EventChatMessage> items;

  /// Value of `before` to request the earlier ones; null if there are no more.
  final String? nextCursor;
}

enum EventChatFailure {
  /// There is no session or it has expired.
  unauthorized,

  /// Has not marked «Hi aniré» nor checked in (`NOT_A_MEMBER`).
  notMember,

  /// The event (or the message) does not exist.
  notFound,

  /// Empty text, too long or with control characters (`INVALID_TEXT`).
  invalidText,

  /// Too many messages in a short time (`RATE_LIMITED`).
  rateLimited,

  /// Deleting another person's message (`NOT_MESSAGE_OWNER`).
  notOwner,
  network,
  invalidResponse,
  unknown,
}

class EventChatException implements Exception {
  const EventChatException(this.failure);

  final EventChatFailure failure;

  bool get isUnauthorized => failure == EventChatFailure.unauthorized;

  /// Text code for the UI (see `localizeMessage`).
  String get message => switch (failure) {
    EventChatFailure.unauthorized => 'i18n.eventChatSessionRequired',
    EventChatFailure.notMember => 'i18n.eventChatNotMember',
    EventChatFailure.notFound => 'i18n.eventChatNotFound',
    EventChatFailure.invalidText => 'i18n.eventChatInvalidText',
    EventChatFailure.rateLimited => 'i18n.eventChatRateLimited',
    EventChatFailure.notOwner => 'i18n.eventChatNotOwner',
    EventChatFailure.network => 'i18n.eventChatNetworkError',
    EventChatFailure.invalidResponse => 'i18n.eventChatResponseError',
    EventChatFailure.unknown => 'i18n.eventChatError',
  };

  @override
  String toString() => 'EventChatException($failure)';
}

/// Event chat repository (H.U #63, #64 and #65, task #259).
///
/// Only room members (those who have marked «Hi aniré» or have checked
/// in) can enter, read and write. New messages from the
/// others arrive through the WebSocket (task #264).
abstract interface class EventChatApi {
  /// `GET /events/{id}/chat`: checks access and returns the room.
  Future<EventChatRoom> fetchRoom(String eventId);

  /// `GET /events/{id}/messages`: without [before], the most recent ones.
  Future<EventChatPage> fetchMessages(
    String eventId, {
    String? before,
    int limit = eventChatPageSize,
  });

  /// `POST /events/{id}/messages`: saves and broadcasts the message.
  Future<EventChatMessage> sendMessage(String eventId, String text);

  /// `DELETE /events/{id}/messages/{messageId}`: soft delete of an own message.
  Future<void> deleteMessage(String eventId, String messageId);

  /// Id of the signed-in user, to know which messages are theirs.
  Future<String?> currentUserId();
}

/// App instance: the backend one, or the mocked one with `EVENT_CHAT_DEMO`.
/// In demo mode it is always the same, so messages are kept when
/// leaving and re-entering the room.
EventChatApi createEventChatApi({AuthSessionStore? session}) =>
    eventChatDemoMode
    ? _demoApi ??= MockEventChatApi.demo(session: session ?? AuthSession())
    : HttpEventChatApi(session: session);

MockEventChatApi? _demoApi;

/// User id (`sub`) of a JWT, without validating its signature: it only
/// serves to paint which messages are own ones.
String? userIdFromToken(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return null;
  try {
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    final sub = payload is Map<String, dynamic> ? payload['sub'] : null;
    return sub is String && sub.isNotEmpty ? sub : null;
  } on FormatException {
    return null;
  }
}

class HttpEventChatApi implements EventChatApi {
  HttpEventChatApi({
    http.Client? client,
    String? baseUrl,
    AuthSessionStore? session,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? apiBaseUrl,
       _session = session ?? AuthSession();

  final http.Client _client;
  final String _baseUrl;
  final AuthSessionStore _session;
  final Duration timeout;

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse(_baseUrl);
    return base.replace(
      path: '${base.path}$path',
      queryParameters: query == null || query.isEmpty ? null : query,
    );
  }

  static String _segment(String value) => Uri.encodeComponent(value);

  Future<String> _token() async {
    String? token;
    try {
      token = await _session.readToken();
    } on Exception {
      throw const EventChatException(EventChatFailure.unauthorized);
    }
    if (token == null || token.isEmpty) {
      throw const EventChatException(EventChatFailure.unauthorized);
    }
    return token;
  }

  Future<http.Response> _send(String method, Uri uri, {Object? body}) async {
    final token = await _token();
    final request = http.Request(method, uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    try {
      final streamed = await _client.send(request).timeout(timeout);
      return await http.Response.fromStream(streamed).timeout(timeout);
    } on Exception {
      throw const EventChatException(EventChatFailure.network);
    }
  }

  static Map<String, dynamic> _json(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      return body is Map<String, dynamic> ? body : <String, dynamic>{};
    } on FormatException {
      // An HTTP error may arrive without JSON (e.g. a proxy).
      return <String, dynamic>{};
    }
  }

  static EventChatException _error(http.Response response) {
    final code = _json(response)['code'];
    final failure = switch ((response.statusCode, code)) {
      (401, _) => EventChatFailure.unauthorized,
      (403, 'NOT_MESSAGE_OWNER') => EventChatFailure.notOwner,
      (403, _) => EventChatFailure.notMember,
      (404, _) => EventChatFailure.notFound,
      (400, 'INVALID_TEXT') => EventChatFailure.invalidText,
      (429, _) => EventChatFailure.rateLimited,
      _ => EventChatFailure.unknown,
    };
    return EventChatException(failure);
  }

  void _checkEventId(String eventId) {
    if (eventId.isEmpty) {
      throw const EventChatException(EventChatFailure.notFound);
    }
  }

  @override
  Future<EventChatRoom> fetchRoom(String eventId) async {
    _checkEventId(eventId);
    final response = await _send(
      'GET',
      _uri('/events/${_segment(eventId)}/chat'),
    );
    if (response.statusCode != 200) throw _error(response);
    final data = _json(response);
    final id = data['id'];
    final count = data['memberCount'];
    if (id is! String || count is! int) {
      throw const EventChatException(EventChatFailure.invalidResponse);
    }
    return EventChatRoom(id: id, eventId: eventId, memberCount: count);
  }

  @override
  Future<EventChatPage> fetchMessages(
    String eventId, {
    String? before,
    int limit = eventChatPageSize,
  }) async {
    _checkEventId(eventId);
    final response = await _send(
      'GET',
      _uri('/events/${_segment(eventId)}/messages', {
        'limit': '$limit',
        if (before != null && before.isNotEmpty) 'before': before,
      }),
    );
    if (response.statusCode != 200) throw _error(response);
    final data = _json(response);
    final items = data['items'];
    final cursor = data['nextCursor'];
    if (items is! List || (cursor != null && cursor is! String)) {
      throw const EventChatException(EventChatFailure.invalidResponse);
    }
    final messages = <EventChatMessage>[];
    for (final item in items) {
      // A malformed message must not bring down the whole history.
      final message = EventChatMessage.fromJson(item);
      if (message != null) messages.add(message);
    }
    return EventChatPage(items: messages, nextCursor: cursor as String?);
  }

  @override
  Future<EventChatMessage> sendMessage(String eventId, String text) async {
    _checkEventId(eventId);
    final clean = text.trim();
    if (clean.isEmpty || clean.runes.length > maxEventChatMessageLength) {
      throw const EventChatException(EventChatFailure.invalidText);
    }
    final response = await _send(
      'POST',
      _uri('/events/${_segment(eventId)}/messages'),
      body: {'text': clean},
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw _error(response);
    }
    final message = EventChatMessage.fromJson(_json(response));
    if (message == null) {
      throw const EventChatException(EventChatFailure.invalidResponse);
    }
    return message;
  }

  @override
  Future<void> deleteMessage(String eventId, String messageId) async {
    _checkEventId(eventId);
    if (messageId.isEmpty) {
      throw const EventChatException(EventChatFailure.notFound);
    }
    final response = await _send(
      'DELETE',
      _uri('/events/${_segment(eventId)}/messages/${_segment(messageId)}'),
    );
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw _error(response);
    }
  }

  @override
  Future<String?> currentUserId() async {
    try {
      return userIdFromToken(await _token());
    } on EventChatException {
      return null;
    }
  }
}

/// In-memory implementation (without backend). Used by the tests and the
/// demo mode (`--dart-define=EVENT_CHAT_DEMO=true`).
class MockEventChatApi implements EventChatApi {
  MockEventChatApi({
    this.session,
    this.userId = 'me',
    this.username = 'jo',
    this.avatarUrl,
    Set<String>? this._memberOf,
    Map<String, List<EventChatMessage>> seed = const {},
    this.memberCount = 1,
    this.latency = Duration.zero,
  }) {
    seed.forEach((eventId, messages) => _rooms[eventId] = [...messages]);
  }

  /// Room with example messages from two other people: Anna has a profile
  /// photo and Pau does not (the initial is shown). No need to have marked «Hi
  /// aniré».
  factory MockEventChatApi.demo({AuthSessionStore? session}) {
    final now = DateTime.now();
    const avatars = {'anna': 'https://i.pravatar.cc/150?img=47'};
    EventChatMessage message(
      int minutesAgo,
      String id,
      String name,
      String t,
    ) => EventChatMessage(
      id: id,
      eventId: '*',
      sender: EventChatSender(
        id: 'user-$name',
        username: name,
        avatarUrl: avatars[name],
      ),
      text: t,
      createdAt: now.subtract(Duration(minutes: minutesAgo)),
    );
    return MockEventChatApi(
      session: session,
      memberCount: 3,
      latency: const Duration(milliseconds: 300),
      seed: {
        '*': [
          message(42, 'demo-1', 'anna', 'Hola! Algú hi va des de Gavà?'),
          message(35, 'demo-2', 'pau', 'Jo! Podem quedar a l’estació.'),
          message(20, 'demo-3', 'anna', 'Perfecte, ens veiem a les 19:30.'),
        ],
      },
    );
  }

  /// If null, the session is not checked (tests).
  final AuthSessionStore? session;
  final String userId;
  final String username;
  final String? avatarUrl;
  final int memberCount;

  /// Artificial delay to simulate the network (zero in tests).
  final Duration latency;

  /// Rooms where the user is a member. If null, they are a member of all.
  final Set<String>? _memberOf;

  /// Messages of each room in chronological order. The `*` key is the example
  /// room, used by all events without their own room.
  final Map<String, List<EventChatMessage>> _rooms = {};

  int _nextId = 0;

  /// Saves a message from another person, as if they had sent it while
  /// the app was not connected (tests).
  void addMessage(EventChatMessage message) =>
      _room(message.eventId).add(message);

  /// Marks or unmarks the user as a member of a room (tests).
  void setMember(String eventId, {required bool member}) {
    final members = _memberOf;
    if (members == null) return;
    if (member) {
      members.add(eventId);
    } else {
      members.remove(eventId);
    }
  }

  List<EventChatMessage> _room(String eventId) => _rooms.putIfAbsent(
    eventId,
    () => [
      for (final m in _rooms['*'] ?? const <EventChatMessage>[])
        EventChatMessage(
          id: m.id,
          eventId: eventId,
          sender: m.sender,
          text: m.text,
          createdAt: m.createdAt,
          deletedAt: m.deletedAt,
        ),
    ],
  );

  Future<void> _check(String eventId, {bool requireMember = true}) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final session = this.session;
    if (session != null) {
      final token = await session.readToken();
      if (token == null || token.isEmpty) {
        throw const EventChatException(EventChatFailure.unauthorized);
      }
    }
    if (eventId.isEmpty) {
      throw const EventChatException(EventChatFailure.notFound);
    }
    final members = _memberOf;
    if (requireMember && members != null && !members.contains(eventId)) {
      throw const EventChatException(EventChatFailure.notMember);
    }
  }

  @override
  Future<EventChatRoom> fetchRoom(String eventId) async {
    await _check(eventId);
    return EventChatRoom(
      id: 'room-$eventId',
      eventId: eventId,
      memberCount: memberCount,
    );
  }

  @override
  Future<EventChatPage> fetchMessages(
    String eventId, {
    String? before,
    int limit = eventChatPageSize,
  }) async {
    await _check(eventId);
    final room = _room(eventId);
    var end = room.length;
    if (before != null) {
      end = room.indexWhere((m) => m.id == before);
      if (end < 0) throw const EventChatException(EventChatFailure.unknown);
    }
    final start = end - limit < 0 ? 0 : end - limit;
    return EventChatPage(
      items: List.unmodifiable(room.sublist(start, end)),
      nextCursor: start > 0 ? room[start].id : null,
    );
  }

  @override
  Future<EventChatMessage> sendMessage(String eventId, String text) async {
    await _check(eventId);
    final clean = text.trim();
    if (clean.isEmpty || clean.runes.length > maxEventChatMessageLength) {
      throw const EventChatException(EventChatFailure.invalidText);
    }
    final message = EventChatMessage(
      id: 'local-${_nextId++}',
      eventId: eventId,
      sender: EventChatSender(
        id: userId,
        username: username,
        avatarUrl: avatarUrl,
      ),
      text: clean,
      createdAt: DateTime.now(),
    );
    _room(eventId).add(message);
    return message;
  }

  @override
  Future<void> deleteMessage(String eventId, String messageId) async {
    await _check(eventId, requireMember: false);
    final room = _room(eventId);
    final index = room.indexWhere((m) => m.id == messageId);
    if (index < 0) throw const EventChatException(EventChatFailure.notFound);
    if (room[index].sender.id != userId) {
      throw const EventChatException(EventChatFailure.notOwner);
    }
    room[index] = room[index].markDeleted(DateTime.now());
  }

  @override
  Future<String?> currentUserId() async => userId;
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_session.dart';

/// Llargada màxima d'un missatge del xat d'un esdeveniment (backend #256).
const maxEventChatMessageLength = 1000;

/// Missatges per pàgina de l'historial (per defecte del backend, #257).
const eventChatPageSize = 30;

/// Respostes d'exemple sense backend: `--dart-define=EVENT_CHAT_DEMO=true`.
const eventChatDemoMode = bool.fromEnvironment('EVENT_CHAT_DEMO');

/// Autor d'un missatge: només el perfil públic, mai el correu.
class EventChatSender {
  const EventChatSender({required this.id, this.username, this.avatarUrl});

  final String id;

  /// null si l'autor ha esborrat el compte.
  final String? username;

  /// URL de la foto de perfil, o null si no en té.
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

/// Missatge del xat d'un esdeveniment (`EventMessage` de l'OpenAPI).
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

  /// null si l'autor l'ha esborrat (#266).
  final String? text;
  final DateTime createdAt;

  /// Quan l'ha esborrat l'autor, o null si no està esborrat.
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  /// Còpia esborrada: es conserva al seu lloc, però sense el text.
  EventChatMessage markDeleted(DateTime at) => EventChatMessage(
    id: id,
    eventId: eventId,
    sender: sender,
    text: null,
    createdAt: createdAt,
    deletedAt: deletedAt ?? at,
  );

  /// null si el JSON no té el format esperat.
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

/// Sala de xat d'un esdeveniment (`EventChat`, #253).
class EventChatRoom {
  const EventChatRoom({
    required this.id,
    required this.eventId,
    required this.memberCount,
  });

  final String id;
  final String eventId;

  /// Persones que han marcat «Hi aniré» o hi han fet check-in.
  final int memberCount;
}

/// Pàgina de l'historial, en ordre cronològic (del més antic al més nou).
class EventChatPage {
  const EventChatPage({required this.items, this.nextCursor});

  final List<EventChatMessage> items;

  /// Valor de `before` per demanar els anteriors; null si no n'hi ha més.
  final String? nextCursor;
}

enum EventChatFailure {
  /// No hi ha sessió o ha caducat.
  unauthorized,

  /// No ha marcat «Hi aniré» ni ha fet check-in (`NOT_A_MEMBER`).
  notMember,

  /// L'esdeveniment (o el missatge) no existeix.
  notFound,

  /// Text buit, massa llarg o amb caràcters de control (`INVALID_TEXT`).
  invalidText,

  /// Massa missatges en poc temps (`RATE_LIMITED`).
  rateLimited,

  /// Esborrar un missatge d'una altra persona (`NOT_MESSAGE_OWNER`).
  notOwner,
  network,
  invalidResponse,
  unknown,
}

class EventChatException implements Exception {
  const EventChatException(this.failure);

  final EventChatFailure failure;

  bool get isUnauthorized => failure == EventChatFailure.unauthorized;

  /// Codi del text per a la UI (vegeu `localizeMessage`).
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

/// Repositori del xat d'un esdeveniment (H.U #63, #64 i #65, tasca #259).
///
/// Només els membres de la sala (qui ha marcat «Hi aniré» o hi ha fet
/// check-in) hi poden entrar, llegir i escriure. Els missatges nous dels
/// altres arriben pel WebSocket (tasca #264).
abstract interface class EventChatApi {
  /// `GET /events/{id}/chat`: comprova l'accés i retorna la sala.
  Future<EventChatRoom> fetchRoom(String eventId);

  /// `GET /events/{id}/messages`: sense [before], els més recents.
  Future<EventChatPage> fetchMessages(
    String eventId, {
    String? before,
    int limit = eventChatPageSize,
  });

  /// `POST /events/{id}/messages`: desa i difon el missatge.
  Future<EventChatMessage> sendMessage(String eventId, String text);

  /// `DELETE /events/{id}/messages/{messageId}`: esborrat lògic d'un propi.
  Future<void> deleteMessage(String eventId, String messageId);

  /// Id de l'usuari amb sessió, per saber quins missatges són seus.
  Future<String?> currentUserId();
}

/// Instància de l'app: la del backend, o la simulada amb `EVENT_CHAT_DEMO`.
/// En mode demo és sempre la mateixa, perquè els missatges es mantinguin en
/// sortir i tornar a entrar a la sala.
EventChatApi createEventChatApi({AuthSessionStore? session}) =>
    eventChatDemoMode
    ? _demoApi ??= MockEventChatApi.demo(session: session ?? AuthSession())
    : HttpEventChatApi(session: session);

MockEventChatApi? _demoApi;

/// Id de l'usuari (`sub`) d'un JWT, sense validar-ne la signatura: només
/// serveix per pintar quins missatges són propis.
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
      // Un error HTTP pot arribar sense JSON (p. ex., un proxy).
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
      // Un missatge mal format no ha de tombar tot l'historial.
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

/// Implementació en memòria (sense backend). La fan servir els tests i el
/// mode demo (`--dart-define=EVENT_CHAT_DEMO=true`).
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

  /// Sala amb missatges d'exemple de dues persones més: l'Anna té foto de
  /// perfil i en Pau no (es veu la inicial). No cal haver marcat «Hi aniré».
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

  /// Si és null no es comprova la sessió (tests).
  final AuthSessionStore? session;
  final String userId;
  final String username;
  final String? avatarUrl;
  final int memberCount;

  /// Retard artificial per simular la xarxa (zero als tests).
  final Duration latency;

  /// Sales on l'usuari és membre. Si és null, ho és de totes.
  final Set<String>? _memberOf;

  /// Missatges de cada sala en ordre cronològic. La clau `*` és la sala
  /// d'exemple, que fan servir tots els esdeveniments sense sala pròpia.
  final Map<String, List<EventChatMessage>> _rooms = {};

  int _nextId = 0;

  /// Desa un missatge d'una altra persona, com si l'hagués enviat mentre
  /// l'app no estava connectada (tests).
  void addMessage(EventChatMessage message) =>
      _room(message.eventId).add(message);

  /// Marca o desmarca l'usuari com a membre d'una sala (tests).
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

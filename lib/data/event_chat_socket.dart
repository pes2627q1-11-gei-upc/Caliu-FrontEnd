import 'dart:async';
import 'dart:convert';

import 'auth_session.dart';
import 'event_chat_api.dart';
import 'realtime/realtime_channel.dart';

/// Chat WebSocket event (task #264).
sealed class EventChatSocketEvent {
  const EventChatSocketEvent();
}

/// Connected and authenticated (`auth_ok`): from now on messages arrive.
class EventChatSocketConnected extends EventChatSocketEvent {
  const EventChatSocketConnected(this.userId);

  final String? userId;
}

/// New message in a room the user is a member of.
class EventChatSocketMessage extends EventChatSocketEvent {
  const EventChatSocketMessage(this.message);

  final EventChatMessage message;
}

/// The author has deleted a message (#267): it is shown as withdrawn.
class EventChatSocketDeleted extends EventChatSocketEvent {
  const EventChatSocketDeleted({
    required this.eventId,
    required this.messageId,
    required this.deletedAt,
  });

  final String eventId;
  final String messageId;
  final DateTime deletedAt;
}

/// The connection has closed (or could not be opened).
class EventChatSocketDisconnected extends EventChatSocketEvent {
  const EventChatSocketDisconnected({this.code});

  /// Server close code, if any (4001–4008: authentication).
  final int? code;

  /// The server has rejected the token: the user must sign in again.
  bool get isAuthFailure =>
      code == 4001 || code == 4002 || code == 4003 || code == 4004;
}

/// Real-time connection with the backend (`/ws`, tasks #262 and #263).
///
/// Protocol: on opening, the client sends `{"type":"auth","token":...}` (it
/// works the same for Android and web, where the browser does not allow setting
/// headers) and the server responds `{"type":"auth_ok"}`. Then it broadcasts
/// `{"type":"message","message":<EventMessage>}` and
/// `{"type":"message_deleted",...}` to the members of each room.
class EventChatSocket {
  EventChatSocket({
    AuthSessionStore? session,
    RealtimeConnector? connector,
    Uri? uri,
    this.authTimeout = const Duration(seconds: 10),
  }) : _session = session ?? AuthSession(),
       _connector = connector ?? connectRealtimeChannel,
       _uri = uri ?? realtimeUri();

  final AuthSessionStore _session;
  final RealtimeConnector _connector;
  final Uri _uri;

  /// Maximum time to receive `auth_ok` after opening the connection.
  final Duration authTimeout;

  final StreamController<EventChatSocketEvent> _events =
      StreamController<EventChatSocketEvent>.broadcast();

  RealtimeChannel? _channel;
  StreamSubscription<String>? _subscription;
  Timer? _authTimer;
  bool _connecting = false;
  bool _authenticated = false;
  bool _closed = false;

  Stream<EventChatSocketEvent> get events => _events.stream;

  /// Connected and authenticated.
  bool get isConnected => _authenticated;

  /// There is an open or ongoing connection.
  bool get isActive => _connecting || _channel != null;

  /// Opens the connection if there is none. If it fails, it emits
  /// [EventChatSocketDisconnected].
  Future<void> connect() async {
    if (_closed || isActive) return;
    _connecting = true;
    try {
      final String? token;
      try {
        token = await _session.readToken();
      } on Exception {
        _emit(const EventChatSocketDisconnected(code: 4001));
        return;
      }
      if (token == null || token.isEmpty) {
        _emit(const EventChatSocketDisconnected(code: 4001));
        return;
      }
      final RealtimeChannel channel;
      try {
        channel = await _connector(_uri);
      } catch (_) {
        _emit(const EventChatSocketDisconnected());
        return;
      }
      if (_closed) {
        await channel.close();
        return;
      }
      _channel = channel;
      _subscription = channel.messages.listen(
        _onData,
        onError: (Object _) => _onDone(),
        onDone: _onDone,
        cancelOnError: true,
      );
      channel.send(jsonEncode({'type': 'auth', 'token': token}));
      _authTimer = Timer(authTimeout, () {
        if (!_authenticated) _drop();
      });
    } finally {
      _connecting = false;
    }
  }

  void _onData(String data) {
    final Object? decoded;
    try {
      decoded = jsonDecode(data);
    } on FormatException {
      return;
    }
    if (decoded is! Map<String, dynamic>) return;
    switch (decoded['type']) {
      case 'auth_ok':
        _authTimer?.cancel();
        _authenticated = true;
        final userId = decoded['userId'];
        _emit(EventChatSocketConnected(userId is String ? userId : null));
      case 'message':
        final message = EventChatMessage.fromJson(decoded['message']);
        if (message != null) _emit(EventChatSocketMessage(message));
      case 'message_deleted':
        final eventId = decoded['eventId'];
        final messageId = decoded['messageId'];
        final deletedAt = decoded['deletedAt'];
        final at = deletedAt is String ? DateTime.tryParse(deletedAt) : null;
        if (eventId is String && messageId is String && at != null) {
          _emit(
            EventChatSocketDeleted(
              eventId: eventId,
              messageId: messageId,
              deletedAt: at.toLocal(),
            ),
          );
        }
    }
  }

  void _onDone() {
    final code = _channel?.closeCode;
    _reset();
    _emit(EventChatSocketDisconnected(code: code));
  }

  /// Closes the current connection (without closing the socket forever).
  void _drop() {
    final channel = _channel;
    _reset();
    channel?.close();
    _emit(const EventChatSocketDisconnected());
  }

  void _reset() {
    _authTimer?.cancel();
    _authTimer = null;
    _subscription?.cancel();
    _subscription = null;
    _channel = null;
    _authenticated = false;
  }

  void _emit(EventChatSocketEvent event) {
    if (!_closed) _events.add(event);
  }

  /// Closes the connection and stops reconnecting.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    final channel = _channel;
    _reset();
    await _events.close();
    await channel?.close();
  }
}

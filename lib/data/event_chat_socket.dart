import 'dart:async';
import 'dart:convert';

import 'auth_session.dart';
import 'event_chat_api.dart';
import 'realtime/realtime_channel.dart';

/// Esdeveniment del WebSocket del xat (tasca #264).
sealed class EventChatSocketEvent {
  const EventChatSocketEvent();
}

/// Connectat i autenticat (`auth_ok`): a partir d'ara arriben missatges.
class EventChatSocketConnected extends EventChatSocketEvent {
  const EventChatSocketConnected(this.userId);

  final String? userId;
}

/// Missatge nou a una sala de la qual l'usuari és membre.
class EventChatSocketMessage extends EventChatSocketEvent {
  const EventChatSocketMessage(this.message);

  final EventChatMessage message;
}

/// L'autor ha esborrat un missatge (#267): es mostra com a retirat.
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

/// La connexió s'ha tancat (o no s'ha pogut obrir).
class EventChatSocketDisconnected extends EventChatSocketEvent {
  const EventChatSocketDisconnected({this.code});

  /// Codi de tancament del servidor, si n'hi ha (4001–4008: autenticació).
  final int? code;

  /// El servidor ha rebutjat el token: cal tornar a iniciar sessió.
  bool get isAuthFailure =>
      code == 4001 || code == 4002 || code == 4003 || code == 4004;
}

/// Connexió en temps real amb el backend (`/ws`, tasques #262 i #263).
///
/// Protocol: en obrir, el client envia `{"type":"auth","token":...}` (val
/// igual per a Android i web, on el navegador no deixa posar capçaleres) i
/// el servidor respon `{"type":"auth_ok"}`. Després difon
/// `{"type":"message","message":<EventMessage>}` i
/// `{"type":"message_deleted",...}` als membres de cada sala.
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

  /// Temps màxim per rebre `auth_ok` després d'obrir la connexió.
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

  /// Connectat i autenticat.
  bool get isConnected => _authenticated;

  /// Hi ha una connexió oberta o en curs.
  bool get isActive => _connecting || _channel != null;

  /// Obre la connexió si no n'hi ha cap. Si falla, emet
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

  /// Tanca la connexió actual (sense tancar el socket per sempre).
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

  /// Tanca la connexió i deixa de reconnectar-se.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    final channel = _channel;
    _reset();
    await _events.close();
    await channel?.close();
  }
}

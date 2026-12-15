import 'dart:async';

import 'package:flutter/foundation.dart';

import 'event_chat_api.dart';
import 'event_chat_socket.dart';

/// Own message not yet confirmed by the server (task #260).
class EventChatPending {
  const EventChatPending({
    required this.localId,
    required this.text,
    required this.createdAt,
    this.failed = false,
  });

  /// Local identifier (it is not the server id).
  final String localId;
  final String text;
  final DateTime createdAt;

  /// Sending failed: it can be retried.
  final bool failed;

  EventChatPending copyWith({required bool failed}) => EventChatPending(
    localId: localId,
    text: text,
    createdAt: createdAt,
    failed: failed,
  );
}

/// State of an event chat room (H.U #64, task #261).
///
/// Keeps the messages in chronological order (from oldest to newest),
/// without duplicates, and loads earlier history pages.
class EventChatController extends ChangeNotifier {
  EventChatController({
    required this.eventId,
    required this._api,
    this.room,
    this._socket,
    DateTime Function()? clock,
    Duration Function(int attempt)? reconnectDelay,
  }) : _clock = clock ?? DateTime.now,
       _reconnectDelay = reconnectDelay ?? defaultReconnectDelay;

  /// Wait before each connection retry: 1 s, 2 s, 4 s… up to 30 s.
  static Duration defaultReconnectDelay(int attempt) =>
      Duration(seconds: attempt >= 5 ? 30 : 1 << attempt);

  final String eventId;
  final EventChatApi _api;
  final DateTime Function() _clock;

  /// Real time (task #264). Without a socket (tests, demo mode), REST only.
  final EventChatSocket? _socket;
  StreamSubscription<EventChatSocketEvent>? _socketEvents;
  bool _realtimeConnected = false;

  /// Reconnection (task #265).
  final Duration Function(int attempt) _reconnectDelay;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _everConnected = false;
  bool _sessionExpired = false;

  /// Room from `GET /events/{id}/chat` (participants).
  EventChatRoom? room;

  final Map<String, EventChatMessage> _byId = {};

  /// Deletions that arrived through the WebSocket before the message (e.g.
  /// while the history is still loading): they are applied when it arrives.
  final Map<String, DateTime> _tombstones = {};
  List<EventChatMessage> _messages = const [];
  String? _currentUserId;
  String? _nextCursor;
  bool _loading = false;
  bool _loaded = false;
  bool _loadingOlder = false;
  bool _olderFailed = false;
  EventChatException? _error;
  bool _disposed = false;
  final List<EventChatPending> _pending = [];
  int _nextLocalId = 0;

  /// Messages in chronological order.
  List<EventChatMessage> get messages => _messages;

  String? get currentUserId => _currentUserId;

  /// Own messages being sent (or that failed), in order.
  List<EventChatPending> get pending => List.unmodifiable(_pending);

  bool get isLoading => _loading;

  /// The history has been loaded at least once.
  bool get isLoaded => _loaded;

  bool get isLoadingOlder => _loadingOlder;

  /// The last load of earlier messages failed: it is not retried
  /// by itself, the user has to ask for it.
  bool get olderFailed => _olderFailed;

  /// There are earlier messages left to load.
  bool get hasOlder => _nextCursor != null;

  /// The WebSocket is connected and authenticated.
  bool get isRealtimeConnected => _realtimeConnected;

  /// It had connected and the connection was lost: it is reconnecting.
  bool get isReconnecting =>
      _socket != null &&
      _everConnected &&
      !_realtimeConnected &&
      !_sessionExpired;

  /// The server has rejected the session (expired or invalid token).
  bool get sessionExpired => _sessionExpired;

  /// Error of the last history load (null if it went fine).
  EventChatException? get error => _error;

  /// The message was written by the signed-in user.
  bool isMine(EventChatMessage message) =>
      _currentUserId != null && message.sender.id == _currentUserId;

  /// Loads (or reloads) the most recent messages.
  Future<void> load() async {
    if (_loading || _disposed) return;
    _loading = true;
    _error = null;
    _notify();
    try {
      _currentUserId ??= await _api.currentUserId();
      final page = await _api.fetchMessages(eventId);
      if (_disposed) return;
      // Reloading does not lose the earlier pages already loaded.
      if (!_loaded) _nextCursor = page.nextCursor;
      _loaded = true;
      merge(page.items);
    } on EventChatException catch (e) {
      _error = e;
    } catch (_) {
      _error = const EventChatException(EventChatFailure.unknown);
    } finally {
      _loading = false;
      _notify();
    }
  }

  /// Loads the previous history page (when scrolling up in the chat).
  Future<void> loadOlder() async {
    final cursor = _nextCursor;
    if (cursor == null || _loadingOlder || _loading || _disposed) return;
    _loadingOlder = true;
    _olderFailed = false;
    _notify();
    try {
      final page = await _api.fetchMessages(eventId, before: cursor);
      if (_disposed) return;
      _nextCursor = page.nextCursor;
      merge(page.items);
    } on Exception {
      _olderFailed = true;
    } finally {
      _loadingOlder = false;
      _notify();
    }
  }

  /// Adds or updates messages (by id) and keeps the chronological order.
  /// A deleted message does not reappear with text.
  void merge(Iterable<EventChatMessage> incoming) {
    var changed = false;
    for (var message in incoming) {
      if (message.eventId != eventId) continue;
      final tombstone = _tombstones[message.id];
      if (tombstone != null) message = message.markDeleted(tombstone);
      final previous = _byId[message.id];
      if (previous != null && previous.isDeleted && !message.isDeleted) {
        continue;
      }
      _byId[message.id] = message;
      changed = true;
    }
    if (!changed) return;
    _messages = List.unmodifiable(
      _byId.values.toList()..sort((a, b) {
        final byDate = a.createdAt.compareTo(b.createdAt);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      }),
    );
    _notify();
  }

  /// Sends a message (task #260). It is shown instantly as pending and,
  /// when the server confirms it, it moves to the history. If it fails, it
  /// stays marked to retry it and the error is returned.
  Future<EventChatException?> send(String text) async {
    final clean = text.trim();
    if (clean.isEmpty || _disposed) return null;
    if (clean.runes.length > maxEventChatMessageLength) {
      return const EventChatException(EventChatFailure.invalidText);
    }
    final pending = EventChatPending(
      localId: 'pending-${_nextLocalId++}',
      text: clean,
      createdAt: _clock(),
    );
    _pending.add(pending);
    _notify();
    return _deliver(pending);
  }

  /// Sends again a message that had failed.
  Future<EventChatException?> retry(String localId) async {
    final index = _pending.indexWhere((p) => p.localId == localId);
    if (index < 0 || !_pending[index].failed) return null;
    final pending = _pending[index] = _pending[index].copyWith(failed: false);
    _notify();
    return _deliver(pending);
  }

  /// Discards a message that could not be sent.
  void discard(String localId) {
    _pending.removeWhere((p) => p.localId == localId && p.failed);
    _notify();
  }

  Future<EventChatException?> _deliver(EventChatPending pending) async {
    EventChatException? error;
    EventChatMessage? sent;
    try {
      sent = await _api.sendMessage(eventId, pending.text);
    } on EventChatException catch (e) {
      error = e;
    } catch (_) {
      error = const EventChatException(EventChatFailure.unknown);
    }
    if (_disposed) return error;
    final index = _pending.indexWhere((p) => p.localId == pending.localId);
    if (sent != null) {
      if (index >= 0) _pending.removeAt(index);
      _currentUserId ??= sent.sender.id;
      merge([sent]);
    } else if (index >= 0) {
      _pending[index] = pending.copyWith(failed: true);
    }
    _notify();
    return error;
  }

  /// Starts receiving new messages in real time (task #264).
  Future<void> startRealtime() async {
    final socket = _socket;
    if (socket == null || _disposed) return;
    _socketEvents ??= socket.events.listen(_onSocketEvent);
    await socket.connect();
  }

  void _onSocketEvent(EventChatSocketEvent event) {
    if (_disposed) return;
    switch (event) {
      case EventChatSocketConnected(:final userId):
        _realtimeConnected = true;
        _everConnected = true;
        _reconnectAttempt = 0;
        _currentUserId ??= userId;
        _notify();
        // Both on the first connection and on reconnecting, the history is
        // requested again and merged by id: this way no
        // message sent while there was no connection is lost (#264 and #265).
        if (_loaded) load();
      case EventChatSocketMessage(:final message):
        _receive(message);
      case EventChatSocketDeleted(
        eventId: final deletedEventId,
        :final messageId,
        :final deletedAt,
      ):
        if (deletedEventId == eventId) markDeleted(messageId, deletedAt);
      case EventChatSocketDisconnected(:final isAuthFailure):
        _realtimeConnected = false;
        if (isAuthFailure) {
          _sessionExpired = true;
          _reconnectTimer?.cancel();
        } else {
          _scheduleReconnect();
        }
        _notify();
    }
  }

  void _scheduleReconnect() {
    final socket = _socket;
    if (_disposed || _sessionExpired || socket == null) return;
    _reconnectTimer?.cancel();
    final delay = _reconnectDelay(_reconnectAttempt++);
    _reconnectTimer = Timer(delay, () {
      if (!_disposed) socket.connect();
    });
  }

  /// The app comes back to the foreground (or the user returns to the room): if
  /// there is no connection, it reconnects right away and reloads the latest
  /// messages.
  Future<void> resume() async {
    final socket = _socket;
    if (_disposed || socket == null || _sessionExpired) return;
    if (socket.isConnected || socket.isActive) return;
    _reconnectTimer?.cancel();
    _reconnectAttempt = 0;
    await load();
    await socket.connect();
  }

  /// New message received through the WebSocket.
  void _receive(EventChatMessage message) {
    if (message.eventId != eventId) return;
    // The own one may arrive through the WebSocket before the POST response:
    // then it replaces the pending one with the same text.
    if (isMine(message) && _byId[message.id] == null) {
      final index = _pending.indexWhere(
        (p) => !p.failed && p.text == message.text,
      );
      if (index >= 0) _pending.removeAt(index);
    }
    merge([message]);
  }

  /// Marks a message as deleted by the author (#267, task #269): it is
  /// kept in its place but without the text.
  void markDeleted(String messageId, DateTime at) {
    _tombstones.putIfAbsent(messageId, () => at);
    final message = _byId[messageId];
    if (message == null || message.isDeleted) return;
    merge([message.markDeleted(at)]);
  }

  /// It can be deleted: it is own, already sent and not deleted.
  bool canDelete(EventChatMessage message) =>
      isMine(message) &&
      !message.isDeleted &&
      _byId.containsKey(message.id) &&
      !_deleting.contains(message.id);

  final Set<String> _deleting = {};

  /// Deletes an own message (H.U #65, task #268). If it succeeds, it stays as
  /// «Missatge retirat per l'autor»; otherwise, the error is returned.
  Future<EventChatException?> delete(String messageId) async {
    final message = _byId[messageId];
    if (message == null || !canDelete(message) || _disposed) return null;
    _deleting.add(messageId);
    _notify();
    try {
      await _api.deleteMessage(eventId, messageId);
      if (!_disposed) markDeleted(messageId, _clock());
      return null;
    } on EventChatException catch (e) {
      return e;
    } catch (_) {
      return const EventChatException(EventChatFailure.unknown);
    } finally {
      _deleting.remove(messageId);
      _notify();
    }
  }

  /// Message by id, if it has been loaded.
  EventChatMessage? messageById(String id) => _byId[id];

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _socketEvents?.cancel();
    _socket?.close();
    super.dispose();
  }
}

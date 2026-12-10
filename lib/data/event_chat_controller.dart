import 'dart:async';

import 'package:flutter/foundation.dart';

import 'event_chat_api.dart';
import 'event_chat_socket.dart';

/// Missatge propi que encara no ha confirmat el servidor (tasca #260).
class EventChatPending {
  const EventChatPending({
    required this.localId,
    required this.text,
    required this.createdAt,
    this.failed = false,
  });

  /// Identificador local (no és l'id del servidor).
  final String localId;
  final String text;
  final DateTime createdAt;

  /// L'enviament ha fallat: es pot tornar a provar.
  final bool failed;

  EventChatPending copyWith({required bool failed}) => EventChatPending(
    localId: localId,
    text: text,
    createdAt: createdAt,
    failed: failed,
  );
}

/// Estat de la sala de xat d'un esdeveniment (H.U #64, tasca #261).
///
/// Manté els missatges en ordre cronològic (del més antic al més nou),
/// sense duplicats, i carrega les pàgines anteriors de l'historial.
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

  /// Espera abans de cada reintent de connexió: 1 s, 2 s, 4 s… fins a 30 s.
  static Duration defaultReconnectDelay(int attempt) =>
      Duration(seconds: attempt >= 5 ? 30 : 1 << attempt);

  final String eventId;
  final EventChatApi _api;
  final DateTime Function() _clock;

  /// Temps real (tasca #264). Sense socket (tests, mode demo), només REST.
  final EventChatSocket? _socket;
  StreamSubscription<EventChatSocketEvent>? _socketEvents;
  bool _realtimeConnected = false;

  /// Reconnexió (tasca #265).
  final Duration Function(int attempt) _reconnectDelay;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _everConnected = false;
  bool _sessionExpired = false;

  /// Sala de `GET /events/{id}/chat` (participants).
  EventChatRoom? room;

  final Map<String, EventChatMessage> _byId = {};

  /// Esborrats que han arribat pel WebSocket abans que el missatge (p. ex.
  /// mentre encara es carrega l'historial): s'apliquen quan arriba.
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

  /// Missatges en ordre cronològic.
  List<EventChatMessage> get messages => _messages;

  String? get currentUserId => _currentUserId;

  /// Missatges propis en curs d'enviament (o que han fallat), en ordre.
  List<EventChatPending> get pending => List.unmodifiable(_pending);

  bool get isLoading => _loading;

  /// Ja s'ha carregat l'historial almenys una vegada.
  bool get isLoaded => _loaded;

  bool get isLoadingOlder => _loadingOlder;

  /// L'última càrrega de missatges anteriors ha fallat: no es reintenta
  /// sola, cal que l'usuari ho demani.
  bool get olderFailed => _olderFailed;

  /// Queden missatges anteriors per carregar.
  bool get hasOlder => _nextCursor != null;

  /// El WebSocket està connectat i autenticat.
  bool get isRealtimeConnected => _realtimeConnected;

  /// S'havia connectat i s'ha perdut la connexió: s'està reconnectant.
  bool get isReconnecting =>
      _socket != null &&
      _everConnected &&
      !_realtimeConnected &&
      !_sessionExpired;

  /// El servidor ha rebutjat la sessió (token caducat o invàlid).
  bool get sessionExpired => _sessionExpired;

  /// Error de l'última càrrega de l'historial (null si ha anat bé).
  EventChatException? get error => _error;

  /// El missatge l'ha escrit l'usuari amb sessió.
  bool isMine(EventChatMessage message) =>
      _currentUserId != null && message.sender.id == _currentUserId;

  /// Carrega (o recarrega) els missatges més recents.
  Future<void> load() async {
    if (_loading || _disposed) return;
    _loading = true;
    _error = null;
    _notify();
    try {
      _currentUserId ??= await _api.currentUserId();
      final page = await _api.fetchMessages(eventId);
      if (_disposed) return;
      // En recarregar no es perden les pàgines anteriors ja carregades.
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

  /// Carrega la pàgina anterior de l'historial (en pujar al xat).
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

  /// Afegeix o actualitza missatges (per id) i manté l'ordre cronològic.
  /// Un missatge esborrat no torna a aparèixer amb text.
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

  /// Envia un missatge (tasca #260). Es mostra a l'instant com a pendent i,
  /// quan el servidor el confirma, passa a l'historial. Si falla, queda
  /// marcat per tornar-lo a provar i es retorna l'error.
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

  /// Torna a enviar un missatge que havia fallat.
  Future<EventChatException?> retry(String localId) async {
    final index = _pending.indexWhere((p) => p.localId == localId);
    if (index < 0 || !_pending[index].failed) return null;
    final pending = _pending[index] = _pending[index].copyWith(failed: false);
    _notify();
    return _deliver(pending);
  }

  /// Descarta un missatge que no s'ha pogut enviar.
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

  /// Comença a rebre els missatges nous en temps real (tasca #264).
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
        // Tant en la primera connexió com en reconnectar-se, es torna a
        // demanar l'historial i es fusiona per id: així no es perd cap
        // missatge enviat mentre no hi havia connexió (#264 i #265).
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

  /// L'app torna a primer pla (o l'usuari torna a la sala): si no hi ha
  /// connexió, es reconnecta ara mateix i recarrega els últims missatges.
  Future<void> resume() async {
    final socket = _socket;
    if (_disposed || socket == null || _sessionExpired) return;
    if (socket.isConnected || socket.isActive) return;
    _reconnectTimer?.cancel();
    _reconnectAttempt = 0;
    await load();
    await socket.connect();
  }

  /// Missatge nou rebut pel WebSocket.
  void _receive(EventChatMessage message) {
    if (message.eventId != eventId) return;
    // El propi pot arribar pel WebSocket abans que la resposta del POST:
    // llavors substitueix el pendent amb el mateix text.
    if (isMine(message) && _byId[message.id] == null) {
      final index = _pending.indexWhere(
        (p) => !p.failed && p.text == message.text,
      );
      if (index >= 0) _pending.removeAt(index);
    }
    merge([message]);
  }

  /// Marca un missatge com a esborrat per l'autor (#267, tasca #269): es
  /// conserva al seu lloc però sense el text.
  void markDeleted(String messageId, DateTime at) {
    _tombstones.putIfAbsent(messageId, () => at);
    final message = _byId[messageId];
    if (message == null || message.isDeleted) return;
    merge([message.markDeleted(at)]);
  }

  /// Es pot esborrar: és propi, ja s'ha enviat i no està esborrat.
  bool canDelete(EventChatMessage message) =>
      isMine(message) &&
      !message.isDeleted &&
      _byId.containsKey(message.id) &&
      !_deleting.contains(message.id);

  final Set<String> _deleting = {};

  /// Esborra un missatge propi (H.U #65, tasca #268). Si va bé, queda com a
  /// «Missatge retirat per l'autor»; si no, es retorna l'error.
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

  /// Missatge per id, si s'ha carregat.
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

import 'package:flutter/foundation.dart';

import 'event_chat_api.dart';

/// Estat de la sala de xat d'un esdeveniment (H.U #64, tasca #261).
///
/// Manté els missatges en ordre cronològic (del més antic al més nou),
/// sense duplicats, i carrega les pàgines anteriors de l'historial.
class EventChatController extends ChangeNotifier {
  EventChatController({
    required this.eventId,
    required EventChatApi api,
    this.room,
  }) : _api = api;

  final String eventId;
  final EventChatApi _api;

  /// Sala de `GET /events/{id}/chat` (participants).
  EventChatRoom? room;

  final Map<String, EventChatMessage> _byId = {};
  List<EventChatMessage> _messages = const [];
  String? _currentUserId;
  String? _nextCursor;
  bool _loading = false;
  bool _loaded = false;
  bool _loadingOlder = false;
  bool _olderFailed = false;
  EventChatException? _error;
  bool _disposed = false;

  /// Missatges en ordre cronològic.
  List<EventChatMessage> get messages => _messages;

  String? get currentUserId => _currentUserId;

  bool get isLoading => _loading;

  /// Ja s'ha carregat l'historial almenys una vegada.
  bool get isLoaded => _loaded;

  bool get isLoadingOlder => _loadingOlder;

  /// L'última càrrega de missatges anteriors ha fallat: no es reintenta
  /// sola, cal que l'usuari ho demani.
  bool get olderFailed => _olderFailed;

  /// Queden missatges anteriors per carregar.
  bool get hasOlder => _nextCursor != null;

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
    for (final message in incoming) {
      if (message.eventId != eventId) continue;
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

  /// Missatge per id, si s'ha carregat.
  EventChatMessage? messageById(String id) => _byId[id];

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

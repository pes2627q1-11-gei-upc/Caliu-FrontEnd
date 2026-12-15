import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'auth_session.dart';
import 'chat_api.dart';
import 'chat_filters.dart';
import 'chat_message.dart';
import 'chat_plan.dart';
import 'event.dart';

/// Chat demo mode: example answers without backend or Gemini, to see
/// the cards (#134), the filters (#138) and the itinerary (#141) locally or
/// give a demo without depending on the quota.
///
/// Enabled with `--dart-define=CHAT_DEMO=true`
/// (`.\scripts\run-web.ps1 -ChatDemo`). Off by default.
const chatDemoMode = bool.fromEnvironment('CHAT_DEMO');

/// Always signed-in session for demo mode (no login needed).
class DemoChatSession implements AuthSessionStore {
  @override
  Future<String?> readToken() async => 'demo';

  @override
  Future<void> saveToken(String token) async {}

  @override
  Future<void> clear() async {}
}

/// Example answers (also «prova error» and «prova timeout», task #144). If the message asks for an itinerary, a route or
/// "un pla", it returns an itinerary; otherwise, an answer with filters and cards.
/// The events are made up: the detail will show the card data
/// but will not find them in the backend.
class DemoChatApi extends ChatApi {
  DemoChatApi({this.latency = const Duration(milliseconds: 900)});

  final Duration latency;

  /// Error test messages (#144) that have already failed once: when
  /// retried, they answer fine.
  final Set<String> _failedOnce = {};

  /// In-memory conversations to test "Nova conversa" (#162) and the history
  /// (#164). They are lost when closing the app.
  final List<_DemoSession> _sessions = [];
  int _nextSession = 0;
  int _nextMessage = 0;

  _DemoSession _newSession() {
    final session = _DemoSession('demo-${++_nextSession}');
    _sessions.insert(0, session);
    return session;
  }

  @override
  Future<String> createSession({required String token}) async =>
      _newSession().id;

  @override
  Future<List<ChatSessionSummary>> listSessions({
    required String token,
  }) async => [
    for (final session in _sessions)
      ChatSessionSummary(
        id: session.id,
        title: session.messages.firstOrNull?.text,
        lastActivityAt: session.lastActivityAt,
      ),
  ];

  @override
  Future<List<ChatMessage>> fetchMessages({
    required String token,
    required String sessionId,
  }) async {
    final session = _sessions.where((s) => s.id == sessionId).firstOrNull;
    if (session == null) {
      throw const ChatApiException(
        'Aquesta conversa ja no existeix.',
        statusCode: 404,
        code: 'SESSION_NOT_FOUND',
        sessionLost: true,
      );
    }
    return List.of(session.messages);
  }

  @override
  Future<ChatReply> sendMessage({
    required String token,
    required String message,
    String? sessionId,
    String? locale,
  }) async {
    final reply = await _reply(message);
    // Like the backend: an alternative answer is not saved and does not create
    // a session.
    if (reply.isFallback) return reply;
    final session =
        _sessions.where((s) => s.id == sessionId).firstOrNull ?? _newSession();
    session.messages.addAll([
      ChatMessage(
        id: 'hd${_nextMessage++}',
        role: ChatRole.user,
        text: message.trim(),
      ),
      // Like the backend (issue #385): the saved answer keeps the
      // cards, the filters and the itinerary.
      ChatMessage(
        id: 'hd${_nextMessage++}',
        role: ChatRole.assistant,
        text: reply.reply,
        events: reply.events,
        filters: reply.filters,
        plan: reply.plan,
      ),
    ]);
    session.lastActivityAt = DateTime.now();
    _sessions
      ..remove(session)
      ..insert(0, session);
    return ChatReply(
      sessionId: session.id,
      reply: reply.reply,
      events: reply.events,
      filters: reply.filters,
      plan: reply.plan,
    );
  }

  Future<ChatReply> _reply(String message) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final text = message.toLowerCase();
    // Error test (#144): «prova error» gives an alternative answer and
    // «prova timeout» an error; when trying again, they answer fine.
    if (text.contains('prova error') && _failedOnce.add(text)) {
      return const ChatReply(
        sessionId: null,
        isFallback: true,
        reply:
            'Ara mateix no puc respondre del tot. Mentrestant, aquí tens '
            'algunes activitats d\'avui. Torna a enviar el missatge d\'aquí a '
            'una estona.',
      );
    }
    if (text.contains('prova timeout') && _failedOnce.add(text)) {
      throw const ChatApiException(
        'L\'assistent ha tardat massa a respondre. Torna-ho a provar.',
        statusCode: 504,
        code: 'CHATBOT_TIMEOUT',
      );
    }
    final wantsPlan = [
      'itinerari',
      'itinerario',
      'itinerary',
      'ruta',
      'un pla',
    ].any(text.contains);
    return wantsPlan ? _planReply() : _textReply();
  }

  static DateTime _today(int hour, [int minute = 0]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  static ChatReply _textReply() {
    final events = [
      Event(
        id: 'demo-1',
        title: 'Concert de jazz al Born',
        venue: 'Born Centre de Cultura',
        municipality: 'Barcelona',
        startDate: _today(19, 30),
        categories: const ['Música'],
        price: 0,
        location: const LatLng(41.3856, 2.1834),
      ),
      Event(
        id: 'demo-2',
        title: 'Taller de titelles per a famílies',
        venue: 'Biblioteca Jaume Fuster',
        municipality: 'Barcelona',
        startDate: _today(17),
        categories: const ['Tallers'],
        price: 0,
        location: const LatLng(41.4082, 2.1510),
      ),
    ];
    return ChatReply(
      sessionId: 'demo',
      reply:
          'Avui a la tarda a Barcelona tens **dues opcions gratuïtes**:\n\n'
          '- **Concert de jazz al Born**, a les 19:30 al Born Centre de '
          'Cultura.\n'
          '- **Taller de titelles per a famílies**, a les 17:00 a la '
          'Biblioteca Jaume Fuster.',
      events: events,
      filters: ChatFilters(
        from: _today(15),
        to: _today(20),
        timeOfDay: 'tarda',
        maxPrice: 0,
        municipality: 'Barcelona',
      ),
    );
  }

  static ChatReply _planReply() {
    final steps = [
      ChatPlanStep(
        order: 1,
        id: 'demo-3',
        title: 'Visita guiada al Call jueu',
        start: _today(10, 30),
        end: _today(12),
        venue: 'Call jueu',
        municipality: 'Girona',
        location: const LatLng(41.9875, 2.8259),
      ),
      ChatPlanStep(
        order: 2,
        id: 'demo-4',
        title: 'Concert vermut a la plaça',
        start: _today(12, 30),
        end: _today(13, 30),
        venue: 'Plaça de la Independència',
        municipality: 'Girona',
        location: const LatLng(41.9845, 2.8240),
        distanceKm: 0.4,
        travelMinutes: 5,
      ),
      ChatPlanStep(
        order: 3,
        id: 'demo-5',
        title: 'Exposició: Girona medieval',
        start: _today(16),
        end: _today(17, 30),
        venue: 'Museu d\'Història de Girona',
        municipality: 'Girona',
        location: const LatLng(41.9871, 2.8262),
        distanceKm: 1.2,
        travelMinutes: 15,
      ),
    ];
    final now = DateTime.now();
    return ChatReply(
      sessionId: 'demo',
      reply:
          'Aquí tens un itinerari de 3 passos per avui a Girona:\n'
          '1. 10:30–12:00 · Visita guiada al Call jueu\n'
          '2. 12:30–13:30 · Concert vermut a la plaça\n'
          '3. 16:00–17:30 · Exposició: Girona medieval',
      plan: ChatPlan(
        date: DateTime(now.year, now.month, now.day),
        steps: steps,
      ),
      filters: ChatFilters(
        from: _today(10),
        to: _today(23, 59),
        municipality: 'Girona',
      ),
    );
  }
}

class _DemoSession {
  _DemoSession(this.id);

  final String id;
  final List<ChatMessage> messages = [];
  DateTime lastActivityAt = DateTime.now();
}

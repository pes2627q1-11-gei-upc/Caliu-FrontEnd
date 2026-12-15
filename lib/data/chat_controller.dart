import 'package:caliu/l10n/message_code.dart';
import 'package:flutter/foundation.dart';

import 'auth_session.dart';
import 'chat_api.dart';
import 'chat_demo.dart';
import 'chat_locale.dart';
import 'chat_message.dart';

/// Chat state, separate from the UI (H.U #11).
///
/// The screen only reads this state and calls [send], [retry],
/// [startNewConversation], [openSession]...
/// This way the logic can be tested without widgets.
class ChatController extends ChangeNotifier {
  ChatController({
    ChatApi? api,
    AuthSessionStore? session,
    String Function()? locale,
  }) : _api = api ?? (chatDemoMode ? DemoChatApi() : ChatApi()),
       _session = session ?? (chatDemoMode ? DemoChatSession() : AuthSession()),
       _locale = locale ?? appChatLocale;

  final ChatApi _api;
  final AuthSessionStore _session;

  /// App language sent with each message (task #147).
  final String Function() _locale;

  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  /// The assistant is processing the answer ("typing..." indicator).
  bool isTyping = false;

  /// We do not know yet whether there is a signed-in session.
  bool checkingSession = true;

  /// There is no token (or it has expired): the chat asks to sign in.
  bool needsLogin = false;

  /// Last error to show (can be dismissed with [dismissError]).
  String? error;

  /// Backend chat session; reused so the assistant has context.
  String? sessionId;

  /// A saved conversation is being loaded: the last one when entering the chat
  /// or one from the history (task #164). It does not block the input: if the
  /// user types before it finishes, the load is discarded.
  bool loadingConversation = false;

  /// A new conversation is being created (task #162).
  bool creatingSession = false;

  int _nextId = 0;
  bool _disposed = false;

  /// Token with which the last conversation was recovered. If it changes (the
  /// user signed in again, maybe with another account), it is recovered again.
  String? _restoredFor;

  /// Load counter: a load is only applied if it is still the last one
  /// (a send, a new conversation or another load invalidates it).
  int _loadId = 0;

  Future<void> checkSession() async {
    final wasLoggedOut = needsLogin;
    checkingSession = true;
    _notify();
    final token = await _readToken();
    if (_disposed) return;
    needsLogin = token == null || token.isEmpty;
    if (needsLogin && error == null) {
      // The session was closed outside the chat (e.g. from Profile): the
      // conversation belongs to the previous account and the chat must ask to
      // sign in, not keep showing it with the input disabled.
      _cancelLoading();
      _clearConversation();
      _restoredFor = null;
    } else if (!needsLogin && wasLoggedOut) {
      // The expired session notice no longer makes sense once signed in.
      error = null;
    }
    checkingSession = false;
    _notify();
    if (!needsLogin && token != _restoredFor) await _restoreLast(token!);
  }

  /// Reads the token without ever throwing: if secure storage fails, it is
  /// treated as if there were no session (the chat asks to sign in) instead of
  /// leaving a stuck loading indicator.
  Future<String?> _readToken() async {
    try {
      return await _session.readToken();
    } catch (_) {
      return null;
    }
  }

  /// When entering the chat the immediately previous conversation is kept
  /// (H.U #48): the most recent session of the history is reopened. If it
  /// fails, a new conversation is started without showing any error.
  Future<void> _restoreLast(String token) async {
    final changedAccount = _restoredFor != null;
    _restoredFor = token;
    if (changedAccount) {
      // The in-memory messages may belong to another account.
      _messages.clear();
      sessionId = null;
      error = null;
    } else if (_messages.isNotEmpty || sessionId != null) {
      return;
    }
    final load = _startLoading();
    try {
      final sessions = await _api.listSessions(token: token);
      if (!_isCurrent(load)) return;
      final last = sessions.firstOrNull;
      if (last == null) return;
      final messages = last.isEmpty
          ? const <ChatMessage>[]
          : await _api.fetchMessages(token: token, sessionId: last.id);
      if (!_isCurrent(load)) return;
      sessionId = last.id;
      _messages.addAll(messages);
    } on ChatApiException catch (e) {
      if (_isCurrent(load) && e.isUnauthorized) await _expire(token);
    } finally {
      _finishLoading(load);
    }
  }

  /// Reopens a conversation from the history (task #164). Returns false if it
  /// could not be opened (the error stays in [error]).
  Future<bool> openSession(String id) async {
    if (isTyping || creatingSession) return false;
    // It is already the open conversation: it is not requested again and the
    // cards and itineraries are kept as they were received.
    if (id == sessionId && !loadingConversation) return true;
    final token = await _readToken();
    if (_disposed) return false;
    if (token == null || token.isEmpty) {
      needsLogin = true;
      error = _sessionExpired;
      _notify();
      return false;
    }
    error = null;
    final load = _startLoading();
    try {
      final messages = await _api.fetchMessages(token: token, sessionId: id);
      if (!_isCurrent(load)) return false;
      _messages
        ..clear()
        ..addAll(messages);
      sessionId = id;
      return true;
    } on ChatApiException catch (e) {
      if (!_isCurrent(load)) return false;
      if (e.isUnauthorized) await _expire(token);
      error = e.isSessionLost ? 'i18n.chatConversationMissing' : e.message;
      return false;
    } finally {
      _finishLoading(load);
    }
  }

  /// Conversation history for the history screen (task #164).
  /// Throws [ChatApiException] if it cannot be loaded.
  Future<List<ChatSessionSummary>> loadSessions() async {
    final token = await _readToken();
    if (token == null || token.isEmpty) {
      throw const ChatApiException(_sessionExpired, statusCode: 401);
    }
    try {
      return await _api.listSessions(token: token);
    } on ChatApiException catch (e) {
      if (e.isUnauthorized && !_disposed) {
        await _expire(token);
        _notify();
      }
      rethrow;
    }
  }

  /// "Nova conversa" (task #162, H.U #47): creates a new session in the backend
  /// and clears the screen. Answers of the new session do not have the context
  /// of the previous one, which is kept in the history.
  ///
  /// Returns whether the previous conversation is in the history (issue #362):
  /// if no answer has been saved in the backend (e.g. there are only
  /// alternative answers, which are not saved), it returns false.
  Future<bool> startNewConversation() async {
    if (isTyping || creatingSession) return true;
    // It is already an empty conversation: no need to create another.
    if (_messages.isEmpty && !loadingConversation) return true;
    final token = await _readToken();
    if (_disposed) return true;
    if (token == null || token.isEmpty) {
      needsLogin = true;
      error = _sessionExpired;
      _notify();
      return true;
    }
    // A reopened conversation that is still loading is already in the history.
    final previousSaved = loadingConversation || _isSaved;
    _cancelLoading();
    creatingSession = true;
    error = null;
    _notify();
    try {
      final id = await _api.createSession(token: token);
      if (_disposed) return previousSaved;
      _clearConversation();
      sessionId = id;
    } on ChatApiException catch (e) {
      if (_disposed) return previousSaved;
      if (e.isUnauthorized) {
        await _expire(token);
        error = e.message;
      } else {
        // Without a session, the backend creates a new one (also without
        // context) with the first message: the new conversation works anyway.
        _clearConversation();
      }
    } finally {
      creatingSession = false;
      _notify();
    }
    return previousSaved;
  }

  /// The current conversation is in the history: the backend has given it a
  /// session and has saved at least one answer in it. Alternative answers
  /// (fallback) and failed messages are not saved.
  bool get _isSaved =>
      sessionId != null &&
      _messages.any((m) => !m.isUser && !m.isFallback && !m.failed);

  /// Sends a new message. Ignores empty texts or simultaneous sends.
  Future<void> send(String rawText) async {
    final text = rawText.trim();
    // While a new conversation is being created, the message would be erased
    // when it finishes.
    if (text.isEmpty || isTyping || creatingSession) return;
    if (text.length > ChatApi.maxMessageLength) {
      error = localMessageCode('chatMessageTooLong', {
        'maximum': ChatApi.maxMessageLength,
      });
      _notify();
      return;
    }
    final message = ChatMessage(
      id: 'u${_nextId++}',
      role: ChatRole.user,
      text: text,
    );
    _messages.add(message);
    await _request(message);
  }

  /// Sends again a message that failed.
  Future<void> retry(String messageId) async {
    if (isTyping || creatingSession) return;
    final index = _messages.indexWhere(
      (m) => m.id == messageId && m.isUser && m.failed,
    );
    if (index == -1) return;
    final message = _messages[index].copyWith(status: ChatMessageStatus.sent);
    _messages[index] = message;
    await _request(message);
  }

  /// Sends again the message of an alternative answer (task #144):
  /// removes the alternative answer and repeats the question. The backend has
  /// not saved it in the history, so it is not duplicated.
  Future<void> retryFallback(String fallbackId) async {
    if (isTyping || creatingSession) return;
    final index = _messages.indexWhere(
      (m) => m.id == fallbackId && m.isFallback,
    );
    if (index == -1) return;
    final questionId = _messages[index].retryOf;
    final question = _messages.where((m) => m.id == questionId).firstOrNull;
    if (question == null) return;
    _messages.removeAt(index);
    await _request(question);
  }

  /// Clears the chat locally, without creating any session in the backend (the
  /// first message will create one). For a new conversation,
  /// [startNewConversation].
  void reset() {
    _cancelLoading();
    _clearConversation();
    isTyping = false;
    _notify();
  }

  void _clearConversation() {
    _messages.clear();
    sessionId = null;
    error = null;
  }

  int _startLoading() {
    loadingConversation = true;
    _notify();
    return ++_loadId;
  }

  bool _isCurrent(int load) => !_disposed && load == _loadId;

  void _finishLoading(int load) {
    if (!_isCurrent(load)) return;
    loadingConversation = false;
    _notify();
  }

  void _cancelLoading() {
    _loadId++;
    loadingConversation = false;
  }

  /// Expired token: the user must sign in again. The token is only deleted if
  /// it is the same one that failed.
  ///
  /// It always leaves an [error]: if the chat has messages, the banner is the
  /// only place with the sign-in button (without messages the login
  /// screen already appears).
  Future<void> _expire(String token) async {
    needsLogin = true;
    error ??= _sessionExpired;
    try {
      if (await _readToken() == token) await _session.clear();
    } catch (_) {
      // If it cannot be deleted, the next attempt will give 401 again.
    }
  }

  static const _sessionExpired = 'i18n.chatSessionExpired';

  void dismissError() {
    if (error == null) return;
    error = null;
    _notify();
  }

  Future<void> _request(ChatMessage message) async {
    // Typing before a conversation finishes loading discards it.
    _cancelLoading();
    error = null;
    isTyping = true;
    _notify();

    final token = await _readToken();
    if (_disposed) return;
    if (token == null || token.isEmpty) {
      needsLogin = true;
      error = _sessionExpired;
      _markFailed(message.id);
      isTyping = false;
      _notify();
      return;
    }

    try {
      final reply = await _api.sendMessage(
        token: token,
        message: message.text,
        sessionId: sessionId,
        locale: _locale(),
      );
      if (_disposed) return;
      // An alternative answer of a new conversation carries no session.
      sessionId = reply.sessionId ?? sessionId;
      _messages.add(
        ChatMessage(
          id: 'a${_nextId++}',
          role: ChatRole.assistant,
          text: reply.reply,
          events: reply.events,
          filters: reply.filters,
          plan: reply.plan,
          retryOf: reply.isFallback ? message.id : null,
        ),
      );
    } on ChatApiException catch (e) {
      if (_disposed) return;
      if (e.isSessionLost) sessionId = null;
      if (e.isUnauthorized) {
        await _expire(token);
        if (_disposed) return;
      }
      _markFailed(message.id);
      error = e.message;
    }
    isTyping = false;
    _notify();
  }

  void _markFailed(String messageId) {
    final index = _messages.indexWhere((m) => m.id == messageId);
    if (index != -1) {
      _messages[index] = _messages[index].copyWith(
        status: ChatMessageStatus.failed,
      );
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

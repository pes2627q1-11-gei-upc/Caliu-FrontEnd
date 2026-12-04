import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:flutter/material.dart';

import 'chat_history_screen.dart';
import 'data/chat_api.dart';
import 'data/chat_controller.dart';
import 'data/chat_demo.dart';
import 'data/event.dart';
import 'event_detail_screen.dart';
import 'login_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/chat/chat_bubble.dart';
import 'widgets/chat/typing_indicator.dart';

/// Avís de "Nova conversa" quan l'anterior és a l'historial.
const newConversationSaved = 'i18n.chatNewSaved';

/// Avís de "Nova conversa" quan l'anterior no s'ha pogut desar (issue #362).
const newConversationNotSaved = 'i18n.chatNewNotSaved';

/// Pantalla de l'assistent de Caliu (H.U #11, tasques #131 i #134).
/// Botons de "Nova conversa" (#162) i d'historial (#164) a la barra.
///
/// Només pinta l'estat de [ChatController]; tota la lògica és al controlador.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    this.controller,
    this.isActive = true,
    this.openEvent,
    this.openLogin,
  });

  /// Injectable per als tests; per defecte se'n crea un.
  final ChatController? controller;

  /// Si la pestanya Xat és la visible: en tornar-hi es revisa la sessió
  /// (p. ex. si s'ha iniciat sessió des de Perfil).
  final bool isActive;

  /// Com obrir la fitxa d'un esdeveniment. Per defecte, `EventDetailScreen`.
  final void Function(BuildContext context, Event event)? openEvent;

  /// Com obrir el login. Per defecte, `LoginScreen` (retorna true si s'entra).
  final Future<bool?> Function(BuildContext context)? openLogin;

  static List<String> get suggestions =>
      suggestionsFor(defaultAppLocalizations);

  static List<String> suggestionsFor(AppLocalizations strings) => [
    strings.chatSuggestionToday,
    strings.chatSuggestionFamily,
    strings.chatSuggestionConcerts,
  ];

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final ChatController _chat = widget.controller ?? ChatController();
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _chat.checkSession();
  }

  @override
  void didUpdateWidget(ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) _chat.checkSession();
  }

  @override
  void dispose() {
    if (widget.controller == null) _chat.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send([String? text]) async {
    final value = text ?? _input.text;
    if (value.trim().isEmpty || _chat.isTyping || _chat.creatingSession) {
      return;
    }
    _input.clear();
    await _chat.send(value);
  }

  void _openEvent(Event event) {
    final open = widget.openEvent;
    if (open != null) {
      open(context, event);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            EventDetailScreen(eventId: event.id, initialEvent: event),
      ),
    );
  }

  Future<void> _login() async {
    final open =
        widget.openLogin ??
        (context) => Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(builder: (_) => const LoginScreen()),
        );
    final loggedIn = await open(context);
    if (loggedIn == true && mounted) await _chat.checkSession();
  }

  /// "Nova conversa" (tasca #162): l'anterior queda a l'historial. Si no
  /// s'havia pogut desar, s'avisa en lloc de dir que hi és (issue #362).
  Future<void> _newConversation() async {
    final previousSaved = await _chat.startNewConversation();
    if (!mounted || _chat.error != null || _chat.messages.isNotEmpty) return;
    _input.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            localizeMessage(
              AppLocalizations.of(context),
              previousSaved ? newConversationSaved : newConversationNotSaved,
            ),
          ),
        ),
      );
  }

  /// Historial (tasca #164): si se'n tria una conversa, es reobre.
  Future<void> _openHistory() async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => ChatHistoryScreen(
          loadSessions: _chat.loadSessions,
          currentSessionId: _chat.sessionId,
        ),
      ),
    );
    if (id != null && mounted) await _chat.openSession(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 20),
            const SizedBox(width: 8),
            Text(AppLocalizations.of(context).chatTitle),
            // Respostes d'exemple sense backend (--dart-define=CHAT_DEMO=true).
            if (chatDemoMode) ...[
              const SizedBox(width: 8),
              const Text('· demo', style: TextStyle(fontSize: 14)),
            ],
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: _chat,
            builder: (context, _) {
              final ready = !_chat.checkingSession && !_chat.needsLogin;
              final idle = !_chat.isTyping && !_chat.creatingSession;
              final canStartNew =
                  ready &&
                  idle &&
                  (_chat.messages.isNotEmpty || _chat.loadingConversation);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    key: const ValueKey('chat-history'),
                    color: Colors.white,
                    disabledColor: Colors.white38,
                    tooltip: AppLocalizations.of(context).chatHistory,
                    onPressed: ready && idle ? _openHistory : null,
                    icon: const Icon(Icons.history),
                  ),
                  IconButton(
                    key: const ValueKey('chat-new'),
                    color: Colors.white,
                    disabledColor: Colors.white38,
                    tooltip: AppLocalizations.of(context).chatNewConversation,
                    onPressed: canStartNew ? _newConversation : null,
                    icon: const Icon(Icons.add_comment_outlined),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _chat,
        builder: (context, _) {
          if (_chat.checkingSession) {
            return const Center(
              child: CircularProgressIndicator(color: CaliuColors.red),
            );
          }
          if (_chat.needsLogin && _chat.messages.isEmpty) {
            return _LoginPrompt(onLogin: _login);
          }
          return Column(
            children: [
              if (_chat.loadingConversation || _chat.creatingSession)
                const LinearProgressIndicator(
                  key: ValueKey('chat-loading-conversation'),
                  minHeight: 2,
                  color: CaliuColors.red,
                ),
              Expanded(
                child: _chat.messages.isEmpty
                    ? _EmptyState(
                        // Sense sessió o mentre es crea una conversa nova, els
                        // suggeriments no es poden enviar.
                        onSuggestion: _chat.needsLogin || _chat.creatingSession
                            ? null
                            : _send,
                      )
                    : _MessageList(chat: _chat, onOpenEvent: _openEvent),
              ),
              if (_chat.error != null)
                _ErrorBanner(
                  message: _chat.error!,
                  onClose: _chat.dismissError,
                  onLogin: _chat.needsLogin ? _login : null,
                ),
              _InputBar(
                controller: _input,
                focusNode: _focus,
                enabled: !_chat.needsLogin,
                busy: _chat.isTyping || _chat.creatingSession,
                onSend: _send,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.chat, required this.onOpenEvent});

  final ChatController chat;
  final ValueChanged<Event> onOpenEvent;

  @override
  Widget build(BuildContext context) {
    final messages = chat.messages;
    final typing = chat.isTyping ? 1 : 0;
    // `reverse`: l'últim missatge queda a baix i la llista hi baixa sola.
    return ListView.builder(
      key: const ValueKey('chat-messages'),
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      itemCount: messages.length + typing,
      itemBuilder: (context, index) {
        if (typing == 1 && index == 0) {
          return const TypingIndicator(key: ValueKey('chat-typing'));
        }
        final message = messages[messages.length - 1 - (index - typing)];
        // Una resposta alternativa només es pot reintentar si és l'última.
        final isLast = identical(message, messages.last);
        final VoidCallback? onRetry;
        if (chat.isTyping || (message.isFallback && !isLast)) {
          onRetry = null;
        } else if (message.isFallback) {
          onRetry = () => chat.retryFallback(message.id);
        } else {
          onRetry = () => chat.retry(message.id);
        }
        return ChatBubble(
          key: ValueKey('chat-message-${message.id}'),
          message: message,
          onOpenEvent: onOpenEvent,
          onRetry: onRetry,
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onSuggestion});

  final ValueChanged<String>? onSuggestion;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          const Icon(Icons.auto_awesome, size: 48, color: CaliuColors.red),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).chatWelcome,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: CaliuColors.maroonDeep,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).chatIntro,
            textAlign: TextAlign.center,
            style: const TextStyle(color: CaliuColors.textMuted),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final suggestion in ChatScreen.suggestionsFor(
                AppLocalizations.of(context),
              ))
                ActionChip(
                  label: Text(suggestion),
                  onPressed: onSuggestion == null
                      ? null
                      : () => onSuggestion!(suggestion),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: CaliuColors.maroon.withValues(alpha: 0.2),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 48, color: CaliuColors.maroon),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).chatLoginTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: CaliuColors.maroonDeep,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onLogin,
              style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
              child: Text(AppLocalizations.of(context).chatSignIn),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    required this.onClose,
    this.onLogin,
  });

  final String message;
  final VoidCallback onClose;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CaliuColors.red.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: CaliuColors.red, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                localizeMessage(AppLocalizations.of(context), message),
                style: const TextStyle(color: CaliuColors.red, fontSize: 13),
              ),
            ),
            if (onLogin != null)
              TextButton(
                onPressed: onLogin,
                child: Text(AppLocalizations.of(context).chatSignIn),
              ),
            IconButton(
              tooltip: AppLocalizations.of(context).chatClose,
              onPressed: onClose,
              icon: const Icon(Icons.close, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.busy,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final bool busy;
  final Future<void> Function([String? text]) onSend;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              final canSend = enabled && !busy && value.text.trim().isNotEmpty;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('chat-input'),
                      controller: controller,
                      focusNode: focusNode,
                      enabled: enabled,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: ChatApi.maxMessageLength,
                      // Comptador només quan s'acosta al límit.
                      buildCounter:
                          (
                            context, {
                            required currentLength,
                            required isFocused,
                            maxLength,
                          }) => currentLength > 400
                          ? Text(
                              AppLocalizations.of(context).chatCharacterCount(
                                currentLength,
                                maxLength ?? ChatApi.maxMessageLength,
                              ),
                            )
                          : null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: canSend ? (_) => onSend() : null,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context).chatInputHint,
                        filled: true,
                        fillColor: CaliuColors.beige,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    key: const ValueKey('chat-send'),
                    tooltip: AppLocalizations.of(context).chatSend,
                    onPressed: canSend ? () => onSend() : null,
                    style: IconButton.styleFrom(
                      backgroundColor: CaliuColors.red,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.send),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

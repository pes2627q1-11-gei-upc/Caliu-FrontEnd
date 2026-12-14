import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import 'data/event_chat_api.dart';
import 'data/event_chat_controller.dart';
import 'data/event_chat_socket.dart';
import 'data/gif_api.dart';
import 'theme/caliu_colors.dart';
import 'widgets/event_chat/event_chat_message_tile.dart';
import 'widgets/event_chat/gif_picker.dart';

/// Sala de xat d'un esdeveniment (H.U #63 i #64, tasques #255 i #261).
///
/// Només s'hi arriba des del botó «Xat» de la fitxa (tasca #254), que ja ha
/// comprovat que l'usuari és membre de la sala.
class EventChatScreen extends StatefulWidget {
  const EventChatScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
    this.room,
    this.api,
    this.controller,
    this.socket,
    this.gifApi,
    this.now,
  });

  final String eventId;

  /// Títol de l'esdeveniment (pot ser un codi `i18n.`).
  final String eventTitle;

  /// Sala retornada per `GET /events/{id}/chat`, si ja s'ha consultat.
  final EventChatRoom? room;

  /// Per defecte, [createEventChatApi].
  final EventChatApi? api;

  /// Per als tests; si es passa, la pantalla no el descarta.
  final EventChatController? controller;

  /// Temps real (tasca #264). Per defecte, se'n crea un si l'API és la de
  /// l'app i no és el mode demo; amb una API injectada (tests), cap.
  final EventChatSocket? socket;

  /// Cerca de GIFs de KLIPY. Per defecte, [createGifApi] si l'API és la de
  /// l'app (sense `KLIPY_API_KEY` no n'hi ha i el botó no surt); amb una API
  /// injectada (tests), cap.
  final GifApi? gifApi;

  /// Per als tests (separadors «Avui» / «Ahir»).
  final DateTime? now;

  @override
  State<EventChatScreen> createState() => _EventChatScreenState();
}

class _EventChatScreenState extends State<EventChatScreen>
    with WidgetsBindingObserver {
  late final EventChatController _chat =
      widget.controller ??
      EventChatController(
        eventId: widget.eventId,
        api: widget.api ?? createEventChatApi(),
        room: widget.room,
        socket:
            widget.socket ??
            (widget.api == null && !eventChatDemoMode
                ? EventChatSocket()
                : null),
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  GifApi? _gifs;
  bool _gifsResolved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_gifsResolved) return;
    _gifsResolved = true;
    _gifs =
        widget.gifApi ??
        (widget.api == null
            ? createGifApi(localeName: AppLocalizations.of(context).localeName)
            : null);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // En tornar a l'app (p. ex. després de bloquejar el mòbil) la connexió
    // pot haver caigut: es reconnecta i es recarrega l'historial.
    if (state == AppLifecycleState.resumed && _chat.isLoaded) _chat.resume();
  }

  Future<void> _start() async {
    await _chat.load();
    if (_chat.error == null) await _chat.startRealtime();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.controller == null) _chat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _chat,
      builder: (context, _) => Scaffold(
        backgroundColor: CaliuColors.beige,
        appBar: EventChatAppBar(
          eventTitle: widget.eventTitle,
          room: _chat.room ?? widget.room,
        ),
        body: Column(
          children: [
            if (_chat.sessionExpired)
              EventChatBanner(
                key: const ValueKey('event-chat-session-expired'),
                icon: Icons.lock_clock_outlined,
                message: AppLocalizations.of(context).eventChatSessionExpired,
              )
            else if (_chat.isReconnecting)
              EventChatBanner(
                key: const ValueKey('event-chat-reconnecting'),
                icon: Icons.wifi_off,
                message: AppLocalizations.of(context).eventChatReconnecting,
                busy: true,
              ),
            Expanded(child: _body()),
            EventChatInputBar(chat: _chat, gifApi: _gifs),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_chat.messages.isEmpty && _chat.pending.isEmpty) {
      if (_chat.isLoading || (!_chat.isLoaded && _chat.error == null)) {
        return const Center(
          child: CircularProgressIndicator(color: CaliuColors.red),
        );
      }
      final error = _chat.error;
      if (error != null) {
        return EventChatErrorState(message: error.message, onRetry: _start);
      }
      return const EventChatEmptyState();
    }
    return EventChatMessageList(chat: _chat, now: widget.now);
  }
}

/// Llista de missatges, del més nou (a baix) al més antic. En pujar fins a
/// dalt es carreguen els anteriors.
class EventChatMessageList extends StatelessWidget {
  const EventChatMessageList({super.key, required this.chat, this.now});

  final EventChatController chat;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final rows = buildEventChatRows(
      chat.messages,
      pending: chat.pending,
      myId: chat.currentUserId,
    ).reversed.toList();
    final showOlder = chat.hasOlder || chat.isLoadingOlder;
    return ListView.builder(
      key: const ValueKey('event-chat-list'),
      // El més nou a baix i, en obrir, ja es veu el final de la conversa.
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      itemCount: rows.length + (showOlder ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == rows.length) {
          if (chat.olderFailed) {
            return Center(
              key: const ValueKey('event-chat-older-retry'),
              child: TextButton.icon(
                onPressed: chat.loadOlder,
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(AppLocalizations.of(context).eventChatRetry),
                style: TextButton.styleFrom(foregroundColor: CaliuColors.red),
              ),
            );
          }
          // La fila de dalt de tot només es construeix quan s'hi acosta:
          // llavors es demanen els missatges anteriors.
          WidgetsBinding.instance.addPostFrameCallback((_) => chat.loadOlder());
          return const Padding(
            key: ValueKey('event-chat-loading-older'),
            padding: EdgeInsets.all(12),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: CaliuColors.red,
                ),
              ),
            ),
          );
        }
        return switch (rows[index]) {
          EventChatDayRow(:final day) => EventChatDaySeparator(
            day: day,
            now: now,
          ),
          EventChatMessageRow(
            :final message,
            :final showAuthor,
            :final showAvatar,
            :final pending,
          ) =>
            EventChatMessageTile(
              key: ValueKey('event-chat-message-${message.id}'),
              message: message,
              isMine: pending != null || chat.isMine(message),
              showAuthor: showAuthor,
              showAvatar: showAvatar,
              sendState: pending == null
                  ? EventChatSendState.sent
                  : pending.failed
                  ? EventChatSendState.failed
                  : EventChatSendState.sending,
              onRetry: pending == null
                  ? null
                  : () => _retry(context, pending.localId),
              onLongPress: pending == null && chat.canDelete(message)
                  ? () => _confirmDelete(context, message)
                  : null,
            ),
        };
      },
    );
  }

  /// Opció d'esborrar un missatge propi, amb confirmació (tasca #268).
  Future<void> _confirmDelete(
    BuildContext context,
    EventChatMessage message,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final strings = AppLocalizations.of(context);
    final wantsDelete = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListTile(
          key: const ValueKey('event-chat-delete-option'),
          leading: const Icon(Icons.delete_outline, color: CaliuColors.red),
          title: Text(
            strings.eventChatDeleteAction,
            style: const TextStyle(color: CaliuColors.red),
          ),
          onTap: () => Navigator.of(sheetContext).pop(true),
        ),
      ),
    );
    if (wantsDelete != true || !context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('event-chat-delete-dialog'),
        icon: const Icon(Icons.delete_outline, color: CaliuColors.red),
        title: Text(strings.eventChatDeleteTitle),
        content: Text(strings.eventChatDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.eventChatCancel),
          ),
          FilledButton(
            key: const ValueKey('event-chat-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
            child: Text(strings.eventChatDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final error = await chat.delete(message.id);
    if (error != null) showEventChatError(messenger, strings, error.message);
  }

  Future<void> _retry(BuildContext context, String localId) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final strings = AppLocalizations.of(context);
    final error = await chat.retry(localId);
    if (error != null) showEventChatError(messenger, strings, error.message);
  }
}

/// Explica un error del xat amb un SnackBar.
void showEventChatError(
  ScaffoldMessengerState? messenger,
  AppLocalizations strings,
  String message,
) {
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(localizeMessage(strings, message))));
}

/// Camp de text i botó d'enviar (tasca #260), amb el botó de GIF dins del
/// camp si hi ha [gifApi].
class EventChatInputBar extends StatefulWidget {
  const EventChatInputBar({super.key, required this.chat, this.gifApi});

  final EventChatController chat;

  /// Sense, no es mostra el botó de GIF.
  final GifApi? gifApi;

  @override
  State<EventChatInputBar> createState() => _EventChatInputBarState();
}

class _EventChatInputBarState extends State<EventChatInputBar> {
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();

  /// El comptador de caràcters només surt quan s'acosta al límit.
  static const _counterFrom = maxEventChatMessageLength - 100;

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final strings = AppLocalizations.of(context);
    _input.clear();
    _focus.requestFocus();
    final error = await widget.chat.send(text);
    if (error == null) return;
    if (error.failure == EventChatFailure.invalidText && mounted) {
      // No s'ha enviat ni s'ha afegit a la llista: es recupera el text.
      _input.text = text;
    }
    showEventChatError(messenger, strings, error.message);
  }

  /// Obre el selector i envia l'URL del GIF triat com a missatge.
  Future<void> _pickGif(GifApi api) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final strings = AppLocalizations.of(context);
    final gif = await showGifPicker(context, api: api);
    if (gif == null || !mounted) return;
    final error = await widget.chat.send(gif.url);
    if (error != null) showEventChatError(messenger, strings, error.message);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final enabled = widget.chat.isLoaded;
    final gifApi = widget.gifApi;
    return Material(
      color: CaliuColors.maroonDeep,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _input,
            builder: (context, value, _) {
              final canSend = enabled && value.text.trim().isNotEmpty;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('event-chat-input'),
                      controller: _input,
                      focusNode: _focus,
                      enabled: enabled,
                      minLines: 1,
                      maxLines: 5,
                      maxLength: maxEventChatMessageLength,
                      textCapitalization: TextCapitalization.sentences,
                      buildCounter:
                          (
                            context, {
                            required currentLength,
                            required isFocused,
                            maxLength,
                          }) => currentLength > _counterFrom
                          ? Text(
                              strings.eventChatCharacterCount(
                                currentLength,
                                maxLength ?? maxEventChatMessageLength,
                              ),
                              style: const TextStyle(color: Colors.white70),
                            )
                          : null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: canSend ? (_) => _send() : null,
                      style: const TextStyle(color: Colors.white),
                      cursorColor: Colors.white,
                      decoration: InputDecoration(
                        hintText: strings.eventChatInputHint,
                        hintStyle: const TextStyle(color: Colors.white60),
                        suffixIcon: gifApi == null
                            ? null
                            : IconButton(
                                key: const ValueKey('event-chat-gif'),
                                tooltip: strings.eventChatGifButton,
                                onPressed: enabled
                                    ? () => _pickGif(gifApi)
                                    : null,
                                color: Colors.white70,
                                disabledColor: Colors.white30,
                                icon: const Icon(Icons.gif_box_outlined),
                              ),
                        filled: true,
                        fillColor: CaliuColors.maroon,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: CaliuColors.red.withValues(alpha: 0.6),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: CaliuColors.red.withValues(alpha: 0.6),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: CaliuColors.red),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    key: const ValueKey('event-chat-send'),
                    tooltip: strings.eventChatSend,
                    onPressed: canSend ? _send : null,
                    style: IconButton.styleFrom(
                      backgroundColor: CaliuColors.red,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: CaliuColors.red.withValues(
                        alpha: 0.4,
                      ),
                      disabledForegroundColor: Colors.white70,
                    ),
                    icon: const Icon(Icons.send_rounded),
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

/// Avís sobre l'estat de la connexió en temps real (tasca #265).
class EventChatBanner extends StatelessWidget {
  const EventChatBanner({
    super.key,
    required this.icon,
    required this.message,
    this.busy = false,
  });

  final IconData icon;
  final String message;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CaliuColors.amber.withValues(alpha: 0.25),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (busy)
            const LinearProgressIndicator(
              minHeight: 2,
              color: CaliuColors.red,
              backgroundColor: Colors.transparent,
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(icon, size: 18, color: CaliuColors.maroon),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      fontSize: 13,
                      color: CaliuColors.maroonDeep,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra superior: títol de l'esdeveniment i participants de la sala.
class EventChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const EventChatAppBar({super.key, required this.eventTitle, this.room});

  final String eventTitle;
  final EventChatRoom? room;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final room = this.room;
    return AppBar(
      backgroundColor: CaliuColors.maroonDeep,
      foregroundColor: Colors.white,
      toolbarHeight: kToolbarHeight + 8,
      titleSpacing: 0,
      title: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: CaliuColors.red,
            foregroundColor: Colors.white,
            child: Icon(Icons.forum_outlined, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  localizeMessage(strings, eventTitle),
                  key: const ValueKey('event-chat-title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  room == null
                      ? strings.eventChatTitle
                      : strings.eventChatMembers(room.memberCount),
                  key: const ValueKey('event-chat-subtitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Estat buit: la sala encara no té cap missatge.
class EventChatEmptyState extends StatelessWidget {
  const EventChatEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Center(
      key: const ValueKey('event-chat-empty'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: CaliuColors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.forum_outlined,
                size: 40,
                color: CaliuColors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              strings.eventChatEmptyTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: CaliuColors.maroonDeep,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              strings.eventChatEmptyBody,
              textAlign: TextAlign.center,
              style: const TextStyle(color: CaliuColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// No s'ha pogut carregar l'historial.
class EventChatErrorState extends StatelessWidget {
  const EventChatErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  /// Codi del missatge (`i18n.`).
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Center(
      key: const ValueKey('event-chat-error'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 40, color: CaliuColors.maroon),
            const SizedBox(height: 12),
            Text(
              localizeMessage(strings, message),
              textAlign: TextAlign.center,
              style: const TextStyle(color: CaliuColors.maroonDeep),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
              child: Text(strings.eventChatRetry),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import '../data/event.dart';
import '../data/event_chat_api.dart';
import '../event_chat_screen.dart';
import '../login_screen.dart';
import '../theme/caliu_colors.dart';
import 'login_prompt.dart';

/// Missatge de la pantalla de login quan s'hi arriba des del botó «Xat».
const eventChatLoginNotice = 'i18n.eventChatSessionRequired';

/// Com s'obre la sala un cop comprovat l'accés.
typedef OpenEventChat = Future<void> Function(
  BuildContext context,
  Event event,
  EventChatRoom room,
);

/// Botó «Xat» de la fitxa (H.U #63, tasca #254).
///
/// Abans d'obrir la sala en comprova l'accés amb `GET /events/{id}/chat`:
/// només hi entren els membres (qui ha marcat «Hi aniré» o hi ha fet
/// check-in). Sense sessió, la demana; si no és membre, explica què ha de
/// fer per entrar-hi.
class EventChatButton extends StatefulWidget {
  const EventChatButton({
    super.key,
    required this.event,
    this.api,
    this.loginBuilder,
    this.openChat,
    this.autoOpen = false,
  });

  final Event event;

  /// Per defecte, [createEventChatApi].
  final EventChatApi? api;

  /// Per als tests; per defecte, la pantalla de login de l'app.
  final WidgetBuilder? loginBuilder;

  /// Per als tests; per defecte, obre [EventChatScreen].
  final OpenEventChat? openChat;

  /// Entra al xat en mostrar-se, com si s'hagués tocat el botó (#401): amb la
  /// mateixa comprovació d'accés, login i avís si no és membre.
  final bool autoOpen;

  @override
  State<EventChatButton> createState() => _EventChatButtonState();
}

class _EventChatButtonState extends State<EventChatButton> {
  late final EventChatApi _api = widget.api ?? createEventChatApi();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onPressed();
      });
    }
  }

  Future<void> _onPressed() => _enter(allowLogin: true);

  Future<void> _enter({required bool allowLogin}) async {
    if (_busy) return;
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _busy = true);
    EventChatRoom? room;
    EventChatException? failure;
    try {
      room = await _api.fetchRoom(widget.event.id);
    } on EventChatException catch (e) {
      failure = e;
    } catch (_) {
      failure = const EventChatException(EventChatFailure.unknown);
    }
    if (!mounted) return;
    // L'indicador només surt mentre es comprova l'accés: si es quedés obert
    // amb el diàleg o el login, l'animació no s'aturaria mai.
    setState(() => _busy = false);
    if (room != null) {
      final open = widget.openChat ?? _openChatScreen;
      await open(context, widget.event, room);
      return;
    }
    if (failure == null) return;
    if (failure.isUnauthorized && allowLogin) {
      if (await _login() && mounted) await _enter(allowLogin: false);
    } else if (failure.failure == EventChatFailure.notMember) {
      await _showMembersOnly();
    } else {
      _showError(messenger, strings, failure.message);
    }
  }

  Future<bool> _login() {
    final strings = AppLocalizations.of(context);
    return requestLogin(
      context,
      icon: Icons.forum_outlined,
      title: strings.eventChatLoginTitle,
      message: strings.eventChatLoginBody,
      loginBuilder:
          widget.loginBuilder ??
          (_) => const LoginScreen(notice: eventChatLoginNotice),
    );
  }

  Future<void> _showMembersOnly() {
    final strings = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('event-chat-members-only'),
        icon: const Icon(Icons.lock_outline, color: CaliuColors.red),
        title: Text(strings.eventChatMembersOnlyTitle),
        content: Text(strings.eventChatMembersOnlyBody),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
            child: Text(strings.eventChatOk),
          ),
        ],
      ),
    );
  }

  void _showError(
    ScaffoldMessengerState? messenger,
    AppLocalizations strings,
    String message,
  ) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(localizeMessage(strings, message))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          key: const ValueKey('event-chat-button'),
          onPressed: _busy ? null : _onPressed,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: CaliuColors.red,
                  ),
                )
              : const Icon(Icons.forum_outlined),
          label: Text(strings.eventChatButton),
          style: OutlinedButton.styleFrom(
            foregroundColor: CaliuColors.red,
            side: const BorderSide(color: CaliuColors.red),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }
}

Future<void> _openChatScreen(
  BuildContext context,
  Event event,
  EventChatRoom room,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) =>
        EventChatScreen(eventId: event.id, eventTitle: event.title, room: room),
  ),
);

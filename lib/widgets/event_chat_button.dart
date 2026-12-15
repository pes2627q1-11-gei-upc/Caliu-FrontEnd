import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/material.dart';

import '../data/event.dart';
import '../data/event_chat_api.dart';
import '../event_chat_screen.dart';
import '../login_screen.dart';
import '../theme/caliu_colors.dart';
import 'login_prompt.dart';

/// Login screen message when it is reached from the «Xat» button.
const eventChatLoginNotice = 'i18n.eventChatSessionRequired';

/// How the room is opened once access has been checked.
typedef OpenEventChat = Future<void> Function(
  BuildContext context,
  Event event,
  EventChatRoom room,
);

/// «Xat» button of the detail (H.U #63, task #254).
///
/// Before opening the room it checks access with `GET /events/{id}/chat`:
/// only members enter (those who have marked «Hi aniré» or have checked
/// in). Without a session, it asks for it; if not a member, it explains what to
/// do to get in.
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

  /// By default, [createEventChatApi].
  final EventChatApi? api;

  /// For tests; by default, the app's login screen.
  final WidgetBuilder? loginBuilder;

  /// For tests; by default, opens [EventChatScreen].
  final OpenEventChat? openChat;

  /// Enters the chat when shown, as if the button had been tapped (#401): with
  /// the same access check, login and notice if not a member.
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
    // The indicator only shows while access is checked: if it stayed open
    // with the dialog or the login, the animation would never stop.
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

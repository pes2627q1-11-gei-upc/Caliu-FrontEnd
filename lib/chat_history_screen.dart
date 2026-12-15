import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/chat_api.dart';
import 'data/chat_dates.dart';
import 'theme/caliu_colors.dart';

/// Conversation history with the assistant (H.U #48, task #164).
///
/// Shows the user's conversations, from most recent to oldest. When
/// one is tapped, the screen closes and returns the session id so the
/// chat reopens it.
class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({
    super.key,
    required this.loadSessions,
    this.currentSessionId,
    this.now,
  });

  /// Normally `ChatController.loadSessions`.
  final Future<List<ChatSessionSummary>> Function() loadSessions;

  /// Conversation currently open in the chat (marked in the list).
  final String? currentSessionId;

  /// Injectable clock for tests.
  final DateTime Function()? now;

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  List<ChatSessionSummary>? _sessions;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final sessions = await widget.loadSessions();
      if (!mounted) return;
      setState(() {
        // Conversations without any message (a "Nova conversa" where nothing
        // was written) add nothing to the history.
        _sessions = [
          for (final session in sessions)
            if (!session.isEmpty) session,
        ];
        _loading = false;
      });
    } on ChatApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        // Without a session, «Torna-ho a provar» would not help: it goes back
        // to the chat, which shows the sign-in button.
        Navigator.of(context).pop();
        return;
      }
      _showError(e.message);
    } catch (_) {
      if (!mounted) return;
      _showError('i18n.chatHistoryUnexpectedError');
    }
  }

  void _showError(String message) {
    setState(() {
      _error = message;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Text(AppLocalizations.of(context).chatHistoryTitle),
      ),
      body: _body(),
    );
  }

  Widget _body() {
    final sessions = _sessions;
    if (_loading && sessions == null) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }
    if (_error != null && sessions == null) {
      return _Message(
        icon: Icons.cloud_off_outlined,
        title: AppLocalizations.of(context).chatHistoryLoadError,
        text: localizeMessage(AppLocalizations.of(context), _error!),
        action: FilledButton(
          onPressed: _load,
          style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
          child: Text(AppLocalizations.of(context).chatHistoryRetry),
        ),
      );
    }
    if (sessions == null || sessions.isEmpty) {
      return _Message(
        icon: Icons.forum_outlined,
        title: AppLocalizations.of(context).chatHistoryEmpty,
        text: AppLocalizations.of(context).chatHistoryEmptyBody,
      );
    }
    final now = (widget.now ?? DateTime.now)();
    return RefreshIndicator(
      color: CaliuColors.red,
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: sessions.length,
        separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
        itemBuilder: (context, index) {
          final session = sessions[index];
          final current = session.id == widget.currentSessionId;
          final date = session.lastActivityAt;
          return ListTile(
            key: ValueKey('chat-history-${session.id}'),
            leading: CircleAvatar(
              backgroundColor: current
                  ? CaliuColors.red
                  : CaliuColors.maroon.withValues(alpha: 0.1),
              foregroundColor: current ? Colors.white : CaliuColors.maroon,
              child: const Icon(Icons.chat_bubble_outline, size: 20),
            ),
            title: Text(
              session.title!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: CaliuColors.maroonDeep,
              ),
            ),
            subtitle: Text(
              [
                if (date != null)
                  AppLocalizations.of(context).chatHistoryDateTime(
                    chatDayLabel(
                      date,
                      now,
                      strings: AppLocalizations.of(context),
                    ),
                    chatTime(date, strings: AppLocalizations.of(context)),
                  ),
                if (current) AppLocalizations.of(context).chatHistoryCurrent,
              ].join(' · '),
            ),
            onTap: () => Navigator.of(context).pop(session.id),
          );
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.text,
    this.action,
  });

  final IconData icon;
  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: CaliuColors.maroon),
            const SizedBox(height: 12),
            Text(
              localizeMessage(AppLocalizations.of(context), title),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: CaliuColors.maroonDeep,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: CaliuColors.textMuted),
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

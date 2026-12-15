import 'dart:async';

import 'package:flutter/material.dart';
import 'package:caliu/l10n/app_localizations.dart';

import '../data/warnings_api.dart';
import '../data/warnings_controller.dart';
import '../l10n/localized_formats.dart';

/// Shows the pending moderation warnings when opening the app or signing
/// in (task #327), one by one. Each warning is marked as read
/// when the user presses «Entesos»; it cannot be closed any other way.
class PendingWarnings extends StatefulWidget {
  const PendingWarnings({super.key, required this.child, this.controller});

  final Widget child;

  /// For tests; by default, [WarningsController.shared].
  final WarningsController? controller;

  @override
  State<PendingWarnings> createState() => _PendingWarningsState();
}

class _PendingWarningsState extends State<PendingWarnings> {
  late final WarningsController _warnings =
      widget.controller ?? WarningsController.shared;

  bool _showing = false;

  /// Warnings already read in this batch, for the «2 de 3» counter.
  int _read = 0;

  @override
  void initState() {
    super.initState();
    _warnings.addListener(_changed);
    _changed();
  }

  @override
  void dispose() {
    _warnings.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (_showing || _warnings.pending.isEmpty) return;
    _showing = true;
    _read = 0;
    // Outside the build and the notification that triggered it.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_show()));
    // If there is no pending frame (e.g. the warnings arrive with the app
    // idle), it requests one so the dialog shows.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _show() async {
    while (_warnings.pending.isNotEmpty) {
      if (!mounted) break;
      final pending = _warnings.pending;
      final warning = pending.first;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: PendingWarningDialog(
            warning: warning,
            position: _read + 1,
            total: _read + pending.length,
          ),
        ),
      );
      if (!mounted) break;
      _read++;
      await _warnings.markRead(warning.id);
    }
    _showing = false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Dialog of a moderation warning.
class PendingWarningDialog extends StatelessWidget {
  const PendingWarningDialog({
    super.key,
    required this.warning,
    this.position = 1,
    this.total = 1,
  });

  final UserWarning warning;
  final int position;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final createdAt = warning.createdAt;
    return AlertDialog(
      key: const Key('pending-warning'),
      icon: const Icon(Icons.gpp_maybe_outlined),
      title: Text(l10n.pendingWarningTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (total > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.pendingWarningCounter(position, total),
                style: theme.textTheme.labelMedium,
              ),
            ),
          Flexible(child: SingleChildScrollView(child: Text(warning.text))),
          if (createdAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                l10n.pendingWarningSentOn(
                  localizedShortDate(createdAt, l10n, year: true),
                ),
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('pending-warning-accept'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.pendingWarningAccept),
        ),
      ],
    );
  }
}

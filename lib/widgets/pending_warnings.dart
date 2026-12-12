import 'dart:async';

import 'package:flutter/material.dart';
import 'package:caliu/l10n/app_localizations.dart';

import '../data/warnings_api.dart';
import '../data/warnings_controller.dart';
import '../l10n/localized_formats.dart';

/// Mostra els avisos de moderació pendents en obrir l'app o en iniciar
/// sessió (tasca #327), d'un en un. Cada avís queda marcat com a llegit
/// quan l'usuari prem «Entesos»; no es pot tancar d'una altra manera.
class PendingWarnings extends StatefulWidget {
  const PendingWarnings({super.key, required this.child, this.controller});

  final Widget child;

  /// Per als tests; per defecte, [WarningsController.shared].
  final WarningsController? controller;

  @override
  State<PendingWarnings> createState() => _PendingWarningsState();
}

class _PendingWarningsState extends State<PendingWarnings> {
  late final WarningsController _warnings =
      widget.controller ?? WarningsController.shared;

  bool _showing = false;

  /// Avisos ja llegits en aquesta tanda, per al comptador «2 de 3».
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
    // Fora del build i de la notificació que l'ha disparat.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_show()));
    // Si no hi ha cap frame pendent (p. ex. els avisos arriben amb l'app
    // quieta), en demana un perquè el diàleg surti.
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

/// Diàleg d'un avís de moderació.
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

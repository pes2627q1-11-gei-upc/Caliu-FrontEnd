import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';

/// Diàleg de confirmació d'una acció de moderació amb un text obligatori (el
/// motiu d'un bloqueig o el text d'un avís). Retorna el text sense espais als
/// extrems, o null si s'ha cancel·lat.
Future<String?> showAdminTextDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String fieldLabel,
  required String confirmLabel,
  required int maxLength,
  bool destructive = false,
  IconData? icon,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _AdminTextDialog(
      title: title,
      message: message,
      fieldLabel: fieldLabel,
      confirmLabel: confirmLabel,
      maxLength: maxLength,
      destructive: destructive,
      icon: icon,
    ),
  );
}

class _AdminTextDialog extends StatefulWidget {
  const _AdminTextDialog({
    required this.title,
    required this.message,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.maxLength,
    required this.destructive,
    this.icon,
  });

  final String title;
  final String message;
  final String fieldLabel;
  final String confirmLabel;
  final int maxLength;
  final bool destructive;
  final IconData? icon;

  @override
  State<_AdminTextDialog> createState() => _AdminTextDialogState();
}

class _AdminTextDialogState extends State<_AdminTextDialog> {
  final _controller = TextEditingController();
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AlertDialog(
      icon: widget.icon == null
          ? null
          : Icon(
              widget.icon,
              color: widget.destructive ? CaliuColors.red : CaliuColors.maroon,
            ),
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.message),
            const SizedBox(height: 16),
            TextField(
              key: const Key('admin-dialog-text'),
              controller: _controller,
              autofocus: true,
              minLines: 2,
              maxLines: 5,
              maxLength: widget.maxLength,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_showError) setState(() => _showError = false);
              },
              decoration: InputDecoration(
                labelText: widget.fieldLabel,
                border: const OutlineInputBorder(),
                errorText: _showError ? strings.adminFieldRequired : null,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.adminCancel),
        ),
        FilledButton(
          key: const Key('admin-dialog-confirm'),
          style: widget.destructive
              ? FilledButton.styleFrom(backgroundColor: CaliuColors.red)
              : null,
          onPressed: _confirm,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

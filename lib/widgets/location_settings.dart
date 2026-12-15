import 'package:flutter/material.dart';

import '../data/map_location.dart';
import '../l10n/app_localizations.dart';
import '../theme/caliu_colors.dart';

/// Opens the location settings. If not possible (in the browser, or if the
/// system fails), it explains how to enable it by hand.
Future<void> openLocationSettings(
  BuildContext context,
  MapLocationService location,
) async {
  if (await location.openAppSettings()) return;
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final native = location.canOpenSettings;
      final title = native ? l10n.locationAppTitle : l10n.locationHelpTitle;
      final body = native ? l10n.locationAppBody : l10n.locationHelpBody;
      return AlertDialog(
        key: const ValueKey('location-settings-help'),
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(backgroundColor: CaliuColors.maroon),
            child: Text(l10n.locationHelpOk),
          ),
        ],
      );
    },
  );
}

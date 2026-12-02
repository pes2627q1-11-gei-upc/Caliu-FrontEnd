import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import '../l10n/localized_formats.dart';
import 'event.dart';

typedef ShareEventText = Future<void> Function(String text, Rect origin);

Future<void> shareEventText(String text, Rect origin) async {
  await SharePlus.instance.share(
    ShareParams(text: text, sharePositionOrigin: origin),
  );
}

String formatEventShareText(Event event, AppLocalizations strings) {
  final start = event.startDate?.toLocal();
  final date = start == null
      ? strings.eventDatePending
      : strings.eventDetailsLine(
          localizedShortDate(start, strings, year: true),
          localizedTime(start, strings),
        );
  return [
    event.title,
    if (event.description?.trim().isNotEmpty == true) event.description!,
    '${strings.eventShareDate}: $date',
    if (event.placeLine.isNotEmpty)
      '${strings.eventSharePlace}: ${event.placeLine}',
    strings.appTitle,
  ].join('\n\n');
}

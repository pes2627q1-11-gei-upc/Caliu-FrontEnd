import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import 'event.dart';
import 'event_when.dart';

typedef ShareEventText = Future<void> Function(String text, Rect origin);

Future<void> shareEventText(String text, Rect origin) async {
  await SharePlus.instance.share(
    ShareParams(text: text, sharePositionOrigin: origin),
  );
}

String formatEventShareText(Event event, AppLocalizations strings) {
  final officialUrl = Uri.tryParse(event.url?.trim() ?? '');
  final hasOfficialUrl =
      officialUrl != null &&
      officialUrl.host.isNotEmpty &&
      (officialUrl.isScheme('https') || officialUrl.isScheme('http'));
  return [
    event.title,
    if (event.description?.trim().isNotEmpty == true) event.description!,
    '${strings.eventShareDate}: ${detailWhen(event, strings)}',
    if (event.placeLine.isNotEmpty)
      '${strings.eventSharePlace}: ${event.placeLine}',
    if (hasOfficialUrl) officialUrl.toString(),
    strings.appTitle,
  ].join('\n\n');
}

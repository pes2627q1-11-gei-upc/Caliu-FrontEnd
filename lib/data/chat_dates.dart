import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';

String chatDayLabel(DateTime date, DateTime now, {AppLocalizations? strings}) {
  strings ??= defaultAppLocalizations;
  final day = DateTime(date.year, date.month, date.day);
  final today = DateTime(now.year, now.month, now.day);
  if (day == today) return strings.eventToday;
  if (day == DateTime(now.year, now.month, now.day + 1))
    return strings.eventTomorrow;
  return localizedDay(date, strings, weekday: true);
}

String chatDayMonth(DateTime date, {AppLocalizations? strings}) =>
    localizedDay(date, strings ?? defaultAppLocalizations);

String chatTime(DateTime date, {AppLocalizations? strings}) =>
    localizedTime(date, strings ?? defaultAppLocalizations);

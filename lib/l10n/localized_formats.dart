import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app_localizations.dart';

String localizedNumber(
  num value,
  AppLocalizations strings, {
  int decimals = 0,
}) {
  final format = NumberFormat.decimalPattern(strings.localeName)
    ..minimumFractionDigits = decimals
    ..maximumFractionDigits = decimals;
  return format.format(value);
}

String localizedDay(
  DateTime date,
  AppLocalizations strings, {
  bool weekday = false,
}) {
  // Les dades són locals i s’inicialitzen síncronament, també als tests purs.
  initializeDateFormatting();
  final format = weekday
      ? DateFormat.MMMMEEEEd(strings.localeName)
      : DateFormat.MMMMd(strings.localeName);
  final text = format.format(date);
  return weekday ? text[0].toUpperCase() + text.substring(1) : text;
}

String localizedTime(DateTime date, AppLocalizations strings) {
  initializeDateFormatting();
  return DateFormat.jm(strings.localeName).format(date);
}

String localizedDistance(num meters, AppLocalizations strings) => strings
    .eventKilometers(localizedNumber(meters / 1000, strings, decimals: 1));

String localizedShortDate(
  DateTime date,
  AppLocalizations strings, {
  bool year = false,
}) {
  initializeDateFormatting();
  return (year
          ? DateFormat.yMMMd(strings.localeName)
          : DateFormat.MMMd(strings.localeName))
      .format(date);
}

String localizedYear(int year, AppLocalizations strings) {
  initializeDateFormatting();
  return DateFormat.y(strings.localeName).format(DateTime(year));
}

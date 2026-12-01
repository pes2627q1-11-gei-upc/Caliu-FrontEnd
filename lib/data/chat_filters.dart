import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';

import 'chat_dates.dart';

/// Filtres que l'assistent ha interpretat del missatge (H.U #12, tasca #138).
///
/// Arriben al camp `filters` de `POST /chat/messages` (null si no n'hi ha cap).
/// Tots els camps són opcionals: el que no es reconeix s'ignora.
class ChatFilters {
  const ChatFilters({
    this.from,
    this.to,
    this.timeOfDay,
    this.categories = const [],
    this.audience,
    this.maxPrice,
    this.municipality,
    this.comarca,
    this.datePassed = false,
  });

  final DateTime? from;
  final DateTime? to;

  /// `mati`, `migdia`, `tarda`, `vespre` o `nit`.
  final String? timeOfDay;
  final List<String> categories;

  /// `familiar` o `infantil`.
  final String? audience;

  /// 0 = només gratuïts.
  final double? maxPrice;
  final String? municipality;
  final String? comarca;

  /// La data demanada ja ha passat.
  final bool datePassed;

  /// Null si el JSON no és un objecte o no conté cap filtre.
  static ChatFilters? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;

    DateTime? date(Object? value) =>
        value is String ? DateTime.tryParse(value) : null;
    String? text(Object? value) =>
        value is String && value.trim().isNotEmpty ? value.trim() : null;

    final categories = json['categories'];
    final price = json['maxPrice'];
    final filters = ChatFilters(
      from: date(json['from']),
      to: date(json['to']),
      timeOfDay: text(json['timeOfDay']),
      categories: categories is List
          ? categories.whereType<String>().where((c) => c.isNotEmpty).toList()
          : const [],
      audience: text(json['audience']),
      maxPrice: price is num ? price.toDouble() : null,
      municipality: text(json['municipality']),
      comarca: text(json['comarca']),
      datePassed: json['datePassed'] == true,
    );
    return filters.isEmpty ? null : filters;
  }

  bool get isEmpty =>
      from == null &&
      to == null &&
      timeOfDay == null &&
      categories.isEmpty &&
      audience == null &&
      maxPrice == null &&
      municipality == null &&
      comarca == null &&
      !datePassed;

  /// Etiquetes curtes per mostrar sota la resposta, p. ex.
  /// `[Avui, Tarda, Infantil, Gratuït, Girona]`.
  List<String> labels(DateTime now, {AppLocalizations? strings}) {
    strings ??= defaultAppLocalizations;
    return [
      ?_dateLabel(now, strings),
      if (timeOfDay case final slot?)
        switch (slot) {
          'mati' => strings.chatMorning,
          'migdia' => strings.chatMidday,
          'tarda' => strings.chatAfternoon,
          'vespre' => strings.chatEvening,
          'nit' => strings.chatNight,
          _ => _capitalize(slot),
        },
      ...categories,
      if (audience case final value?)
        switch (value) {
          'familiar' => strings.chatFamily,
          'infantil' => strings.chatChildren,
          _ => _capitalize(value),
        },
      ?_priceLabel(strings),
      ?municipality,
      if (municipality == null) ?comarca,
    ];
  }

  String? _dateLabel(DateTime now, AppLocalizations strings) {
    if (datePassed) return strings.chatDatePassed;
    final start = from?.toLocal();
    if (start == null) return null;
    final end = to?.toLocal() ?? start;
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    if (!endDay.isAfter(startDay))
      return chatDayLabel(start, now, strings: strings);
    if (_isWeekend(startDay, endDay)) return strings.chatWeekend;
    return strings.chatDateRange(
      chatDayMonth(start, strings: strings),
      chatDayMonth(end, strings: strings),
    );
  }

  String? _priceLabel(AppLocalizations strings) {
    final price = maxPrice;
    if (price == null) return null;
    if (price == 0) return strings.chatFree;
    final amount = localizedNumber(
      price,
      strings,
      decimals: price == price.roundToDouble() ? 0 : 2,
    );
    return strings.chatPriceUpTo(amount);
  }

  static bool _isWeekend(DateTime startDay, DateTime endDay) =>
      startDay.weekday == DateTime.saturday &&
      endDay.difference(startDay).inDays == 1;

  static String _capitalize(String value) =>
      value[0].toUpperCase() + value.substring(1);
}

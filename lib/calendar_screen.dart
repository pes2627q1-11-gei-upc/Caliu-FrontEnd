import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'data/calendar_api.dart';
import 'data/calendar_dates.dart';
import 'data/event.dart';
import 'data/locale_controller.dart';
import 'event_detail_screen.dart';
import 'l10n/app_localizations.dart';
import 'login_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/centered_message.dart';
import 'widgets/event_list_tile.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.api, this.now, this.loginBuilder});

  final CalendarApi? api;
  final DateTime? now;
  final WidgetBuilder? loginBuilder;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final CalendarApi _api = widget.api ?? CalendarApi();
  late final DateTime _today = madridCalendarDay(widget.now ?? DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);
  late DateTime _selectedDay = _today;
  Map<DateTime, List<Event>> _days = {};
  Map<String, Set<CalendarEventSource>> _sources = {};
  CalendarApiException? _error;
  bool _loading = true;
  int _requestId = 0;

  final LocaleController _locales = LocaleController.shared;

  @override
  void initState() {
    super.initState();
    _locales.addListener(_localeChanged);
    initializeDateFormatting();
    _load();
  }

  @override
  void dispose() {
    _locales.removeListener(_localeChanged);
    if (widget.api == null) _api.close();
    super.dispose();
  }

  void _localeChanged() {
    if (!mounted) return;
    _load();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    final month = _month;
    setState(() {
      _loading = true;
      _error = null;
      _days = {};
      _sources = {};
    });
    try {
      final events = await _api.fetchEvents(
        from: month,
        to: DateTime(month.year, month.month + 1),
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _days = calendarEventsByDay(
          events.map((item) => item.event).toList(),
          month,
        );
        _sources = {for (final item in events) item.event.id: item.sources};
        _loading = false;
      });
    } on CalendarApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _changeMonth(int offset) {
    setState(() {
      _month = DateTime(_month.year, _month.month + offset);
      _selectedDay = _month;
    });
    _load();
  }

  Future<void> _login() async {
    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder:
            widget.loginBuilder ??
            (_) =>
                LoginScreen(notice: AppLocalizations.of(context).calendarLogin),
      ),
    );
    if (loggedIn == true && mounted) await _load();
  }

  Future<void> _openDetail(Event event) async {
    // El calendari només retorna títol i dates: la fitxa carrega la resta.
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: event.id)),
    );
    // La fitxa pot haver canviat els preferits o «Hi aniré».
    if (mounted) await _load();
  }

  String _eventSource(Event event, AppLocalizations strings) {
    final sources = _sources[event.id];
    if (sources?.length == 1) {
      return sources!.contains(CalendarEventSource.favorite)
          ? strings.publicFavoritesTitle
          : strings.profileGoingTab;
    }
    return strings.calendarEventSource;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Text(strings.calendarTitle),
        actions: [
          IconButton(
            tooltip: strings.profileCheckAgain,
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  key: const Key('calendar-previous-month'),
                  tooltip: material.previousMonthTooltip,
                  onPressed: () => _changeMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    material.formatMonthYear(_month),
                    key: const Key('calendar-month'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  key: const Key('calendar-next-month'),
                  tooltip: material.nextMonthTooltip,
                  onPressed: () => _changeMonth(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Expanded(child: _body(strings, material)),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations strings, MaterialLocalizations material) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error case final error?) {
      return CenteredMessage(
        icon: error.isUnauthorized ? Icons.lock_outline : Icons.cloud_off,
        title: error.isUnauthorized
            ? strings.calendarLogin
            : strings.calendarLoadError,
        action: FilledButton(
          onPressed: error.isUnauthorized ? _login : _load,
          child: Text(
            error.isUnauthorized
                ? strings.activitySignIn
                : strings.activityRetry,
          ),
        ),
      );
    }
    final firstWeekday = material.firstDayOfWeekIndex;
    final offset = (_month.weekday - firstWeekday) % 7;
    final dayCount = DateTime(_month.year, _month.month + 1, 0).day;
    final cellCount = ((offset + dayCount + 6) ~/ 7) * 7;
    final events = _days[_selectedDay] ?? const <Event>[];
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: List.generate(7, (index) {
              // El 7 de gener de 2024 era diumenge (índex 0 a Material).
              final date = DateTime(2024, 1, 7 + (firstWeekday + index) % 7);
              return Expanded(
                child: Semantics(
                  container: true,
                  label: DateFormat.EEEE(strings.localeName).format(date),
                  excludeSemantics: true,
                  child: Text(
                    DateFormat.E(strings.localeName).format(date),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: (MediaQuery.textScalerOf(context).scale(16) + 30)
                  .clamp(52, double.infinity),
            ),
            itemCount: cellCount,
            itemBuilder: (_, index) {
              final dayNumber = index - offset + 1;
              if (dayNumber < 1 || dayNumber > dayCount) {
                return const SizedBox.shrink();
              }
              final day = DateTime(_month.year, _month.month, dayNumber);
              final count = _days[day]?.length ?? 0;
              final selected = day == _selectedDay;
              return Semantics(
                button: true,
                selected: selected,
                label:
                    '${material.formatFullDate(day)}, ${strings.calendarEventCount(count)}',
                onTap: () => setState(() => _selectedDay = day),
                excludeSemantics: true,
                child: InkWell(
                  key: ValueKey('calendar-day-${calendarDateKey(day)}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _selectedDay = day),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: selected ? CaliuColors.maroon : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: day == _today
                          ? Border.all(color: CaliuColors.maroon)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayNumber',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 14,
                            color: selected
                                ? Colors.white
                                : CaliuColors.maroonDeep,
                          ),
                        ),
                        const SizedBox(height: 3),
                        SizedBox(
                          width: 6,
                          height: 6,
                          child: count == 0
                              ? null
                              : DecoratedBox(
                                  key: ValueKey(
                                    'calendar-marker-${calendarDateKey(day)}',
                                  ),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: selected
                                        ? Colors.white
                                        : CaliuColors.red,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            material.formatFullDate(_selectedDay),
            key: const Key('calendar-selected-day'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (events.isEmpty)
            Text(
              _days.isEmpty
                  ? strings.calendarEmptyMonth
                  : strings.calendarEmptyDay,
            ),
          for (final event in events)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: EventListTile(
                event: event,
                subtitle: _eventSource(event, strings),
                onTap: () => _openDetail(event),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/event_label_texts.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/event.dart';
import 'data/event_chat_api.dart';
import 'data/event_mobility.dart';
import 'data/event_sharing.dart';
import 'data/event_when.dart';
import 'data/events_api.dart';
import 'data/favorite_alerts_controller.dart';
import 'data/favorites_controller.dart';
import 'data/going_controller.dart';
import 'data/locale_controller.dart';
import 'map_view.dart';
import 'theme/caliu_colors.dart';
import 'widgets/alerts_toggle_button.dart';
import 'widgets/caliu_chip.dart';
import 'widgets/check_in_button.dart';
import 'widgets/event_chat_button.dart';
import 'widgets/event_mobility_section.dart';
import 'widgets/finished_badge.dart';
import 'widgets/favorite_button.dart';
import 'widgets/going_button.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.eventId,
    this.initialEvent,
    this.api,
    this.localeController,
    this.favorites,
    this.alerts,
    this.going,
    this.chatApi,
    this.showAlerts = favoriteAlertsAvailable,
    this.mobilityApi,
    this.shareEvent = shareEventText,
    this.now,
    this.openChat = false,
  });

  final String eventId;
  final Event? initialEvent;

  /// Per als tests; per defecte, [EventsApi] amb l'idioma de l'app.
  final EventsApi? api;

  /// Per defecte, [LocaleController.shared].
  final LocaleController? localeController;

  /// Per defecte, [FavoritesController.shared].
  final FavoritesController? favorites;

  /// Per defecte, [FavoriteAlertsController.shared].
  final FavoriteAlertsController? alerts;

  /// «Hi aniré» (H.U #17). Per defecte, [GoingController.shared].
  final GoingController? going;

  /// Xat de l'esdeveniment (H.U #63). Per defecte, [createEventChatApi].
  final EventChatApi? chatApi;

  /// Mostrar la campana d'alertes. Per defecte, només si les notificacions
  /// ja funcionen ([favoriteAlertsAvailable]).
  final bool showAlerts;

  final ShareEventText shareEvent;

  /// Mobilitat sostenible de WayGo. Per defecte, el backend configurat.
  final EventMobilityApi? mobilityApi;

  /// Per als tests; per defecte, l'hora actual.
  final DateTime? now;

  /// Entrar al xat en obrir la fitxa, com si es toqués «Xat» (#401): ho fa la
  /// notificació d'un missatge nou.
  final bool openChat;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late final EventsApi _api = widget.api ?? EventsApi();
  late final LocaleController _locales =
      widget.localeController ?? LocaleController.shared;

  late Event? _event = widget.initialEvent;

  /// [EventDetailScreen.openChat] pendent: es fa servir un sol cop, encara que
  /// la fitxa es torni a carregar.
  late bool _pendingChat = widget.openChat;
  bool _loading = true;
  String? _error;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _locales.addListener(_localeChanged);
    _load();
  }

  @override
  void dispose() {
    _locales.removeListener(_localeChanged);
    super.dispose();
  }

  void _localeChanged() {
    if (!mounted) return;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _event == null;
      _error = null;
    });

    try {
      final fresh = await _api.fetchById(widget.eventId);
      if (!mounted) return;
      setState(() {
        _event = fresh;
        _loading = false;
      });
    } on EventsApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_event == null) _error = e.message;
      });
      if (_event != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              localizeMessage(AppLocalizations.of(context), e.message),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_event == null) _error = 'i18n.eventLoadError';
      });
    }
  }

  String? _priceLabel(Event event) {
    if (event.price == null) return null;
    if (event.price == 0) return AppLocalizations.of(context).eventFree;
    return NumberFormat.currency(
      locale: AppLocalizations.of(context).localeName,
      symbol: '€',
      decimalDigits: event.price! % 1 == 0 ? 0 : 2,
    ).format(event.price);
  }

  Future<void> _shareEvent(Event event, BuildContext buttonContext) async {
    if (_sharing) return;
    _sharing = true;
    try {
      final box = buttonContext.findRenderObject() as RenderBox;
      await widget.shareEvent(
        formatEventShareText(event, AppLocalizations.of(context)),
        box.localToGlobal(Offset.zero) & box.size,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizeMessage(
              AppLocalizations.of(context),
              'i18n.eventShareError',
            ),
          ),
        ),
      );
    } finally {
      _sharing = false;
    }
  }

  Future<void> _openOfficialUrl(String rawUrl) async {
    var value = rawUrl.trim();
    if (value.isEmpty) return;

    if (!value.startsWith('http://') && !value.startsWith('https://')) {
      value = 'https://$value';
    }

    final uri = Uri.tryParse(value);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).eventInvalidOfficialUrl),
        ),
      );
      return;
    }

    await _launchExternalUrl(
      uri,
      AppLocalizations.of(context).eventOpenUrlError,
    );
  }

  Future<void> _openRoute(Event event) async {
    final uri = event.googleMapsDirectionsUri;
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).eventLocationUnavailable),
        ),
      );
      return;
    }

    await _launchExternalUrl(uri, AppLocalizations.of(context).eventRouteError);
  }

  Future<void> _launchExternalUrl(Uri uri, String errorMessage) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // El dispositiu no ha pogut obrir l'enllaç.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(errorMessage)));
  }

  /// Es crida només en construir el botó «Xat», un cop hi ha l'esdeveniment.
  bool _takePendingChat() {
    final pending = _pendingChat;
    _pendingChat = false;
    return pending;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _event == null) {
      return const Scaffold(
        backgroundColor: CaliuColors.beige,
        body: Center(child: CircularProgressIndicator(color: CaliuColors.red)),
      );
    }

    if (_error != null && _event == null) {
      return Scaffold(
        backgroundColor: CaliuColors.beige,
        appBar: AppBar(
          backgroundColor: CaliuColors.maroon,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  localizeMessage(AppLocalizations.of(context), _error!),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _load,
                  style: FilledButton.styleFrom(
                    backgroundColor: CaliuColors.red,
                  ),
                  child: Text(AppLocalizations.of(context).eventRetry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final event = _event!;
    final strings = AppLocalizations.of(context);
    final categoryLabel = event.categories.isNotEmpty
        ? eventLabels(event.categories, strings).join(' | ').toUpperCase()
        : null;
    final chips = eventLabels([...event.categories, ...event.tags], strings);
    final price = _priceLabel(event);
    final place = event.placeLine;
    final now = widget.now ?? DateTime.now();
    // Esdeveniment acabat (#288): s'avisa i s'amaguen les accions que ja no
    // tenen sentit (alertes, afegir al calendari; «Hi aniré» ja s'amaga sol).
    final finished = eventHasEnded(event, now);
    // Mateixa franja que el backend (#397): sense una fi vàlida, el botó surt
    // fins al final del dia en què comença.
    final closesAt = checkInClosesAt(event);
    final canCheckIn = closesAt == null
        ? event.archivedAt == null
        : closesAt.isAfter(now);
    final calendarUri = finished
        ? null
        : event.googleCalendarUri(
            now: now,
            strings: AppLocalizations.of(context),
          );

    return Scaffold(
      backgroundColor: CaliuColors.beige,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    children: [
                      SizedBox(
                        height: 280,
                        width: double.infinity,
                        child: event.imageUrl != null
                            ? Image.network(
                                event.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _imagePlaceholder(),
                              )
                            : _imagePlaceholder(),
                      ),
                      Positioned(
                        top: MediaQuery.paddingOf(context).top + 8,
                        left: 12,
                        child: _roundIconButton(
                          icon: Icons.arrow_back,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      Positioned(
                        top: MediaQuery.paddingOf(context).top + 8,
                        right: 12,
                        child: Row(
                          children: [
                            // Campana d'alertes: només si és un preferit.
                            ListenableBuilder(
                              listenable:
                                  widget.favorites ??
                                  FavoritesController.shared,
                              builder: (context, _) {
                                final favorites =
                                    widget.favorites ??
                                    FavoritesController.shared;
                                if (!widget.showAlerts ||
                                    finished ||
                                    !favorites.isFavorite(event.id)) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Material(
                                    color: Colors.black45,
                                    shape: const CircleBorder(),
                                    child: AlertsToggleButton(
                                      event: event,
                                      alerts: widget.alerts,
                                      favorites: favorites,
                                      color: Colors.white70,
                                      activeColor: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                );
                              },
                            ),
                            Builder(
                              builder: (buttonContext) => Tooltip(
                                message: AppLocalizations.of(context)
                                    .eventShare,
                                child: _roundIconButton(
                                  icon: Icons.share,
                                  onPressed: () =>
                                      _shareEvent(event, buttonContext),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (_loading)
                  const SliverToBoxAdapter(
                    child: LinearProgressIndicator(
                      color: CaliuColors.red,
                      backgroundColor: CaliuColors.beige,
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Transform.translate(
                    offset: const Offset(0, -24),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: CaliuColors.beigeCard,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (categoryLabel != null) ...[
                            Text(
                              categoryLabel,
                              style: const TextStyle(
                                color: CaliuColors.red,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          Text(
                            localizeMessage(
                              AppLocalizations.of(context),
                              event.title,
                            ),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                              color: CaliuColors.maroonDeep,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _infoRow(
                            Icons.schedule,
                            detailWhen(event, AppLocalizations.of(context)),
                          ),
                          if (finished) ...[
                            const SizedBox(height: 10),
                            const _FinishedNotice(),
                          ],
                          const SizedBox(height: 14),
                          GoingButton(
                            event: event,
                            controller: widget.going,
                            now: now,
                          ),
                          if (canCheckIn) CheckInButton(eventId: event.id),
                          EventChatButton(
                            event: event,
                            api: widget.chatApi,
                            autoOpen: _takePendingChat(),
                          ),
                          const SizedBox(height: 6),
                          if (calendarUri != null)
                            TextButton.icon(
                              onPressed: () => _launchExternalUrl(
                                calendarUri,
                                AppLocalizations.of(context).eventCalendarError,
                              ),
                              icon: const Icon(Icons.event_available_outlined),
                              label: Text(
                                AppLocalizations.of(context).eventAddToCalendar,
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: CaliuColors.red,
                              ),
                            ),
                          if (place.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _infoRow(Icons.place_outlined, place),
                          ],
                          if (event.hasLocation)
                            TextButton.icon(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      MapView.forEvent(event: event),
                                ),
                              ),
                              icon: const Icon(Icons.map_outlined),
                              label: Text(
                                AppLocalizations.of(context).eventShowOnMap,
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: CaliuColors.red,
                              ),
                            ),
                          if (price != null) ...[
                            const SizedBox(height: 8),
                            _infoRow(Icons.payments_outlined, price),
                          ],
                          if (chips.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: chips
                                  .map((label) => CaliuChip(label: label))
                                  .toList(),
                            ),
                          ],
                          if (event.description != null &&
                              event.description!.trim().isNotEmpty) ...[
                            const SizedBox(height: 28),
                            Text(
                              AppLocalizations.of(context).eventAbout,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: CaliuColors.maroon,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              event.description!.trim(),
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: CaliuColors.textMuted,
                              ),
                            ),
                          ],
                          // Com arribar-hi (WayGo): s'amaga sola si no hi ha
                          // dades o si WayGo falla; fora de Barcelona ho explica.
                          if (event.hasLocation)
                            EventMobilitySection(
                              eventId: event.id,
                              municipality: event.municipality,
                              api: widget.mobilityApi,
                            ),
                          if (event.url != null &&
                              event.url!.trim().isNotEmpty) ...[
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => _openOfficialUrl(event.url!),
                                icon: const Icon(Icons.open_in_new),
                                label: Text(
                                  AppLocalizations.of(context)
                                      .eventOfficialWebsite,
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: CaliuColors.red,
                                  side: const BorderSide(
                                    color: CaliuColors.red,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: CaliuColors.maroon,
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              12 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Row(
              children: [
                Expanded(
                  child: FavoriteButton(
                    event: event,
                    controller: widget.favorites,
                    showBookmark: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _openRoute(event),
                    style: FilledButton.styleFrom(
                      backgroundColor: CaliuColors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(AppLocalizations.of(context).eventDirections),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: CaliuColors.maroon,
      child: const Center(
        child: Icon(Icons.event, size: 64, color: Colors.white54),
      ),
    );
  }

  Widget _roundIconButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.black45,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: CaliuColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: CaliuColors.textMuted,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

/// Avís de la fitxa quan l'esdeveniment ja ha acabat (tasca #288).
class _FinishedNotice extends StatelessWidget {
  const _FinishedNotice();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const FinishedBadge(),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.of(context).eventFinishedNotice,
            style: const TextStyle(fontSize: 13, color: CaliuColors.textMuted),
          ),
        ),
      ],
    );
  }
}

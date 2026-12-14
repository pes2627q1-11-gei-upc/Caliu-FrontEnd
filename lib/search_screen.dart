import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/localized_formats.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/event_label_texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/avatar_controller.dart';
import 'data/date_range_filter.dart';
import 'data/event.dart';
import 'data/event_count_preview.dart';
import 'data/event_query.dart';
import 'data/events_api.dart';
import 'data/favorites_controller.dart';
import 'data/locale_controller.dart';
import 'data/search_radius.dart';
import 'event_detail_screen.dart';
import 'theme/caliu_colors.dart';
import 'widgets/caliu_search_field.dart';
import 'widgets/event_list_tile.dart';
import 'widgets/favorite_button.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    this.radius,
    this.api,
    this.localeController,
    this.favorites,
    this.avatar,
    this.homeHeader,
    this.onOpenProfile,
    this.initialLocation,
  });

  final SearchRadius? radius;
  final EventsApi? api;

  /// Per defecte, [LocaleController.shared].
  final LocaleController? localeController;

  /// Localitat triada al mapa. Sense valor, conserva la cerca habitual.
  final EventLocation? initialLocation;

  /// Per defecte, [FavoritesController.shared].
  final FavoritesController? favorites;

  /// Foto de perfil. Per defecte, [AvatarController.shared].
  final AvatarController? avatar;

  /// Contingut propi de la pàgina d'Inici (p. ex. les recomanacions) que es
  /// mostra damunt dels resultats. Només el passa la pestanya Inici: la cerca
  /// que s'obre des del mapa no en té. S'amaga quan hi ha una cerca aplicada
  /// (text o filtres) per deixar tot l'espai als resultats.
  final Widget? homeHeader;

  /// Obre la pestanya de perfil existent des de la capçalera d'Inici.
  final VoidCallback? onOpenProfile;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _initialRadiusKm = 5.0;
  static const _selectorMinKm = 1.0;
  static const _selectorMaxKm = 50.0;
  late final EventsApi _api = widget.api ?? EventsApi();
  late final AvatarController _avatar =
      widget.avatar ?? AvatarController.shared;
  late final LocaleController _locales =
      widget.localeController ?? LocaleController.shared;
  late final SearchRadius _radius = widget.radius ?? SearchRadius();
  double _draftRadius = _initialRadiusKm;
  int _request = 0;
  SearchRadius? _editingRadius;
  SearchRadius get _filterRadius => _editingRadius ?? _radius;
  EventCountPreview? _filterPreview;
  final _locationsVersion = ValueNotifier(0);
  List<EventLocation> _locations = [];
  bool _locationsLoaded = false;
  bool _loadingLocations = false;
  String? _locationsError;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _comarcaController = TextEditingController();
  final TextEditingController _municipalityController = TextEditingController();

  final Set<String> _selectedCategories = {};
  DateRangeFilter? _dateFilter;
  List<String> _allCategories = [];

  List<Event> _results = [];
  int _total = 0;
  bool _loading = false;
  bool _loadingCategories = true;
  String? _error;
  bool _searched = false;

  /// Si l'última cerca executada tenia criteris de l'usuari (text o filtres).
  /// El radi no hi compta: per defecte ve de les preferències (#125).
  bool _searchActive = false;

  @override
  void initState() {
    super.initState();
    _comarcaController.text = widget.initialLocation?.comarca ?? '';
    _municipalityController.text = widget.initialLocation?.municipality ?? '';
    _draftRadius = (_radius.radiusKm ?? _initialRadiusKm)
        .clamp(_selectorMinKm, _selectorMaxKm)
        .roundToDouble();
    _radius.addListener(_radiusChanged);
    _locales.addListener(_localeChanged);
    _loadCategories();
    _runSearch();
  }

  void _localeChanged() {
    if (!mounted || !_searched) return;
    _runSearch();
  }

  void _radiusChanged() {
    if (!mounted) return;
    ++_request;
    setState(() {
      if (_radius.radiusKm != null) {
        _draftRadius = _radius.radiusKm!
            .clamp(_selectorMinKm, _selectorMaxKm)
            .roundToDouble();
      }
    });
    _updateFilterPreview();
    if (!_radius.locating) _runSearch();
  }

  void _updateFilterPreview() {
    _filterPreview?.update(
      _filterRadius.locating ? null : _buildQuery(preview: true),
    );
  }

  @override
  void dispose() {
    _editingRadius?.dispose();
    _locationsVersion.dispose();
    _filterPreview?.dispose();
    _locales.removeListener(_localeChanged);
    _radius.removeListener(_radiusChanged);
    if (widget.radius == null) _radius.dispose();
    _searchController.dispose();
    _comarcaController.dispose();
    _municipalityController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _api.fetchCategories();
      if (!mounted) return;
      setState(() {
        _allCategories = categories;
        _loadingCategories = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingCategories = false);
    }
  }

  bool get _hasSearchCriteria =>
      _searchController.text.trim().isNotEmpty ||
      _selectedCategories.isNotEmpty ||
      _comarcaController.text.trim().isNotEmpty ||
      _municipalityController.text.trim().isNotEmpty ||
      _dateFilter != null ||
      _radius.price != null;

  EventQuery _buildQuery({bool preview = false}) {
    final radius = preview ? _filterRadius : _radius;
    final categories = _selectedCategories.toList()..sort();
    final range = _dateFilter?.rangeFor(DateTime.now());
    return EventQuery(
      q: _searchController.text,
      category: categories.isEmpty ? null : categories.join(','),
      comarca: _comarcaController.text,
      municipality: _municipalityController.text,
      price: radius.price,
      lat: radius.center?.latitude,
      lng: radius.center?.longitude,
      radiusKm: radius.radiusKm,
      from: range?.from,
      to: range?.to,
      limit: 40,
    );
  }

  Future<void> _runSearch() async {
    if (_radius.locating) return;
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      _searched = true;
      _searchActive = _hasSearchCriteria;
    });

    try {
      final page = await _api.fetchEvents(_buildQuery());
      if (!mounted || request != _request) return;
      setState(() {
        _results = page.items;
        _total = page.total;
        _loading = false;
      });
    } on EventsApiException catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _error = e.message;
        _results = [];
        _total = 0;
      });
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _error = 'i18n.searchLoadError';
        _results = [];
        _total = 0;
      });
    }
  }

  void _resetFilters() {
    setState(() {
      _selectedCategories.clear();
      _dateFilter = null;
      _comarcaController.clear();
      _municipalityController.clear();
    });
    _filterRadius.clearAll();
  }

  Future<void> _openFilters() async {
    final originalText = _searchController.text;
    final originalComarca = _comarcaController.text;
    final originalMunicipality = _municipalityController.text;
    final originalCategories = Set<String>.of(_selectedCategories);
    final originalDate = _dateFilter;
    final draft = _radius.fork();
    _editingRadius = draft;
    _draftRadius = (draft.radiusKm ?? _initialRadiusKm)
        .clamp(_selectorMinKm, _selectorMaxKm)
        .roundToDouble();
    draft.addListener(_updateFilterPreview);
    if (!_locationsLoaded) _loadLocations();
    final preview = EventCountPreview(_api);
    _filterPreview = preview;
    _updateFilterPreview();
    try {
      final applied = await _showFilters(preview);
      if (!mounted) return;
      if (applied == true) {
        // Una única confirmació notifica la llista i el mapa.
        _radius.adopt(draft);
      } else {
        setState(() {
          _searchController.text = originalText;
          _comarcaController.text = originalComarca;
          _municipalityController.text = originalMunicipality;
          _selectedCategories
            ..clear()
            ..addAll(originalCategories);
          _dateFilter = originalDate;
        });
      }
    } finally {
      draft.removeListener(_updateFilterPreview);
      if (identical(_editingRadius, draft)) _editingRadius = null;
      draft.dispose();
      if (identical(_filterPreview, preview)) _filterPreview = null;
      preview.dispose();
    }
  }

  Future<bool?> _showFilters(EventCountPreview preview) async {
    final route = MaterialPageRoute<bool>(
      builder: (context) => ListenableBuilder(
        listenable: Listenable.merge([
          _filterRadius,
          preview,
          _locationsVersion,
        ]),
        builder: (context, _) => StatefulBuilder(
          builder: (context, setModalState) => Scaffold(
            backgroundColor: CaliuColors.filterBackground,
            appBar: AppBar(
              backgroundColor: CaliuColors.filterBackground,
              foregroundColor: CaliuColors.maroonDeep,
              surfaceTintColor: Colors.transparent,
              centerTitle: true,
              toolbarHeight: 64,
              title: Text(
                AppLocalizations.of(context).searchFilter,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              leading: IconButton(
                tooltip: AppLocalizations.of(context).searchCloseFilters,
                onPressed: () => Navigator.pop(context, false),
                icon: const Icon(Icons.close),
                style: IconButton.styleFrom(backgroundColor: Colors.white),
              ),
              actions: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: TextButton(
                    onPressed: () => setModalState(() {
                      _draftRadius = _initialRadiusKm;
                      _searchController.clear();
                      _resetFilters();
                    }),
                    child: FittedBox(
                      child: Text(
                        AppLocalizations.of(context).searchReset,
                        style: const TextStyle(color: CaliuColors.red),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(top: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: CaliuColors.filterAccent.withValues(
                                      alpha: 0.12,
                                    ),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: SearchBar(
                                elevation: const WidgetStatePropertyAll(0),
                                backgroundColor: const WidgetStatePropertyAll(
                                  Colors.white,
                                ),
                                surfaceTintColor: const WidgetStatePropertyAll(
                                  Colors.transparent,
                                ),
                                shape: WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    side: const BorderSide(
                                      color: CaliuColors.filterBorder,
                                    ),
                                  ),
                                ),
                                padding: const WidgetStatePropertyAll(
                                  EdgeInsets.symmetric(horizontal: 16),
                                ),
                                controller: _searchController,
                                hintText: AppLocalizations.of(context)
                                    .searchHint,
                                leading: const Icon(
                                  Icons.search,
                                  color: CaliuColors.maroonAccent,
                                ),
                                onChanged: (_) {
                                  setModalState(() {});
                                  _updateFilterPreview();
                                },
                                trailing: [
                                  IconButton(
                                    tooltip: AppLocalizations.of(context)
                                        .searchClear,
                                    icon: const Icon(
                                      Icons.cancel_outlined,
                                      color: CaliuColors.maroonAccent,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setModalState(() {});
                                      _updateFilterPreview();
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 28),
                            Text(
                              AppLocalizations.of(context).searchCategories,
                              style: const TextStyle(
                                color: CaliuColors.red,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (_loadingCategories)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _allCategories.map((category) {
                                  final selected = _selectedCategories.contains(
                                    category,
                                  );
                                  return FilterChip(
                                    label: Text(
                                      eventLabel(
                                        category,
                                        AppLocalizations.of(context),
                                      ),
                                    ),
                                    showCheckmark: false,
                                    avatar: selected
                                        ? const DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: CaliuColors.filterField,
                                              shape: BoxShape.circle,
                                            ),
                                            child: SizedBox(
                                              width: 6,
                                              height: 6,
                                            ),
                                          )
                                        : null,
                                    avatarBoxConstraints:
                                        const BoxConstraints.tightFor(
                                          width: 8,
                                          height: 8,
                                        ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    labelPadding: EdgeInsets.only(
                                      left: selected ? 8 : 0,
                                    ),
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    elevation: 0,
                                    pressElevation: 0,
                                    surfaceTintColor: Colors.transparent,
                                    selected: selected,
                                    onSelected: (value) {
                                      setModalState(() {
                                        if (value) {
                                          _selectedCategories.add(category);
                                        } else {
                                          _selectedCategories.remove(category);
                                        }
                                      });
                                      _updateFilterPreview();
                                    },
                                    selectedColor: CaliuColors.red,
                                    checkmarkColor: Colors.white,
                                    labelStyle: TextStyle(
                                      color: selected
                                          ? CaliuColors.filterField
                                          : CaliuColors.maroonDeep,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    backgroundColor: Colors.white,
                                    side: BorderSide(
                                      color: selected
                                          ? CaliuColors.red
                                          : CaliuColors.filterBorder,
                                    ),
                                  );
                                }).toList(),
                              ),
                            const SizedBox(height: 20),
                            _buildRadiusFilter(setModalState),
                            _buildFilterDates(setModalState),
                            const SizedBox(height: 20),
                            _buildLocations(setModalState),
                            const SizedBox(height: 20),
                            _buildPriceFilter(setModalState),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 24),
                    _buildApplyFiltersButton(context, preview),
                    if (preview.error != null)
                      Text(
                        localizeMessage(
                          AppLocalizations.of(context),
                          preview.error!,
                        ),
                        style: const TextStyle(color: CaliuColors.red),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final result = await Navigator.of(context, rootNavigator: true).push(route);
    // Manté vius els notificadors fins que s'ha desmuntat la ruta de sortida.
    await route.completed;
    return result;
  }

  Future<void> _loadLocations() async {
    if (_loadingLocations) return;
    _loadingLocations = true;
    _locationsError = null;
    _locationsVersion.value++;
    try {
      final locations = await _api.fetchLocations();
      if (!mounted) return;
      _locations = locations;
      _locationsLoaded = true;
    } catch (_) {
      if (!mounted) return;
      _locationsError = 'i18n.searchLocationsError';
    }
    if (!mounted) return;
    _loadingLocations = false;
    _locationsVersion.value++;
  }

  Widget _buildLocations(StateSetter setModalState) {
    final comarques =
        _locations
            .map((row) => row.comarca)
            .where((name) => name.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final municipis =
        _locations
            .where(
              (row) =>
                  _comarcaController.text.isEmpty ||
                  row.comarca == _comarcaController.text,
            )
            .map((row) => row.municipality)
            .where((name) => name.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    Widget selector(
      String label,
      TextEditingController controller,
      List<String> options,
    ) {
      final isComarca = identical(controller, _comarcaController);
      // Conserva un filtre guardat encara que ja no surti al catàleg.
      final selected = controller.text;
      final availableOptions = [
        if (selected.isNotEmpty && !options.contains(selected)) selected,
        ...options,
      ];
      return DropdownButtonFormField<String>(
        key: ValueKey('$label-${controller.text}'),
        initialValue: controller.text,
        isExpanded: true,
        dropdownColor: Colors.white,
        style: const TextStyle(color: CaliuColors.maroonDeep, fontSize: 16),
        iconEnabledColor: CaliuColors.maroonDeep,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: CaliuColors.maroonDeep),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: CaliuColors.filterBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: CaliuColors.red, width: 2),
          ),
        ),
        items: [
          DropdownMenuItem(
            value: '',
            child: Text(
              isComarca
                  ? AppLocalizations.of(context).searchAllCounties
                  : AppLocalizations.of(context).searchAllMunicipalities,
            ),
          ),
          ...availableOptions.map(
            (name) => DropdownMenuItem(value: name, child: Text(name)),
          ),
        ],
        onChanged: !_locationsLoaded || _loadingLocations
            ? null
            : (value) {
                setModalState(() {
                  controller.text = value ?? '';
                  if (isComarca) _municipalityController.clear();
                });
                _updateFilterPreview();
              },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        selector(
          AppLocalizations.of(context).searchCounty,
          _comarcaController,
          comarques,
        ),
        const SizedBox(height: 16),
        selector(
          AppLocalizations.of(context).searchMunicipality,
          _municipalityController,
          municipis,
        ),
        if (_locationsLoaded && _locations.isEmpty)
          Text(
            AppLocalizations.of(context).searchNoLocations,
            style: const TextStyle(color: CaliuColors.maroonDeep),
          ),
        if (_loadingLocations)
          const Padding(
            padding: EdgeInsets.all(12),
            child: LinearProgressIndicator(),
          ),
        if (_locationsError != null) ...[
          Text(
            localizeMessage(AppLocalizations.of(context), _locationsError!),
            style: const TextStyle(color: CaliuColors.red),
          ),
          TextButton(
            onPressed: _loadLocations,
            child: Text(AppLocalizations.of(context).searchReloadLocations),
          ),
        ],
      ],
    );
  }

  Widget _buildPriceFilter(StateSetter setModalState) {
    Widget option(String label, String? value) {
      final selected = _filterRadius.price == value;
      return FilterChip(
        key: ValueKey('price-filter-$label'),
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) {
          setModalState(() => _filterRadius.updatePrice(value));
          _updateFilterPreview();
        },
        selectedColor: CaliuColors.red,
        labelStyle: TextStyle(
          color: selected ? CaliuColors.filterField : CaliuColors.maroonDeep,
          fontWeight: FontWeight.w600,
        ),
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected ? CaliuColors.red : CaliuColors.filterBorder,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).searchPrice,
          style: const TextStyle(
            color: CaliuColors.red,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            option(AppLocalizations.of(context).searchAnyPrice, null),
            option(
              AppLocalizations.of(context).searchFree,
              EventPriceFilter.free,
            ),
            option(
              AppLocalizations.of(context).searchPaid,
              EventPriceFilter.paid,
            ),
          ],
        ),
      ],
    );
  }

  String _dateFilterLabel(DateRangeFilter filter) => switch (filter) {
    DateRangeFilter.today => AppLocalizations.of(context).searchToday,
    DateRangeFilter.tomorrow => AppLocalizations.of(context).searchTomorrow,
    DateRangeFilter.weekend => AppLocalizations.of(context).searchWeekend,
  };

  Widget _buildFilterDates(StateSetter setModalState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).searchDateTime,
          style: const TextStyle(
            color: CaliuColors.red,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: 12,
            runSpacing: 12,
            children: DateRangeFilter.values.map((filter) {
              final selected = _dateFilter == filter;
              return SizedBox(
                width: (constraints.maxWidth - 12) / 2,
                child: Material(
                  color: selected ? CaliuColors.red : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      setModalState(
                        () => _dateFilter = selected ? null : filter,
                      );
                      _updateFilterPreview();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 20,
                            color: selected ? Colors.white : CaliuColors.maroon,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _dateFilterLabel(filter),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : CaliuColors.maroonDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const Divider(height: 40),
      ],
    );
  }

  Widget _buildApplyFiltersButton(
    BuildContext context,
    EventCountPreview preview,
  ) {
    final count = preview.loading
        ? AppLocalizations.of(context).searchCounting
        : preview.error != null
        ? AppLocalizations.of(context).searchUnavailable
        : AppLocalizations.of(context).searchEventCount(preview.total ?? 0);
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: _filterRadius.locating
            ? null
            : () => Navigator.pop(context, true),
        style: FilledButton.styleFrom(
          backgroundColor: CaliuColors.red,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context).searchApply,
                maxLines: 1,
                softWrap: false,
              ),
              const SizedBox(width: 20),
              Text(
                count,
                key: const ValueKey('filter-result-count'),
                maxLines: 1,
                softWrap: false,
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadiusFilter(StateSetter setModalState) {
    String distance(double km) =>
        AppLocalizations.of(context)
            .eventKilometers(localizedNumber(km, AppLocalizations.of(context)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 32),
        Row(
          children: [
            Expanded(
              child: Text(
                AppLocalizations.of(context).searchRadius,
                style: const TextStyle(
                  color: CaliuColors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              distance(_draftRadius),
              style: const TextStyle(
                color: CaliuColors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context)
              .copyWith(showValueIndicator: ShowValueIndicator.never),
          child: Slider(
            min: _selectorMinKm,
            max: _selectorMaxKm,
            divisions: 49,
            value: _draftRadius,
            activeColor: CaliuColors.red,
            onChanged: _filterRadius.locating
                ? null
                : (value) {
                    setModalState(() => _draftRadius = value.roundToDouble());
                  },
            onChangeEnd: _filterRadius.locating
                ? null
                : (value) => _filterRadius.apply(value.roundToDouble()),
          ),
        ),
        if (_filterRadius.locating)
          Text(AppLocalizations.of(context).searchLocating),
        if (_filterRadius.radiusKm != null || _filterRadius.locating)
          TextButton(
            onPressed: _filterRadius.clear,
            child: Text(AppLocalizations.of(context).searchRemoveRadius),
          ),
        if (_filterRadius.error != null)
          Text(
            localizeMessage(AppLocalizations.of(context), _filterRadius.error!),
            style: const TextStyle(color: CaliuColors.red),
          ),
        const Divider(height: 32),
      ],
    );
  }

  void _selectDateFilter(DateRangeFilter filter) {
    setState(() {
      _dateFilter = _dateFilter == filter ? null : filter;
    });
    _runSearch();
  }

  Widget _buildDateChips() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: DateRangeFilter.values.map((filter) {
          final selected = _dateFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(_dateFilterLabel(filter)),
              selected: selected,
              onSelected: _loading ? null : (_) => _selectDateFilter(filter),
              selectedColor: CaliuColors.red,
              showCheckmark: false,
              labelStyle: TextStyle(
                color: selected ? Colors.white : CaliuColors.maroonDeep,
                fontWeight: FontWeight.w600,
              ),
              backgroundColor: Colors.white,
              side: BorderSide(
                color: selected
                    ? CaliuColors.red
                    : CaliuColors.maroon.withValues(alpha: 0.3),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _openDetail(Event event) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(
          eventId: event.id,
          initialEvent: event,
          favorites: widget.favorites,
        ),
      ),
    );
  }

  Widget _buildSearchBar({bool home = false}) {
    final activeFilters =
        _selectedCategories.length +
        (_comarcaController.text.trim().isEmpty ? 0 : 1) +
        (_municipalityController.text.trim().isEmpty ? 0 : 1) +
        (_radius.radiusKm == null ? 0 : 1) +
        (_radius.price == null ? 0 : 1);

    return SearchBar(
      controller: _searchController,
      hintText: home
          ? AppLocalizations.of(context).homeSearchHint
          : AppLocalizations.of(context).searchHint,
      backgroundColor: home
          ? const WidgetStatePropertyAll(CaliuSearchFieldStyle.backgroundColor)
          : null,
      elevation: home ? const WidgetStatePropertyAll(0) : null,
      shape: home
          ? const WidgetStatePropertyAll(CaliuSearchFieldStyle.shape)
          : null,
      side: home
          ? const WidgetStatePropertyAll(CaliuSearchFieldStyle.borderSide)
          : null,
      textStyle: home
          ? const WidgetStatePropertyAll(CaliuSearchFieldStyle.textStyle)
          : null,
      hintStyle: home
          ? WidgetStatePropertyAll(CaliuSearchFieldStyle.hintStyle)
          : null,
      leading: home ? CaliuSearchFieldStyle.leading : const Icon(Icons.search),
      trailing: [
        if (_searchController.text.isNotEmpty)
          IconButton(
            color: home ? CaliuSearchFieldStyle.foregroundColor : null,
            tooltip: home ? AppLocalizations.of(context).homeClearSearch : null,
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              setState(() {});
              _runSearch();
            },
          ),
        IconButton(
          color: home ? CaliuSearchFieldStyle.foregroundColor : null,
          tooltip: AppLocalizations.of(context).searchFilters,
          onPressed: _openFilters,
          icon: Badge(
            isLabelVisible: activeFilters > 0,
            label: Text(
              localizedNumber(activeFilters, AppLocalizations.of(context)),
            ),
            child: const Icon(Icons.tune),
          ),
        ),
      ],
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) => _runSearch(),
    );
  }

  PreferredSizeWidget _buildHomeAppBar() {
    final strings = AppLocalizations.of(context);
    // AppBar posa la SafeArea dins del fons, que també cobreix la status bar.
    return AppBar(
      backgroundColor: CaliuColors.maroonDeep,
      foregroundColor: CaliuColors.beige,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      automaticallyImplyLeading: false,
      toolbarHeight: 80,
      titleSpacing: 20,
      title: Row(
        children: [
          Image.asset(
            'assets/logo-mark.png',
            width: 28,
            height: 40,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 14),
          Flexible(
            child: Text(
              strings.appTitle,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: ListenableBuilder(
            listenable: _avatar,
            builder: (context, _) {
              final bytes = _avatar.bytes;
              return IconButton(
                key: const ValueKey('home-profile-button'),
                tooltip: strings.homeOpenProfile,
                onPressed: widget.onOpenProfile,
                style: IconButton.styleFrom(
                  fixedSize: const Size(48, 48),
                  padding: bytes != null ? const EdgeInsets.all(2) : null,
                  backgroundColor: CaliuColors.red,
                  foregroundColor: CaliuColors.amber,
                  side: const BorderSide(color: CaliuColors.redSoft, width: 2),
                  shape: const CircleBorder(),
                ),
                icon: bytes != null
                    ? ClipOval(
                        child: Image.memory(
                          bytes,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(Icons.person_outline),
              );
            },
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: _buildSearchBar(home: true),
            ),
            const SizedBox(
              height: 4,
              width: double.infinity,
              child: ColoredBox(color: CaliuColors.red),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: widget.homeHeader != null
          ? _buildHomeAppBar()
          : AppBar(
              backgroundColor: CaliuColors.maroon,
              foregroundColor: Colors.white,
              title: Text(AppLocalizations.of(context).searchTitle),
            ),
      body: Column(
        children: [
          if (widget.homeHeader == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: _buildSearchBar(),
            ),
          _buildDateChips(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _loading
                        ? AppLocalizations.of(context).searchSearching
                        : _searched
                        ? AppLocalizations.of(context).searchEventCount(_total)
                        : '',
                    style: const TextStyle(
                      color: CaliuColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _loading || _radius.locating ? null : _runSearch,
                  child: Text(AppLocalizations.of(context).searchSubmit),
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.homeHeader == null ? _buildBody() : _buildHomeBody(),
          ),
        ],
      ),
    );
  }

  /// Inici: la capçalera (recomanacions) i els resultats fan scroll junts,
  /// perquè el carrusel no robi espai fix a la llista. Amb una cerca aplicada
  /// la capçalera s'amaga, però es manté muntada per no perdre'n l'estat ni
  /// tornar-la a carregar en esborrar la cerca.
  Widget _buildHomeBody() {
    return CustomScrollView(
      key: const ValueKey('search-home-body'),
      slivers: [
        SliverToBoxAdapter(
          child: Visibility(
            key: const ValueKey('search-home-header'),
            visible: !_searchActive,
            maintainState: true,
            child: widget.homeHeader!,
          ),
        ),
        if (!_loading && _error == null && _results.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: SliverList.separated(
              itemCount: _results.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _resultTile(_results[index]),
            ),
          )
        else
          // Carregant, error o sense resultats: el mateix missatge de sempre.
          SliverFillRemaining(hasScrollBody: false, child: _buildBody()),
      ],
    );
  }

  Widget _resultTile(Event event) {
    return EventListTile(
      event: event,
      subtitle: eventListSubtitle(event, strings: AppLocalizations.of(context)),
      onTap: () => _openDetail(event),
      trailing: FavoriteButton(event: event, controller: widget.favorites),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                localizeMessage(AppLocalizations.of(context), _error!),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _runSearch,
                style: FilledButton.styleFrom(backgroundColor: CaliuColors.red),
                child: Text(AppLocalizations.of(context).searchRetry),
              ),
            ],
          ),
        ),
      );
    }

    if (_results.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context).searchEmpty,
          style: const TextStyle(color: CaliuColors.textMuted),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: _results.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _resultTile(_results[index]),
    );
  }
}

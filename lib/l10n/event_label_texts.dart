import 'app_localizations.dart';

/// Comparison key of a category or tag: lowercase, without accents,
/// with a straight apostrophe and unified spaces. This way «Any Gaudi», «Any
/// Gaudí» and «any  gaudí» count as the same tag.
String normalizeEventLabel(String? label) => (label ?? '')
    .toLowerCase()
    .replaceAll(RegExp('[àáâäãå]'), 'a')
    .replaceAll(RegExp('[èéêë]'), 'e')
    .replaceAll(RegExp('[ìíîï]'), 'i')
    .replaceAll(RegExp('[òóôöõ]'), 'o')
    .replaceAll(RegExp('[ùúûü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
    .replaceAll(RegExp('[’‘ʼ]'), "'")
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ');

/// Category or tag of an event in the app language.
///
/// The backend sends them in Catalan, as they come from the Agenda Cultural.
/// Known ones are translated; if a new one arrives, it is shown as it comes.
String eventLabel(String label, AppLocalizations strings) =>
    switch (normalizeEventLabel(label)) {
      'musica' => strings.eventLabelMusic,
      'teatre' => strings.eventLabelTheater,
      'gastronomia' => strings.eventLabelGastronomy,
      'arts' => strings.eventLabelArts,
      'esports' => strings.eventLabelSports,
      'menjar i beguda' => strings.eventLabelFoodAndDrink,
      'nit' => strings.eventLabelNightlife,
      'tallers' => strings.eventLabelWorkshops,
      'comedia' => strings.eventLabelComedy,
      "a l'aire lliure" => strings.eventLabelOutdoors,
      'infantil' => strings.eventLabelKids,
      'concerts' => strings.eventLabelConcerts,
      'exposicions' => strings.eventLabelExhibitions,
      'nadal' => strings.eventLabelChristmas,
      'commemoracions' => strings.eventLabelCommemorations,
      'rutes i visites' => strings.eventLabelToursAndVisits,
      'dansa' => strings.eventLabelDance,
      'festivals i mostres' => strings.eventLabelFestivals,
      'conferencies' => strings.eventLabelTalks,
      'fires i mercats' => strings.eventLabelFairsAndMarkets,
      'circ' => strings.eventLabelCircus,
      'any gaudi' => strings.eventLabelGaudiYear,
      'festes' => strings.eventLabelFestivities,
      'cicles' => strings.eventLabelSeries,
      'opera' => strings.eventLabelOpera,
      'cursos' => strings.eventLabelCourses,
      'cultura digital' => strings.eventLabelDigitalCulture,
      'magia' => strings.eventLabelMagic,
      'gegants' => strings.eventLabelGiants,
      'sardanes' => strings.eventLabelSardanas,
      'activitats virtuals' => strings.eventLabelVirtualActivities,
      'musica classica' => strings.eventLabelClassicalMusic,
      'jazz' => strings.eventLabelJazz,
      'cinema' => strings.eventLabelCinema,
      'festes populars' => strings.eventLabelPopularFestivals,
      'familia' => strings.eventLabelFamily,
      'cultura popular' => strings.eventLabelFolkCulture,
      'literatura' => strings.eventLabelLiterature,
      'fires' => strings.eventLabelFairs,
      'espectacles' => strings.eventLabelShows,
      'divulgacio' => strings.eventLabelOutreach,
      _ => label,
    };

/// Translated [labels], without repeating any (e.g. a category and a
/// tag with the same name) and in the same order.
List<String> eventLabels(Iterable<String> labels, AppLocalizations strings) =>
    {for (final label in labels) eventLabel(label, strings)}.toList();

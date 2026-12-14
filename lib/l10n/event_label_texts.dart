import 'app_localizations.dart';

/// Clau de comparació d'una categoria o etiqueta: minúscules, sense accents,
/// amb l'apòstrof recte i els espais unificats. Així «Any Gaudi», «Any Gaudí»
/// i «any  gaudí» compten com la mateixa etiqueta.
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

/// Categoria o etiqueta d'un esdeveniment en l'idioma de l'app.
///
/// El backend les envia en català, tal com surten de l'Agenda Cultural. Les
/// conegudes es tradueixen; si n'arriba una de nova, es mostra tal com ve.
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

/// [labels] traduïdes, sense repetir-ne cap (p. ex. una categoria i una
/// etiqueta que es diuen igual) i en el mateix ordre.
List<String> eventLabels(Iterable<String> labels, AppLocalizations strings) =>
    {for (final label in labels) eventLabel(label, strings)}.toList();

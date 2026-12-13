import 'dart:convert';

import 'package:flutter/services.dart';

import 'events_api.dart';

/// Zoom en triar un municipi (#366).
const double localityMunicipalityZoom = 12;

/// Catàleg de municipis de Catalunya (dataset 9aju-tpwc).
///
/// Els esdeveniments no porten codi INE. Per filtrar es casa el nom
/// normalitzat: sense accents ni majúscules, i amb l'article davant o darrere
/// («Hospitalet de Llobregat, l'» i «l'Hospitalet de Llobregat»).
class LocalityCatalog {
  LocalityCatalog(List<Municipality> municipalities)
    : municipalities = List.unmodifiable(municipalities),
      comarques = List.unmodifiable(_comarquesOf(municipalities));

  static const assetPath = 'assets/localities.json';

  final List<Municipality> municipalities;
  final List<ComarcaBounds> comarques;

  static LocalityCatalog? _cached;

  /// L'asset es llegeix un sol cop. Els tests de widget reutilitzen la còpia
  /// ja llegida: sota el rellotge fals, `rootBundle` no acaba.
  static Future<LocalityCatalog> load() async {
    final cached = _cached;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('i18n.mapLocationsLoadError');
    }
    final catalog = LocalityCatalog.parse(decoded);
    _cached = catalog;
    return catalog;
  }

  static LocalityCatalog parse(Map<String, dynamic> json) {
    final rows = json['municipalities'];
    if (rows is! List) {
      throw const FormatException('i18n.mapLocationsLoadError');
    }
    final municipalities = <Municipality>[];
    for (final row in rows) {
      if (row is! Map<String, dynamic>) continue;
      final name = (row['name'] as String? ?? '').trim();
      final comarca = (row['comarca'] as String? ?? '').trim();
      final lat = row['lat'];
      final lng = row['lng'];
      if (name.isEmpty || comarca.isEmpty) continue;
      if (lat is! num || lng is! num) continue;
      if (lat == 0 && lng == 0) continue;
      municipalities.add(
        Municipality(
          code: (row['code'] as String? ?? '').trim(),
          name: name,
          comarca: comarca,
          lat: lat.toDouble(),
          lng: lng.toDouble(),
        ),
      );
    }
    return LocalityCatalog(municipalities);
  }

  /// Suggeriments a partir de 2 lletres, sense accents ni majúscules.
  List<LocalityOption> suggest(String raw, {int limit = 8}) {
    final query = foldLocality(raw);
    if (RegExp(r'[a-z]').allMatches(query).length < 2) return const [];
    final hits = <LocalityOption>[
      for (final comarca in comarques)
        if (_nameMatches(comarca.name, query)) LocalityOption.comarca(comarca),
      for (final municipality in municipalities)
        if (_nameMatches(municipality.name, query))
          LocalityOption.municipality(municipality),
    ];
    hits.sort((a, b) {
      final rank = _rank(a, query).compareTo(_rank(b, query));
      if (rank != 0) return rank;
      return foldLocality(a.label).compareTo(foldLocality(b.label));
    });
    if (hits.length <= limit) return hits;
    return hits.sublist(0, limit);
  }

  static int _rank(LocalityOption option, String query) {
    final primary = foldLocality(option.name);
    final canon = canonicalLocalityName(option.name);
    final starts = primary.startsWith(query) || canon.startsWith(query);
    return (starts ? 0 : 2) + (option.isComarca ? 0 : 1);
  }

  static bool _nameMatches(String name, String query) {
    return foldLocality(name).contains(query) ||
        canonicalLocalityName(name).contains(query);
  }
}

class Municipality {
  const Municipality({
    required this.code,
    required this.name,
    required this.comarca,
    required this.lat,
    required this.lng,
  });

  /// Codi de 6 dígits del dataset (IDESCAT). L'API d'esdeveniments no el té.
  final String code;
  final String name;
  final String comarca;
  final double lat;
  final double lng;
}

/// Requadre dels punts centrals dels municipis d'una comarca.
class ComarcaBounds {
  const ComarcaBounds({
    required this.name,
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  });

  final String name;
  final double south;
  final double west;
  final double north;
  final double east;

  bool contains(double lat, double lng) {
    return lat >= south && lat <= north && lng >= west && lng <= east;
  }
}

class LocalityOption {
  const LocalityOption.comarca(this.bounds) : municipality = null;

  const LocalityOption.municipality(this.municipality) : bounds = null;

  final ComarcaBounds? bounds;
  final Municipality? municipality;

  bool get isComarca => bounds != null;

  String get name => bounds?.name ?? municipality!.name;

  String get comarca => bounds?.name ?? municipality!.comarca;

  String? get code => municipality?.code;

  double? get lat => municipality?.lat;

  double? get lng => municipality?.lng;

  double? get south => bounds?.south;

  double? get west => bounds?.west;

  double? get north => bounds?.north;

  double? get east => bounds?.east;

  String get label => isComarca ? name : '$name · $comarca';
}

/// Nom plegat: minúscules, sense accents, apòstrofs unificats i guions com espais.
String foldLocality(String value) {
  final buffer = StringBuffer();
  for (final rune in value.trim().toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_folded[char] ?? char);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Article al davant: «Hospitalet de Llobregat, l'» → «l'hospitalet de llobregat».
String canonicalLocalityName(String value) {
  final folded = foldLocality(value);
  final trailing = _trailingArticle.firstMatch(folded);
  if (trailing == null) return folded;
  final article = trailing.group(1)!;
  final rest = folded.substring(0, trailing.start).trim();
  if (article.endsWith("'")) return '$article$rest';
  return '$article $rest';
}

/// Mateix lloc encara que l'article canviï de banda o faltin els accents.
bool localityNamesMatch(String a, String b) {
  return _localityKey(a) == _localityKey(b);
}

/// Nom que cal enviar a l'API: el del catàleg d'esdeveniments, si n'hi ha un
/// que casa; si no, el nom oficial del dataset.
({String comarca, String? municipality}) resolvePlaceQuery(
  LocalityOption option,
  List<EventLocation> rows,
) {
  if (option.isComarca) {
    for (final row in rows) {
      if (row.comarca.isNotEmpty &&
          localityNamesMatch(row.comarca, option.name)) {
        return (comarca: row.comarca, municipality: null);
      }
    }
    return (comarca: option.name, municipality: null);
  }
  for (final row in rows) {
    if (localityNamesMatch(row.municipality, option.name) &&
        localityNamesMatch(row.comarca, option.comarca)) {
      return (comarca: row.comarca, municipality: row.municipality);
    }
  }
  for (final row in rows) {
    if (row.municipality.isNotEmpty &&
        localityNamesMatch(row.municipality, option.name)) {
      return (
        comarca: row.comarca.isEmpty ? option.comarca : row.comarca,
        municipality: row.municipality,
      );
    }
  }
  return (comarca: option.comarca, municipality: option.name);
}

const Map<String, String> _folded = {
  'à': 'a',
  'á': 'a',
  'ä': 'a',
  'è': 'e',
  'é': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'ï': 'i',
  'ò': 'o',
  'ó': 'o',
  'ö': 'o',
  'ù': 'u',
  'ú': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
  '’': "'",
  '‘': "'",
  '´': "'",
  '`': "'",
  '-': ' ',
  '‐': ' ',
  '‑': ' ',
};

final RegExp _trailingArticle = RegExp(r", (l'|el|la|els|les)$");

String _localityKey(String value) {
  var name = canonicalLocalityName(value);
  final leading = RegExp(r"^(l'|el |la |els |les )").firstMatch(name);
  if (leading != null) {
    name = name.substring(leading.end).trim();
  }
  return _localityAliases[name] ?? name;
}

/// Denominacions que encara retorna el catàleg d'esdeveniments.
/// Els guions, accents i articles ja es resolen amb la normalització.
/// Comarques: `daily_agenda_sync.js` escriu «Val d'Aran»; el dataset diu «Aran».
const _localityAliases = {
  "castell platja d'aro": "castell d'aro, platja d'aro i s'agaro",
  'sant carles de la rapita': 'rapita',
  'brunyola': 'brunyola i sant marti sapresa',
  'palamos': 'palamos i sant joan',
  "val d'aran": 'aran',
};

List<ComarcaBounds> _comarquesOf(List<Municipality> municipalities) {
  final grouped = <String, List<Municipality>>{};
  for (final municipality in municipalities) {
    grouped.putIfAbsent(municipality.comarca, () => []).add(municipality);
  }
  final bounds = <ComarcaBounds>[
    for (final entry in grouped.entries) _boundsOf(entry.key, entry.value),
  ]..sort((a, b) => foldLocality(a.name).compareTo(foldLocality(b.name)));
  return bounds;
}

ComarcaBounds _boundsOf(String name, List<Municipality> rows) {
  var south = rows.first.lat;
  var north = rows.first.lat;
  var west = rows.first.lng;
  var east = rows.first.lng;
  for (final row in rows.skip(1)) {
    if (row.lat < south) south = row.lat;
    if (row.lat > north) north = row.lat;
    if (row.lng < west) west = row.lng;
    if (row.lng > east) east = row.lng;
  }
  const pad = 0.02;
  if (north - south < 0.01) {
    south -= pad;
    north += pad;
  }
  if (east - west < 0.01) {
    west -= pad;
    east += pad;
  }
  return ComarcaBounds(
    name: name,
    south: south,
    west: west,
    north: north,
    east: east,
  );
}

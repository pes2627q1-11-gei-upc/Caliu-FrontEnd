import 'dart:convert';

import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/locality_catalog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('el filtre ignora accents, majúscules i demana 2 lletres', () {
    final catalog = LocalityCatalog([
      const Municipality(
        code: '171143',
        name: 'Olot',
        comarca: 'Garrotxa',
        lat: 42.18,
        lng: 2.48,
      ),
      const Municipality(
        code: '170792',
        name: 'Girona',
        comarca: 'Gironès',
        lat: 41.98,
        lng: 2.82,
      ),
    ]);

    expect(catalog.suggest('o'), isEmpty);
    expect(catalog.suggest('-o'), isEmpty);
    expect(catalog.suggest('OL'), [isA<LocalityOption>()]);
    expect(catalog.suggest('olot').single.name, 'Olot');
    expect(
      catalog.suggest('girones').map((option) => option.name),
      contains('Gironès'),
    );
  });

  test('casa l\'article davant i darrere', () {
    expect(
      localityNamesMatch(
        "Hospitalet de Llobregat, l'",
        "l'Hospitalet de Llobregat",
      ),
      isTrue,
    );
    expect(
      localityNamesMatch('Prat de Llobregat, el', 'el Prat de Llobregat'),
      isTrue,
    );
    expect(localityNamesMatch('Vall de Boí, la', 'la Vall de Boí'), isTrue);
    expect(localityNamesMatch('Olot', 'Girona'), isFalse);
  });

  test('els guions equivalen a espais sense necessitat d\'àlies', () {
    for (final (catalogName, apiName) in [
      ('Mont-ras', 'Mont Ras'),
      ('Vila-seca', 'Vila Seca'),
      ('Figaró-Montmany', 'Figaro Montmany'),
    ]) {
      expect(foldLocality(catalogName), foldLocality(apiName));
      expect(localityNamesMatch(catalogName, apiName), isTrue);
    }
  });

  test('els noms anteriors consulten la parella exacta del backend', () async {
    final catalog = await LocalityCatalog.load();
    for (final (code, apiName) in [
      ('170486', "Castell Platja d'Aro"),
      ('431362', 'Sant Carles de la Rapita'),
      ('170280', 'Brunyola'),
      ('171181', 'Palamos'),
      ('171100', 'Mont Ras'),
      ('431711', 'Vila Seca'),
      ('081347', 'Figaro Montmany'),
    ]) {
      final municipality = catalog.municipalities.singleWhere(
        (row) => row.code == code,
      );
      final query = resolvePlaceQuery(
        LocalityOption.municipality(municipality),
        [EventLocation(comarca: municipality.comarca, municipality: apiName)],
      );
      expect(query.municipality, apiName);
      expect(query.comarca, municipality.comarca);
    }
  });

  test('la consulta usa el nom dels esdeveniments si casa', () {
    final hospitalet = LocalityOption.municipality(
      const Municipality(
        code: '081017',
        name: "Hospitalet de Llobregat, l'",
        comarca: 'Barcelonès',
        lat: 41.36,
        lng: 2.10,
      ),
    );
    final query = resolvePlaceQuery(hospitalet, const [
      EventLocation(
        comarca: 'Barcelonès',
        municipality: "l'Hospitalet de Llobregat",
      ),
    ]);
    expect(query.municipality, "l'Hospitalet de Llobregat");
    expect(query.comarca, 'Barcelonès');

    final prat = LocalityOption.municipality(
      const Municipality(
        code: '081691',
        name: 'Prat de Llobregat, el',
        comarca: 'Baix Llobregat',
        lat: 41.32,
        lng: 2.09,
      ),
    );
    final pratQuery = resolvePlaceQuery(prat, const [
      EventLocation(
        comarca: 'Baix Llobregat',
        municipality: 'el Prat de Llobregat',
      ),
    ]);
    expect(pratQuery.municipality, 'el Prat de Llobregat');
  });

  /// Comarca names that `daily_agenda_sync.js` (COMARQUES map) writes to the
  /// API.
  const apiComarcaNames = [
    'Alt Camp',
    'Alt Empordà',
    'Alt Penedès',
    'Alt Urgell',
    'Alta Ribagorça',
    'Anoia',
    'Bages',
    'Baix Camp',
    'Baix Ebre',
    'Baix Empordà',
    'Baix Llobregat',
    'Baix Penedès',
    'Barcelonès',
    'Berguedà',
    'Cerdanya',
    'Conca de Barberà',
    'Garraf',
    'Garrigues',
    'Garrotxa',
    'Gironès',
    'Lluçanès',
    'Maresme',
    'Moianès',
    'Montsià',
    'Noguera',
    'Osona',
    'Pallars Jussà',
    'Pallars Sobirà',
    "Pla d'Urgell",
    "Pla de l'Estany",
    'Priorat',
    "Ribera d'Ebre",
    'Ripollès',
    'Segarra',
    'Segrià',
    'Selva',
    'Solsonès',
    'Tarragonès',
    'Terra Alta',
    'Urgell',
    "Val d'Aran",
    'Vallès Occidental',
    'Vallès Oriental',
  ];

  test('les 43 comarques casen amb els noms de l\'API', () async {
    final catalog = await LocalityCatalog.load();
    expect(catalog.comarques, hasLength(43));
    expect(apiComarcaNames, hasLength(43));

    final rows = [
      for (final name in apiComarcaNames)
        EventLocation(comarca: name, municipality: 'Prova'),
    ];
    for (final bounds in catalog.comarques) {
      final query = resolvePlaceQuery(LocalityOption.comarca(bounds), rows);
      expect(
        apiComarcaNames,
        contains(query.comarca),
        reason: '${bounds.name} ha de resoldre a un nom de l\'API',
      );
    }

    final aran = catalog.comarques.singleWhere((row) => row.name == 'Aran');
    expect(
      resolvePlaceQuery(LocalityOption.comarca(aran), rows).comarca,
      "Val d'Aran",
    );
  });

  test(
    'municipi del Lluçanès usa la comarca de l\'API si encara diu Osona',
    () async {
      final catalog = await LocalityCatalog.load();
      final prats = catalog.municipalities.singleWhere(
        (row) => row.name == 'Prats de Lluçanès',
      );
      expect(prats.comarca, 'Lluçanès');
      final query = resolvePlaceQuery(
        LocalityOption.municipality(prats),
        const [
          EventLocation(comarca: 'Osona', municipality: 'Prats de Lluçanès'),
        ],
      );
      expect(query.municipality, 'Prats de Lluçanès');
      expect(query.comarca, 'Osona');
    },
  );

  test('el requadre d\'una comarca tanca els seus municipis', () {
    final catalog = LocalityCatalog([
      const Municipality(
        code: '1',
        name: 'Nord',
        comarca: 'Prova',
        lat: 42.2,
        lng: 2.1,
      ),
      const Municipality(
        code: '2',
        name: 'Sud',
        comarca: 'Prova',
        lat: 41.8,
        lng: 2.6,
      ),
    ]);
    final bounds = catalog.comarques.single;
    expect(bounds.contains(42.2, 2.1), isTrue);
    expect(bounds.contains(41.8, 2.6), isTrue);
    expect(bounds.contains(40.0, 0.1), isFalse);
  });

  test('l\'asset oficial té el catàleg i la cita', () async {
    final raw = await rootBundle.loadString(LocalityCatalog.assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final source = json['source'] as Map<String, dynamic>;
    expect(source['dataset'], '9aju-tpwc');
    expect(source['publisher'], contains('Generalitat de Catalunya'));
    expect(source['downloadedAt'], '2026-12-04');
    expect(source['license'], contains('Llicència oberta'));

    final catalog = LocalityCatalog.parse(json);
    expect(catalog.municipalities, hasLength(947));
    expect(catalog.comarques, hasLength(43));
    expect(
      catalog.municipalities.map((row) => row.name),
      isNot(contains('No consta')),
    );

    final hospitalet = catalog.municipalities.singleWhere(
      (row) => row.code == '081017',
    );
    expect(hospitalet.name, "Hospitalet de Llobregat, l'");
    expect(
      catalog.suggest('hospitalet').map((option) => option.code),
      contains('081017'),
    );
    expect(
      catalog
          .suggest('girones')
          .any((option) => option.isComarca && option.name == 'Gironès'),
      isTrue,
    );
    expect(catalog.suggest('g'), isEmpty);

    final gar = catalog.suggest('gar');
    expect(gar.any((option) => option.isComarca), isTrue);
    expect(gar.any((option) => !option.isComarca), isTrue);

    final olot = catalog.municipalities.singleWhere(
      (row) => row.name == 'Olot',
    );
    final box = catalog.comarques.singleWhere((row) => row.name == 'Garrotxa');
    expect(box.contains(olot.lat, olot.lng), isTrue);
  });
}

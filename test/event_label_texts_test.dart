import 'package:caliu/data/event.dart';
import 'package:caliu/l10n/app_localizations_ca.dart';
import 'package:caliu/l10n/app_localizations_en.dart';
import 'package:caliu/l10n/app_localizations_es.dart';
import 'package:caliu/l10n/event_label_texts.dart';
import 'package:caliu/widgets/event_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

/// Categories de `GET /events/categories` i etiquetes que hi ha a la BD
/// (consulta a `esdeveniments` del 14/12/2026), tal com les envia el backend.
const _backendLabels = [
  'Música',
  'Teatre',
  'Gastronomia',
  'Arts',
  'Esports',
  'Menjar i beguda',
  'Nit',
  'Tallers',
  'Comèdia',
  "A l'aire lliure",
  'Infantil',
  'Concerts',
  'Exposicions',
  'Nadal',
  'Commemoracions',
  'Rutes i visites',
  'Dansa',
  'Festivals i mostres',
  'Conferències',
  'Fires i Mercats',
  'Circ',
  'Any Gaudi',
  'Festes',
  'Cicles',
  'Opera',
  'Cursos',
  'Cultura Digital',
  'Magia',
  'Gegants',
  'Sardanes',
  'Activitats virtuals',
];

void main() {
  group('Categories i etiquetes en cada idioma', () {
    test('totes les conegudes tenen traducció pròpia', () {
      final es = AppLocalizationsEs();
      final en = AppLocalizationsEn();
      final locales = [AppLocalizationsCa(), es, en];
      for (final label in _backendLabels) {
        // Si no fos coneguda, els tres idiomes retornarien el text original.
        // Algunes coincideixen en un idioma («Arts», «Concerts», «Opera»),
        // però no en tots tres.
        final translated = locales.map((s) => eventLabel(label, s)).toSet();
        expect(translated, isNot({label}), reason: label);
      }
      // Les que s'escriuen igual en castellà no es poden comprovar així.
      expect(eventLabel('Teatre', es), 'Teatro');
      expect(eventLabel('Exposicions', es), 'Exposiciones');
      expect(eventLabel('Rutes i visites', es), 'Rutas y visitas');
    });

    test('en català corregeix accents i majúscules del sync', () {
      final ca = AppLocalizationsCa();
      expect(eventLabel('Any Gaudi', ca), 'Any Gaudí');
      expect(eventLabel('Opera', ca), 'Òpera');
      expect(eventLabel('Fires i Mercats', ca), 'Fires i mercats');
      expect(eventLabel('Teatre', ca), 'Teatre');
    });

    test('no depèn d’accents, majúscules, apòstrofs ni espais', () {
      final en = AppLocalizationsEn();
      expect(eventLabel('música', en), 'Music');
      expect(eventLabel('  ANY   GAUDÍ ', en), 'Gaudí Year');
      expect(eventLabel('A l’aire lliure', en), 'Outdoors');
    });

    test('una etiqueta nova es mostra tal com arriba', () {
      expect(
        eventLabel('Etiqueta nova', AppLocalizationsEn()),
        'Etiqueta nova',
      );
    });

    test('no repeteix una categoria i una etiqueta iguals', () {
      expect(
        eventLabels(['Teatre', 'teatre', 'Infantil'], AppLocalizationsEn()),
        ['Theater', 'Kids'],
      );
    });
  });

  testWidgets('la targeta de la llista mostra les etiquetes traduïdes', (
    tester,
  ) async {
    final event = Event(
      id: '1',
      title: 'Els Pastorets',
      startDate: DateTime(2026, 12, 20),
      municipality: 'Solsona',
      categories: const ['Teatre'],
      tags: const ['Infantil', 'Nadal'],
    );
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('en'),
        home: Scaffold(
          body: EventListTile(
            event: event,
            subtitle: eventListSubtitle(event, strings: AppLocalizationsEn()),
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.text('Solsona · Theater'), findsOneWidget);
    expect(find.text('Theater'), findsOneWidget);
    expect(find.text('Kids'), findsOneWidget);
    expect(find.text('Christmas'), findsOneWidget);
    expect(find.text('Infantil'), findsNothing);
  });
}

import 'dart:ui' as ui;

import 'package:caliu/data/event_marker_icons.dart';
import 'package:caliu/theme/caliu_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('categoria → icona i color', () {
    const expected = <String, (IconData, Color)>{
      'Música': (Icons.music_note, CaliuColors.red),
      'Teatre': (Icons.theater_comedy, CaliuColors.maroonAccent),
      'Gastronomia': (Icons.restaurant, CaliuColors.amber),
      'Arts': (Icons.palette, CaliuColors.redSoft),
      'Esports': (Icons.sports_soccer, CaliuColors.red),
      'Menjar i beguda': (Icons.local_bar, CaliuColors.amber),
      'Nit': (Icons.nightlife, CaliuColors.maroon),
      'Tallers': (Icons.handyman, CaliuColors.maroonAccent),
      'Comèdia': (Icons.sentiment_very_satisfied, CaliuColors.redSoft),
      "A l'aire lliure": (Icons.park, CaliuColors.maroonAccent),
    };
    for (final entry in expected.entries) {
      test(entry.key, () {
        final style = eventMarkerStyle(entry.key);
        expect(style.icon, entry.value.$1);
        expect(style.color, entry.value.$2);
        expect(style.icon.fontFamily, 'MaterialIcons');
      });
    }

    for (final category in [null, '', '  ', 'Categoria desconeguda']) {
      test('fallback per a $category', () {
        final style = eventMarkerStyle(category);
        expect(style.icon, Icons.event);
        expect(style.color, CaliuColors.maroon);
        expect(eventMarkerCategory(category), '');
      });
    }

    for (final variants in [
      ['Música', '  MÚSICA  ', 'musica', 'Mu\u0301sica'],
      ['Comèdia', 'COMEDIA', '  come\u0300dia '],
      ["A l'aire lliure", 'A l’aire lliure', ' A   L’AIRE\tLLIURE '],
    ]) {
      test('normalitza ${variants.first}', () {
        for (final variant in variants) {
          expect(
            eventMarkerCategory(variant),
            eventMarkerCategory(variants.first),
          );
          expect(eventMarkerStyle(variant), eventMarkerStyle(variants.first));
        }
      });
    }
  });

  group('bitmaps i memòria cau', () {
    setUpAll(() async {
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    });

    test('comparteix la generació en curs i el resultat normalitzat', () async {
      final first = EventMarkerIcons.load(
        'Música',
        selected: false,
        devicePixelRatio: 2,
      );
      final concurrent = EventMarkerIcons.load(
        ' MÚSICA ',
        selected: false,
        devicePixelRatio: 2,
      );
      expect(identical(first, concurrent), isTrue);
      final icon = await first;
      expect(
        identical(
          icon,
          await EventMarkerIcons.load(
            'musica',
            selected: false,
            devicePixelRatio: 2,
          ),
        ),
        isTrue,
      );
    });

    test(
      'categories desconegudes comparteixen el bitmap per defecte',
      () async {
        final unknown = EventMarkerIcons.load(
          'No existeix',
          selected: false,
          devicePixelRatio: 1,
        );
        final empty = EventMarkerIcons.load(
          null,
          selected: false,
          devicePixelRatio: 1,
        );
        expect(identical(unknown, empty), isTrue);
        expect(await unknown, isA<BytesMapBitmap>());
      },
    );

    test(
      'PNG nítid, transparent, amb color i contorn blanc a cada DPR',
      () async {
        for (final ratio in [1.0, 1.5, 3.0]) {
          for (final selected in [false, true]) {
            final bitmap = await EventMarkerIcons.load(
              'Teatre',
              selected: selected,
              devicePixelRatio: ratio,
            ) as BytesMapBitmap;
            final size = selected ? 56.0 : 48.0;
            expect(bitmap.width, size);
            expect(bitmap.height, size);
            expect(bitmap.imagePixelRatio, ratio);
            final codec = await ui.instantiateImageCodec(bitmap.byteData);
            final image = (await codec.getNextFrame()).image;
            expect(image.width, (size * ratio).ceil());
            expect(image.height, (size * ratio).ceil());
            final rgba = (await image.toByteData())!;
            Color pixel(double x, double y) {
              final offset =
                  ((y * ratio).floor() * image.width + (x * ratio).floor()) * 4;
              return Color.fromARGB(
                rgba.getUint8(offset + 3),
                rgba.getUint8(offset),
                rgba.getUint8(offset + 1),
                rgba.getUint8(offset + 2),
              );
            }

            expect(pixel(0, 0).a, 0);
            expect(pixel(7, size / 2), Colors.white);
            expect(pixel(11, size / 2), CaliuColors.maroonAccent);
            // In the central area there are white glyphs, besides the white
            // border.
            var whiteGlyphPixels = 0;
            final start = (size / 2 - 8) * ratio;
            final end = (size / 2 + 8) * ratio;
            for (var y = start.ceil(); y < end.floor(); y++) {
              for (var x = start.ceil(); x < end.floor(); x++) {
                if (pixel(x / ratio, y / ratio) == Colors.white) {
                  whiteGlyphPixels++;
                }
              }
            }
            expect(whiteGlyphPixels, greaterThan(0));
            image.dispose();
            codec.dispose();
          }
        }
      },
    );

    test(
      'la selecció i el DPR tenen entrades de memòria cau diferents',
      () async {
        Future<BitmapDescriptor> load(bool selected, double ratio) =>
            EventMarkerIcons.load(
              'Comèdia',
              selected: selected,
              devicePixelRatio: ratio,
            );
        final normal = await load(false, 2) as BytesMapBitmap;
        final selected = await load(true, 2) as BytesMapBitmap;
        final dense = await load(false, 3) as BytesMapBitmap;
        expect(identical(normal, selected), isFalse);
        expect(identical(normal, dense), isFalse);
        expect(selected.width, greaterThan(normal.width!));
        expect(selected.byteData, isNot(orderedEquals(normal.byteData)));
        expect(dense.byteData, isNot(orderedEquals(normal.byteData)));
      },
    );
  });
}

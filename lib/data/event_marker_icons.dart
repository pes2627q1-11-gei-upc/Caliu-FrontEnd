import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../theme/caliu_colors.dart';

/// Claus normalitzades; la clau buida és l'estil per defecte.
const eventMarkerStyles = <String, ({IconData icon, Color color})>{
  'musica': (icon: Icons.music_note, color: CaliuColors.red),
  'teatre': (icon: Icons.theater_comedy, color: CaliuColors.maroonAccent),
  'gastronomia': (icon: Icons.restaurant, color: CaliuColors.amber),
  'arts': (icon: Icons.palette, color: CaliuColors.redSoft),
  'esports': (icon: Icons.sports_soccer, color: CaliuColors.red),
  'menjar i beguda': (icon: Icons.local_bar, color: CaliuColors.amber),
  'nit': (icon: Icons.nightlife, color: CaliuColors.maroon),
  'tallers': (icon: Icons.handyman, color: CaliuColors.maroonAccent),
  'comedia': (icon: Icons.sentiment_very_satisfied, color: CaliuColors.redSoft),
  "a l'aire lliure": (icon: Icons.park, color: CaliuColors.maroonAccent),
  '': (icon: Icons.event, color: CaliuColors.maroon),
};

/// Mateixa categoria encara que canviïn accents, apòstrofs o espais.
String eventMarkerCategory(String? category) {
  final normalized = (category ?? '')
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
  return eventMarkerStyles.containsKey(normalized) ? normalized : '';
}

({IconData icon, Color color}) eventMarkerStyle(String? category) =>
    eventMarkerStyles[eventMarkerCategory(category)]!;

/// Memòria cau compartida entre pantalles, també mentre es genera el bitmap.
abstract final class EventMarkerIcons {
  static final _cache = <(String, bool, double), Future<BitmapDescriptor>>{};

  static Future<BitmapDescriptor> load(
    String? category, {
    required bool selected,
    required double devicePixelRatio,
  }) {
    final key = eventMarkerCategory(category);
    return _cache.putIfAbsent((
      key,
      selected,
      devicePixelRatio,
    ), () => _render(eventMarkerStyles[key]!, selected, devicePixelRatio));
  }

  static Future<BitmapDescriptor> _render(
    ({IconData icon, Color color}) style,
    bool selected,
    double devicePixelRatio,
  ) async {
    final size = selected ? 56.0 : 48.0;
    final center = Offset(size / 2, size / 2);
    final radius = (size - 12) / 2;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(devicePixelRatio);
    final circle = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.drawShadow(circle, Colors.black54, 3, true);
    canvas.drawCircle(center, radius, Paint()..color = style.color);
    final borderWidth = selected ? 4.0 : 3.0;
    canvas.drawCircle(
      center,
      radius - borderWidth / 2,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth,
    );
    final text = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(style.icon.codePoint),
        style: TextStyle(
          fontFamily: style.icon.fontFamily,
          package: style.icon.fontPackage,
          fontSize: selected ? 26 : 24,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    text.dispose();
    final picture = recorder.endRecording();
    final pixels = (size * devicePixelRatio).ceil();
    final image = await picture.toImage(pixels, pixels);
    try {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      return BitmapDescriptor.bytes(
        png!.buffer.asUint8List(),
        imagePixelRatio: devicePixelRatio,
        width: size,
        height: size,
      );
    } finally {
      image.dispose();
      picture.dispose();
    }
  }
}

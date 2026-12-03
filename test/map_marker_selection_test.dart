import 'package:caliu/data/event.dart';
import 'package:caliu/data/event_marker_icons.dart';
import 'package:caliu/map_view.dart';
import 'package:caliu/widgets/event_preview_card.dart';
import 'package:caliu/widgets/map_event_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'support/localized_test_app.dart';

final _event = Event(
  id: 'concert',
  title: 'Concert al parc',
  categories: ['Música', 'Arts'],
  location: LatLng(41.38, 2.17),
  startDate: DateTime(2026, 12, 10, 19),
  venue: 'Parc de la Ciutadella',
  municipality: 'Barcelona',
  images: ['https://example.test/concert.jpg'],
);

GoogleMap _map(WidgetTester tester) =>
    tester.widget<GoogleMap>(find.byType(GoogleMap));

Future<void> _pumpMap(WidgetTester tester, {Event? event}) async {
  await tester.pumpWidget(
    LocalizedTestApp(home: MapView.forEvent(event: event ?? _event)),
  );
  await tester.pumpAndSettle();
  await tester.runAsync(() async {});
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    // Rasterització real fora del rellotge simulat dels tests de widget.
    await Future.wait([
      for (final ratio in [1.0, 2.25, 3.0])
        for (final category in eventMarkerStyles.keys)
          for (final selected in [false, true])
            EventMarkerIcons.load(
              category,
              selected: selected,
              devicePixelRatio: ratio,
            ),
    ]);
  });

  testWidgets('el pin sense popup selecciona i conserva la targeta inferior', (
    tester,
  ) async {
    await _pumpMap(tester);
    _map(tester).onTap!(_event.location!);
    await tester.pumpAndSettle();
    expect(find.byType(EventPreviewCard), findsNothing);
    final normal = _map(tester).markers.single;
    expect(normal.infoWindow, InfoWindow.noText);
    expect(normal.icon, isA<BytesMapBitmap>());
    expect(normal.zIndexInt, 0);

    normal.onTap!();
    await tester.pumpAndSettle();

    final selected = _map(tester).markers.single;
    expect(selected.infoWindow, InfoWindow.noText);
    expect(selected.zIndexInt, 1);
    expect(
      (selected.icon as BytesMapBitmap).width,
      greaterThan((normal.icon as BytesMapBitmap).width!),
    );
    expect(
      tester.widget<MapEventPreview>(find.byType(MapEventPreview)).selected,
      _event,
    );
    final card = tester.widget<EventPreviewCard>(find.byType(EventPreviewCard));
    expect(card.event.images, _event.images);
    expect(card.event.categories, _event.categories);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('MÚSICA'), findsOneWidget);
    expect(find.text(_event.title), findsOneWidget);
    expect(find.text(_event.placeLine), findsOneWidget);
    expect(find.byIcon(Icons.calendar_today_outlined), findsOneWidget);
    expect(find.byKey(EventPreviewCard.openButtonKey), findsOneWidget);

    await tester.fling(
      find.byKey(EventPreviewCard.handleKey),
      const Offset(0, 100),
      900,
    );
    await tester.pumpAndSettle();
    expect(find.byType(EventPreviewCard), findsNothing);
    expect(_map(tester).markers.single.icon, same(normal.icon));
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('la categoria desconeguda fa servir el fallback', (tester) async {
    const unknown = Event(
      id: 'unknown',
      title: 'Acte',
      location: LatLng(41.38, 2.17),
      categories: ['Categoria futura'],
    );
    await _pumpMap(tester, event: unknown);
    final fallback = await tester.runAsync(
      () => EventMarkerIcons.load(
        null,
        selected: true,
        devicePixelRatio: tester.view.devicePixelRatio,
      ),
    );
    expect(_map(tester).markers.single.icon, same(fallback));
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('un canvi de DPR conserva mida lògica i selecció', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpMap(tester);
    final first = _map(tester).markers.single.icon as BytesMapBitmap;

    tester.view.devicePixelRatio = 3;
    await tester.pump();
    await tester.runAsync(() async {});
    await tester.pumpAndSettle();
    final dense = _map(tester).markers.single.icon as BytesMapBitmap;
    expect(dense.imagePixelRatio, 3);
    expect(dense.width, first.width);
    expect(_map(tester).markers.single.zIndexInt, 1);
    expect(find.byType(EventPreviewCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('desmuntar el mapa no deixa excepcions', (tester) async {
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      LocalizedTestApp(home: MapView.forEvent(event: _event)),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {});
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
}

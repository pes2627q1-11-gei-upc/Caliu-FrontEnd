import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/event.dart';
import 'package:caliu/data/event_sharing.dart';
import 'package:caliu/data/going_api.dart';
import 'package:caliu/data/going_controller.dart';
import 'package:caliu/event_detail_screen.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

const _eventJson = {
  'id': 'concert',
  'title': 'Música & dansa',
  'description': 'Descripció original del backend.',
  'startDate': '2026-12-02T18:30:00',
  'venue': 'Plaça Major',
  'municipality': 'Vic',
  'url': 'https://example.cat/events/concert',
};
const _shareChannel = MethodChannel('dev.fluttercommunity.plus/share');
const _languages = [
  (
    code: 'ca',
    tooltip: 'Compartir',
    date: 'Data: Dimecres, 2 de desembre · 18:30',
    place: 'Lloc',
    error: 'No s’ha pogut compartir l’esdeveniment. Torna-ho a provar.',
  ),
  (
    code: 'es',
    tooltip: 'Compartir',
    date: 'Fecha: Miércoles, 2 de diciembre · 18:30',
    place: 'Lugar',
    error: 'No se ha podido compartir el evento. Vuelve a intentarlo.',
  ),
  (
    code: 'en',
    tooltip: 'Share',
    date: 'Date: Wednesday, December 2 · 6:30\u202fPM',
    place: 'Location',
    error: 'Could not share the event. Please try again.',
  ),
];

Future<void> _showDetail(
  WidgetTester tester, {
  String language = 'ca',
  ShareEventText share = shareEventText,
  Map<String, Object?> event = _eventJson,
  GoingController? going,
}) async {
  await http.runWithClient(
    () async {
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          home: EventDetailScreen(
            eventId: 'concert',
            shareEvent: share,
            going: going,
          ),
        ),
      );
      await tester.pumpAndSettle();
    },
    () => MockClient(
      (_) async => http.Response(
        jsonEncode(event),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final language in _languages) {
    testWidgets('compartir respecta les dades i el locale ${language.code}', (
      tester,
    ) async {
      String? sharedText;
      Rect? origin;
      await _showDetail(
        tester,
        language: language.code,
        share: (text, rect) async {
          sharedText = text;
          origin = rect;
        },
      );

      expect(find.byIcon(Icons.share), findsOneWidget);
      expect(find.byTooltip(language.tooltip), findsOneWidget);
      await tester.tap(find.byTooltip(language.tooltip));
      await tester.pumpAndSettle();

      expect(
        sharedText,
        'Música & dansa\n\nDescripció original del backend.\n\n'
        '${language.date}\n\n${language.place}: Plaça Major, Vic\n\n'
        'https://example.cat/events/concert\n\nCaliu',
      );
      expect(origin, tester.getRect(find.byTooltip(language.tooltip)));
      expect(origin!.isEmpty, isFalse);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('mostra un error de compartir traduït a ${language.code}', (
      tester,
    ) async {
      await _showDetail(
        tester,
        language: language.code,
        share: (_, _) async => throw PlatformException(code: 'SHARE_FAILED'),
      );

      await tester.tap(find.byIcon(Icons.share));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(SnackBar, language.error), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('sense data ni lloc no inventa dades ni enllaços', () async {
    final strings = await AppLocalizations.delegate.load(const Locale('ca'));
    final event = Event.fromJson({
      'id': 'pendent',
      'title': 'Activitat pendent',
      'description': '   ',
    });

    expect(
      formatEventShareText(event, strings),
      'Activitat pendent\n\nData: Data per confirmar\n\nCaliu',
    );
  });

  testWidgets(
    'la fitxa permet marcar Hi aniré i compartir sense perdre l’estat',
    (tester) async {
      final going = GoingController(
        MockGoingApi(seed: const [], latency: Duration.zero),
      );
      addTearDown(going.dispose);
      String? sharedText;
      await _showDetail(
        tester,
        going: going,
        event: {..._eventJson, 'startDate': null, 'schedule': 'De 18 a 21 h'},
        share: (text, _) async => sharedText = text,
      );

      final goingButton = find.byKey(const ValueKey('going-button'));
      expect(goingButton, findsOneWidget);
      await tester.ensureVisible(goingButton);
      await tester.tap(goingButton);
      await tester.pumpAndSettle();
      expect(going.isGoing('concert'), isTrue);

      final shareButton = find.byIcon(Icons.share);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 800));
      await tester.pumpAndSettle();
      await tester.tap(shareButton);
      await tester.pumpAndSettle();

      expect(sharedText, contains('Música & dansa'));
      expect(sharedText, contains('Data: De 18 a 21 h'));
      expect(going.isGoing('concert'), isTrue);
    },
  );

  for (final (startDate, expectedWhen) in [
    (null, 'De 18 a 21 h'),
    ('2026-12-02T00:00:00', 'Dimecres, 2 de desembre · De 18 a 21 h'),
  ]) {
    testWidgets('compartir conserva l’horari de la fitxa amb data $startDate', (
      tester,
    ) async {
      String? sharedText;
      await _showDetail(
        tester,
        event: {
          ..._eventJson,
          'startDate': startDate,
          'schedule': '  De 18 a 21 h  ',
        },
        share: (text, _) async => sharedText = text,
      );

      expect(find.text(expectedWhen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.share));
      await tester.pumpAndSettle();

      expect(sharedText, contains('Data: $expectedWhen'));
      expect(sharedText, isNot(contains('00:00')));
      expect(sharedText, isNot(contains('Data per confirmar')));
    });
  }

  for (final url in [
    'https://example.cat/activitat',
    'http://example.cat/acte',
  ]) {
    test('comparteix l’enllaç oficial $url', () async {
      final strings = await AppLocalizations.delegate.load(const Locale('ca'));
      final event = Event.fromJson({..._eventJson, 'url': '  $url  '});

      expect(formatEventShareText(event, strings), endsWith('$url\n\nCaliu'));
    });
  }

  for (final url in [
    '',
    '   ',
    'javascript:alert(1)',
    'ftp://example.cat/activitat',
    'http://[invalid',
  ]) {
    test('omet un enllaç oficial buit o no HTTP/HTTPS: $url', () async {
      final strings = await AppLocalizations.delegate.load(const Locale('ca'));
      final event = Event.fromJson({..._eventJson, 'url': url});

      expect(
        formatEventShareText(event, strings),
        endsWith('Lloc: Plaça Major, Vic\n\nCaliu'),
      );
    });
  }

  for (final result in [
    'com.example.receiving-app',
    'dev.fluttercommunity.plus/share/dismissed',
    'dev.fluttercommunity.plus/share/unavailable',
  ]) {
    testWidgets('el servei obre share_plus i accepta el resultat $result', (
      tester,
    ) async {
      MethodCall? sent;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _shareChannel,
        (call) async {
          sent = call;
          return result;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          _shareChannel,
          null,
        ),
      );
      await _showDetail(tester);

      await tester.tap(find.byIcon(Icons.share));
      await tester.pumpAndSettle();

      expect(sent?.method, 'share');
      expect(sent?.arguments['text'], contains('Música & dansa'));
      expect(sent?.arguments['originWidth'], greaterThan(0));
      expect(sent?.arguments['originHeight'], greaterThan(0));
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('evita obrir dos menús mentre una compartició està pendent', (
    tester,
  ) async {
    final pending = Completer<void>();
    var calls = 0;
    await _showDetail(
      tester,
      share: (_, _) {
        calls++;
        return pending.future;
      },
    );

    await tester.tap(find.byIcon(Icons.share));
    await tester.tap(find.byIcon(Icons.share));
    expect(calls, 1);

    pending.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.share));
    await tester.pumpAndSettle();
    expect(calls, 2);
  });

  testWidgets('ignora un error tardà després de tancar la fitxa', (
    tester,
  ) async {
    final pending = Completer<void>();
    await _showDetail(tester, share: (_, _) => pending.future);
    await tester.tap(find.byIcon(Icons.share));
    await tester.pumpWidget(const SizedBox.shrink());

    pending.completeError(PlatformException(code: 'SHARE_FAILED'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

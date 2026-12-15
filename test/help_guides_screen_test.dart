import 'package:caliu/data/event_when.dart';
import 'package:caliu/data/help_guides.dart';
import 'package:caliu/help_guides_screen.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/theme/caliu_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

const _process = HelpGuide(
  id: 'process',
  icon: Icons.search,
  title: 'Guia de procés',
  subtitle: 'Subtítol del procés',
  steps: [
    HelpGuideStep(title: 'Obre la pantalla', description: 'Des de l’Inici.'),
    HelpGuideStep(title: 'Toca el botó', description: 'A baix de tot.'),
  ],
);

const _concepts = HelpGuide(
  id: 'concepts',
  icon: Icons.emoji_events_outlined,
  title: 'Guia de conceptes',
  subtitle: 'Subtítol dels conceptes',
  ordered: false,
  steps: [
    HelpGuideStep(title: 'Medalles', description: 'Al Perfil.'),
    HelpGuideStep(title: 'Progrés', description: 'A cada medalla.'),
  ],
);

Widget _app() => const LocalizedTestApp(
  home: HelpGuidesScreen(guides: [_process, _concepts]),
);

/// Pantalla amb les 6 guies reals, en l'idioma [language].
Widget _realApp([String language = 'ca']) =>
    LocalizedTestApp(locale: Locale(language), home: const HelpGuidesScreen());

AppLocalizations _strings(String language) =>
    lookupAppLocalizations(Locale(language));

Finder _guideRow(String id) => find.byKey(ValueKey('help-guide-$id'));

Finder _steps(String id) => find.byKey(ValueKey('help-guide-$id-steps'));

Future<void> _open(WidgetTester tester, String id) async {
  await tester.ensureVisible(_guideRow(id));
  await tester.pump();
  await tester.tap(_guideRow(id));
  await tester.pump();
}

/// Semàntica de la fila de la guia [id]. Primer torna a dalt de tot i la fa
/// visible: la llista només construeix les files que es veuen.
Future<SemanticsNode> _semanticsOf(WidgetTester tester, String id) async {
  tester.state<ScrollableState>(find.byType(Scrollable)).position.jumpTo(0);
  await tester.pump();
  await tester.ensureVisible(_guideRow(id));
  await tester.pump();
  return tester.getSemantics(_guideRow(id));
}

void main() {
  group('pantalla amb guies de prova', () {
    testWidgets('mostra el títol, la icona i el subtítol de cada guia', (
      tester,
    ) async {
      await tester.pumpWidget(_app());

      expect(find.text('Guies d’ús'), findsOneWidget);
      expect(find.text('Guia de procés'), findsOneWidget);
      expect(find.text('Subtítol del procés'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.text('Guia de conceptes'), findsOneWidget);
      expect(find.byIcon(Icons.emoji_events_outlined), findsOneWidget);
      // Totes tancades d'entrada.
      expect(find.text('Obre la pantalla'), findsNothing);
      expect(find.text('Medalles'), findsNothing);
    });

    testWidgets('tocar una guia l’obre i tornar-la a tocar la tanca', (
      tester,
    ) async {
      await tester.pumpWidget(_app());

      await tester.tap(find.text('Guia de procés'));
      await tester.pump();
      expect(find.text('Obre la pantalla'), findsOneWidget);
      expect(find.text('Des de l’Inici.'), findsOneWidget);
      expect(find.byIcon(Icons.expand_less), findsOneWidget);

      await tester.tap(find.text('Guia de procés'));
      await tester.pump();
      expect(find.text('Obre la pantalla'), findsNothing);
      expect(find.byIcon(Icons.expand_less), findsNothing);
    });

    test('el color dels passos va de l’ambre al vermell', () {
      expect(helpGuideStepColor(0, 4), const Color(0xFFF7C33C));
      expect(helpGuideStepColor(3, 4), const Color(0xFFC62828));
      expect(helpGuideStepColor(0, 1), const Color(0xFFF7C33C));
    });
  });

  group('acordió exclusiu', () {
    testWidgets('obrir una guia tanca l’anterior', (tester) async {
      await tester.pumpWidget(_realApp());

      await _open(tester, 'search');
      expect(_steps('search'), findsOneWidget);

      await _open(tester, 'favorites');
      expect(_steps('favorites'), findsOneWidget);
      expect(_steps('search'), findsNothing);

      await _open(tester, 'achievements');
      expect(_steps('achievements'), findsOneWidget);
      expect(_steps('favorites'), findsNothing);
      expect(find.byIcon(Icons.expand_less), findsOneWidget);
    });

    testWidgets('mostra les 6 guies, totes tancades d’entrada', (tester) async {
      final strings = _strings('ca');
      await tester.pumpWidget(_realApp());

      for (final guide in helpGuides(strings)) {
        await tester.ensureVisible(_guideRow(guide.id));
        expect(find.text(guide.title), findsOneWidget);
        expect(find.text(guide.subtitle), findsOneWidget);
        expect(find.byIcon(guide.icon), findsOneWidget);
        expect(_steps(guide.id), findsNothing);
      }
    });
  });

  group('marcadors dels passos', () {
    testWidgets('una guia de procés numera els passos de l’1 a l’n', (
      tester,
    ) async {
      final guide = helpGuides(_strings('ca')).first;
      await tester.pumpWidget(_realApp());
      await _open(tester, guide.id);

      final numbers = find.descendant(
        of: _steps(guide.id),
        matching: find.byKey(const ValueKey('help-guide-step-number')),
      );
      expect(numbers, findsNWidgets(guide.steps.length));
      for (var i = 1; i <= guide.steps.length; i++) {
        expect(
          find.descendant(of: numbers, matching: find.text('$i')),
          findsOneWidget,
        );
      }
      expect(find.byKey(const ValueKey('help-guide-step-dot')), findsNothing);
    });

    testWidgets('el número queda centrat amb tot el pas, no amb el títol', (
      tester,
    ) async {
      await tester.pumpWidget(_app());
      await tester.tap(find.text('Guia de procés'));
      await tester.pumpAndSettle();

      final number = find.byKey(const ValueKey('help-guide-step-number')).first;
      final row = find.ancestor(of: number, matching: find.byType(Row)).first;
      final numberY = tester.getCenter(number).dy;
      expect(numberY, closeTo(tester.getCenter(row).dy, 0.5));
      expect(
        numberY,
        greaterThan(tester.getCenter(find.text('Obre la pantalla')).dy),
      );
    });

    testWidgets('una guia de conceptes marca els passos amb un punt', (
      tester,
    ) async {
      final guide = _guideById('event-chat');
      await tester.pumpWidget(_realApp());
      await _open(tester, guide.id);

      expect(
        find.descendant(
          of: _steps(guide.id),
          matching: find.byKey(const ValueKey('help-guide-step-dot')),
        ),
        findsNWidgets(guide.steps.length),
      );
      expect(
        find.byKey(const ValueKey('help-guide-step-number')),
        findsNothing,
      );
      for (final step in guide.steps) {
        expect(find.text(step.title), findsOneWidget);
        expect(find.text(step.description), findsOneWidget);
      }
    });

    testWidgets('el número es llegeix sobre el primer i l’últim color', (
      tester,
    ) async {
      final guide = helpGuides(_strings('ca')).first;
      await tester.pumpWidget(_realApp());
      await _open(tester, guide.id);

      final avatars = tester
          .widgetList<CircleAvatar>(
            find.byKey(const ValueKey('help-guide-step-number')),
          )
          .toList();
      expect(avatars.first.backgroundColor, CaliuColors.amber);
      expect(avatars.last.backgroundColor, CaliuColors.red);
      Color numberColor(CircleAvatar avatar) =>
          ((avatar.child! as Text).style!.color)!;
      expect(numberColor(avatars.first), CaliuColors.maroonDeep);
      expect(numberColor(avatars.last), Colors.white);
    });
  });

  group('radi i marge del check-in', () {
    for (final language in ['ca', 'es', 'en']) {
      testWidgets('surten de les constants de l’app («$language»)', (
        tester,
      ) async {
        await tester.pumpWidget(_realApp(language));
        await _open(tester, 'going');

        final checkIn = _strings(
          language,
        ).helpGuideGoingStep3Body(checkInRadiusMeters, checkInGrace.inMinutes);
        expect(find.text(checkIn), findsOneWidget);
        expect(checkIn, contains('200 m'));
        expect(checkIn, contains('30'));
      });
    }
  });

  group('accessibilitat', () {
    testWidgets('cada guia anuncia si està oberta o tancada', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_realApp());

      expect(
        await _semanticsOf(tester, 'search'),
        isSemantics(hasExpandedState: true, isExpanded: false),
      );

      await _open(tester, 'search');
      expect(
        await _semanticsOf(tester, 'search'),
        isSemantics(hasExpandedState: true, isExpanded: true),
      );
      expect(
        await _semanticsOf(tester, 'favorites'),
        isSemantics(hasExpandedState: true, isExpanded: false),
      );

      await _open(tester, 'favorites');
      expect(
        await _semanticsOf(tester, 'search'),
        isSemantics(hasExpandedState: true, isExpanded: false),
      );
      expect(
        await _semanticsOf(tester, 'favorites'),
        isSemantics(hasExpandedState: true, isExpanded: true),
      );
      semantics.dispose();
    });

    testWidgets('el punt dels conceptes no es llegeix', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_realApp());
      await _open(tester, 'achievements');

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('help-guide-step-dot')).first,
          matching: find.byWidgetPredicate((widget) => widget is Semantics),
        ),
        findsNothing,
      );
      expect(
        find.ancestor(
          of: find.byKey(const ValueKey('help-guide-step-dot')).first,
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });
}

HelpGuide _guideById(String id) =>
    helpGuides(_strings('ca')).singleWhere((guide) => guide.id == id);

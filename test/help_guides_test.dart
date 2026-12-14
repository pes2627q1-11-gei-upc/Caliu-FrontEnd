import 'package:caliu/help/help_facts.dart';
import 'package:caliu/help/help_guides.dart';
import 'package:caliu/help/help_guides_screen.dart';
import 'package:caliu/help/help_screen.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/theme/caliu_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

Future<AppLocalizations> _strings([String language = 'ca']) =>
    AppLocalizations.delegate.load(Locale(language));

Finder _expanded() => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.expanded == true,
);

void main() {
  group('helpGuides', () {
    for (final language in ['ca', 'es', 'en']) {
      test('$language: 6 guies amb títol, subtítol i 4 passos', () async {
        final guides = helpGuides(await _strings(language));
        expect(guides, hasLength(6));
        expect(guides.map((guide) => guide.id).toSet(), hasLength(6));
        for (final guide in guides) {
          expect(guide.title.trim(), isNotEmpty, reason: guide.id);
          expect(guide.subtitle.trim(), isNotEmpty, reason: guide.id);
          expect(guide.steps, hasLength(4), reason: guide.id);
          for (final step in guide.steps) {
            expect(step.title.trim(), isNotEmpty, reason: guide.id);
            expect(step.description.trim(), isNotEmpty, reason: guide.id);
          }
        }
      });
    }

    test('hi ha guies de processos i de conceptes', () async {
      final guides = helpGuides(await _strings());
      expect(guides.where((guide) => guide.ordered), isNotEmpty);
      expect(guides.where((guide) => !guide.ordered), isNotEmpty);
    });

    test('el pas del check-in porta el radi de HelpFacts', () async {
      final going = helpGuides(await _strings())
          .singleWhere((guide) => guide.id == 'going');
      expect(
        going.steps[2].description,
        contains('${HelpFacts.checkInRadiusMeters} m'),
      );
    });
  });

  group('guideStepColor', () {
    test('va del groc del primer pas al vermell de l’últim', () {
      expect(guideStepColor(0, 4), CaliuColors.amber);
      expect(guideStepColor(3, 4), CaliuColors.red);
      expect(guideStepColor(0, 1), CaliuColors.amber);
      final middle = guideStepColor(1, 3);
      expect(middle, isNot(CaliuColors.amber));
      expect(middle, isNot(CaliuColors.red));
    });
  });

  group('Pantalla de guies', () {
    testWidgets('el menú d’ajuda obre les guies', (tester) async {
      await tester.pumpWidget(const LocalizedTestApp(home: HelpMenuScreen()));
      await tester.tap(find.byKey(const ValueKey('help-section-guides')));
      await tester.pumpAndSettle();
      expect(find.byType(HelpGuidesScreen), findsOneWidget);
      expect(find.text('Guies d\'ús'), findsOneWidget);
    });

    testWidgets('acordió exclusiu, passos numerats o amb punt', (tester) async {
      final strings = await _strings();
      await tester.pumpWidget(const LocalizedTestApp(home: HelpGuidesScreen()));
      expect(_expanded(), findsNothing);
      expect(find.text(strings.helpGuideFindSubtitle), findsOneWidget);

      await tester.tap(find.text(strings.helpGuideFindTitle));
      await tester.pumpAndSettle();
      expect(find.text(strings.helpGuideFindStep1Title), findsOneWidget);
      for (final number in ['1', '2', '3', '4']) {
        expect(find.text(number), findsOneWidget);
      }

      // El número està centrat amb el pas sencer, no amb el títol.
      final number = tester.getCenter(find.text('1')).dy;
      final row = find.ancestor(of: find.text('1'), matching: find.byType(Row));
      expect(number, closeTo(tester.getCenter(row.first).dy, 0.5));
      expect(
        number,
        greaterThan(
          tester.getCenter(find.text(strings.helpGuideFindStep1Title)).dy,
        ),
      );

      await tester.ensureVisible(find.text(strings.helpGuideAssistantTitle));
      await tester.tap(find.text(strings.helpGuideAssistantTitle));
      await tester.pumpAndSettle();
      expect(find.text(strings.helpGuideFindStep1Title), findsNothing);
      expect(find.text(strings.helpGuideAssistantStep1Title), findsOneWidget);
      expect(find.text('•'), findsNWidgets(4));
      expect(find.text('1'), findsNothing);
      expect(_expanded(), findsOneWidget);

      await tester.ensureVisible(find.text(strings.helpGuideAssistantTitle));
      await tester.tap(find.text(strings.helpGuideAssistantTitle));
      await tester.pumpAndSettle();
      expect(_expanded(), findsNothing);
    });
  });
}

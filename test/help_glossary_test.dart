import 'package:caliu/help/help_facts.dart';
import 'package:caliu/help/help_glossary.dart';
import 'package:caliu/help/help_glossary_screen.dart';
import 'package:caliu/help/help_screen.dart';
import 'package:caliu/help/help_text.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

Future<AppLocalizations> _strings([String language = 'ca']) =>
    AppLocalizations.delegate.load(Locale(language));

String _definition(List<HelpTerm> terms, String name) =>
    terms.singleWhere((term) => term.term == name).definition;

void main() {
  group('helpGlossary', () {
    for (final language in ['ca', 'es', 'en']) {
      test('$language: termes únics, amb definició', () async {
        final terms = helpGlossary(await _strings(language));
        expect(terms.length, greaterThanOrEqualTo(15));
        expect(terms.map((term) => term.term).toSet(), hasLength(terms.length));
        for (final term in terms) {
          expect(term.definition.trim(), isNotEmpty, reason: term.term);
        }
      });
    }

    test('fa servir els mateixos noms que la interfície', () async {
      final strings = await _strings();
      final names = helpGlossary(strings).map((term) => term.term);
      expect(
        names,
        containsAll([
          strings.profileGoingTab,
          strings.profileSavedTab,
          strings.navForYou,
          strings.navMap,
          strings.profileHistoryTab,
          strings.eventFinished,
        ]),
      );
    });

    test('les definicions porten les xifres de HelpFacts', () async {
      final strings = await _strings();
      final terms = helpGlossary(strings);
      expect(
        _definition(terms, strings.helpTermCheckInName),
        contains('${HelpFacts.checkInRadiusMeters} m'),
      );
      expect(
        _definition(terms, strings.helpTermReminderName),
        contains('${HelpFacts.reminderLeadMinutes} minuts'),
      );
      expect(
        _definition(terms, strings.helpTermGettingThereName),
        contains(HelpFacts.mobilityArea),
      );
    });
  });

  group('filterGlossary', () {
    test('ordena alfabèticament sense mirar accents ni majúscules', () {
      final sorted = filterGlossary([
        (term: 'Èxit', definition: 'x'),
        (term: 'assoliment', definition: 'x'),
        (term: 'Zona', definition: 'x'),
        (term: 'Ebre', definition: 'x'),
      ], '').map((term) => term.term);
      expect(sorted, ['assoliment', 'Ebre', 'Èxit', 'Zona']);
    });

    test('la cerca mira el nom i la definició', () async {
      final strings = await _strings();
      final terms = helpGlossary(strings);
      expect(filterGlossary(terms, 'bici').map((term) => term.term), [
        strings.helpTermGettingThereName,
      ]);
      expect(
        filterGlossary(terms, 'CHECK-IN').map((term) => term.term),
        contains(strings.helpTermCheckInName),
      );
      expect(filterGlossary(terms, 'zzz'), isEmpty);
    });

    test('el resultat de tots els idiomes queda ordenat', () async {
      for (final language in ['ca', 'es', 'en']) {
        final names = filterGlossary(
          helpGlossary(await _strings(language)),
          '',
        ).map((term) => foldHelpText(term.term)).toList();
        expect(names, [...names]..sort(), reason: language);
      }
    });
  });

  group('Pantalla del glossari', () {
    testWidgets('el menú l’obre i la cerca filtra', (tester) async {
      final strings = await _strings();
      await tester.pumpWidget(const LocalizedTestApp(home: HelpMenuScreen()));
      await tester.tap(find.byKey(const ValueKey('help-section-glossary')));
      await tester.pumpAndSettle();
      expect(find.byType(HelpGlossaryScreen), findsOneWidget);
      expect(find.text(strings.helpTermAchievementName), findsOneWidget);

      final search = find.byKey(const ValueKey('help-glossary-search'));
      await tester.enterText(search, 'bici');
      await tester.pumpAndSettle();
      expect(find.text(strings.helpTermGettingThereName), findsOneWidget);
      expect(find.text(strings.helpTermAchievementName), findsNothing);

      await tester.enterText(search, 'no existeix enlloc');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('help-glossary-empty')), findsOneWidget);
      expect(find.text('No s\'ha trobat cap terme'), findsOneWidget);
    });
  });
}

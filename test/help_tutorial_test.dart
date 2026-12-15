import 'package:caliu/help/help_facts.dart';
import 'package:caliu/help/help_screen.dart';
import 'package:caliu/help/help_tutorial.dart';
import 'package:caliu/help/help_tutorial_screen.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/theme/caliu_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

Future<AppLocalizations> _strings([String language = 'ca']) =>
    AppLocalizations.delegate.load(Locale(language));

const _next = ValueKey('help-tutorial-next');
const _previous = ValueKey('help-tutorial-previous');

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

bool _filled(WidgetTester tester, int segment) {
  final box = tester.widget<Container>(
    find.byKey(ValueKey('help-tutorial-segment-$segment')),
  );
  return (box.decoration! as BoxDecoration).color == CaliuColors.red;
}

void main() {
  group('helpTutorial', () {
    for (final language in ['ca', 'es', 'en']) {
      test('$language: 5 passos amb títol, descripció i 3 consells', () async {
        final steps = helpTutorial(await _strings(language));
        expect(steps, hasLength(5));
        for (final step in steps) {
          expect(step.title.trim(), isNotEmpty);
          expect(step.description.trim(), isNotEmpty);
          expect(step.tips, hasLength(3));
          expect(step.tips.every((tip) => tip.trim().isNotEmpty), isTrue);
        }
      });
    }

    test('el consell del check-in porta el radi de HelpFacts', () async {
      final steps = helpTutorial(await _strings());
      expect(steps[3].tips[1], contains('${HelpFacts.checkInRadiusMeters} m'));
    });
  });

  group('Pantalla del tutorial', () {
    testWidgets('el menú d’ajuda l’obre', (tester) async {
      await tester.pumpWidget(const LocalizedTestApp(home: HelpMenuScreen()));
      await tester.tap(find.byKey(const ValueKey('help-section-tutorial')));
      await tester.pumpAndSettle();
      expect(find.byType(HelpTutorialScreen), findsOneWidget);
    });

    testWidgets('endavant, enrere, acabar i tornar a començar', (tester) async {
      final strings = await _strings();
      await tester.pumpWidget(
        const LocalizedTestApp(home: HelpTutorialScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pas 1 de 5'), findsOneWidget);
      expect(find.text(strings.helpTutorialWelcomeTitle), findsOneWidget);
      expect(
        tester.widget<IconButton>(find.byKey(_previous)).onPressed,
        isNull,
      );
      expect(_filled(tester, 0), isTrue);
      expect(_filled(tester, 1), isFalse);
      final nextTop = tester.getTopLeft(find.byKey(_next));

      await _tap(tester, _next);
      expect(find.text('Pas 2 de 5'), findsOneWidget);
      expect(find.text(strings.helpTutorialDiscoverTitle), findsOneWidget);
      expect(_filled(tester, 1), isTrue);
      // The main button does not move from one step to another.
      expect(tester.getTopLeft(find.byKey(_next)), nextTop);

      await _tap(tester, _previous);
      expect(find.text('Pas 1 de 5'), findsOneWidget);

      for (var i = 0; i < 4; i++) {
        await _tap(tester, _next);
      }
      expect(find.text('Pas 5 de 5'), findsOneWidget);
      expect(find.text(strings.helpTutorialFinish), findsOneWidget);
      expect(find.text(strings.helpTutorialNext), findsNothing);

      await _tap(tester, _next);
      expect(find.byKey(const ValueKey('help-tutorial-done')), findsOneWidget);
      expect(find.text(strings.helpTutorialDoneTitle), findsOneWidget);

      await _tap(tester, const ValueKey('help-tutorial-restart'));
      expect(find.text('Pas 1 de 5'), findsOneWidget);
    });

    testWidgets('en anglès el comptador es tradueix', (tester) async {
      await tester.pumpWidget(
        const LocalizedTestApp(
          locale: Locale('en'),
          home: HelpTutorialScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 5'), findsOneWidget);
    });
  });
}

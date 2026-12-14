import 'package:caliu/data/help_guides.dart';
import 'package:caliu/help_guides_screen.dart';
import 'package:flutter/material.dart';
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

void main() {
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
}

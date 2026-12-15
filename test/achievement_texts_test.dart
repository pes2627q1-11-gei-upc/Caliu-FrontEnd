import 'package:caliu/achievements_screen.dart';
import 'package:caliu/data/achievements_api.dart';
import 'package:caliu/l10n/achievement_texts.dart';
import 'package:caliu/l10n/app_localizations_ca.dart';
import 'package:caliu/l10n/app_localizations_en.dart';
import 'package:caliu/l10n/app_localizations_es.dart';
import 'package:caliu/widgets/achievement_unlocked_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

Achievement _medal(String id, {int target = 5}) => Achievement(
  id: id,
  title: 'Títol del servidor',
  description: 'Descripció del servidor',
  target: target,
);

void main() {
  group('Noms i regles de les medalles en cada idioma', () {
    test(
      'cada medalla del catàleg té el text en català, castellà i anglès',
      () {
        for (final medal in sampleAchievements) {
          for (final strings in [
            AppLocalizationsCa(),
            AppLocalizationsEs(),
            AppLocalizationsEn(),
          ]) {
            expect(
              achievementTitle(medal, strings),
              isNot('Títol del servidor'),
            );
            expect(achievementDescription(medal, strings), isNotEmpty);
          }
        }
      },
    );

    test('en català coincideix amb el catàleg del backend', () {
      final ca = AppLocalizationsCa();
      for (final medal in sampleAchievements) {
        expect(achievementTitle(medal, ca), medal.title);
        expect(achievementDescription(medal, ca), medal.description);
      }
    });

    test('tradueix el nom i la regla amb el límit del servidor', () {
      final museums = _medal('museums', target: 4);
      expect(
        achievementTitle(museums, AppLocalizationsEs()),
        'Amante de los museos',
      );
      expect(
        achievementDescription(museums, AppLocalizationsEs()),
        'Asiste a 4 exposiciones.',
      );
      expect(achievementTitle(museums, AppLocalizationsEn()), 'Museum lover');
      expect(
        achievementDescription(museums, AppLocalizationsEn()),
        'Attend 4 exhibitions.',
      );
      expect(
        achievementDescription(
          _medal('explorer', target: 1),
          AppLocalizationsCa(),
        ),
        'Assisteix a 1 acte cultural.',
      );
    });

    test('una medalla nova del servidor es mostra tal com arriba', () {
      final unknown = _medal('night-owl');
      expect(
        achievementTitle(unknown, AppLocalizationsEn()),
        'Títol del servidor',
      );
      expect(
        achievementDescription(unknown, AppLocalizationsEn()),
        'Descripció del servidor',
      );
    });
  });

  testWidgets('la pantalla d’assoliments surt en castellà', (tester) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('es'),
        home: AchievementsScreen(
          api: MockAchievementsApi(latency: Duration.zero),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Primeros pasos'), findsOneWidget);
    expect(find.text('Primeres passes'), findsNothing);

    await tester.tap(find.text('Amante de los museos'));
    await tester.pumpAndSettle();
    expect(find.text('Asiste a 3 exposiciones.'), findsOneWidget);
  });

  testWidgets('l’avís de medalla aconseguida surt en anglès', (tester) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('en'),
        home: Scaffold(
          body: AchievementUnlockedDialog(
            achievements: [sampleAchievements.first],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('First steps'), findsOneWidget);
    expect(find.text('Attend your first cultural event.'), findsOneWidget);
  });
}

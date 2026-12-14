import 'package:caliu/data/event_when.dart';
import 'package:caliu/help/help_facts.dart';
import 'package:caliu/help/help_faq.dart';
import 'package:caliu/help/help_faq_screen.dart';
import 'package:caliu/help/help_screen.dart';
import 'package:caliu/help/help_text.dart';
import 'package:caliu/help_guides_screen.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/localized_test_app.dart';

Future<AppLocalizations> _strings([String language = 'ca']) =>
    AppLocalizations.delegate.load(Locale(language));

HelpFaq _faq(String id, List<HelpFaq> faqs) =>
    faqs.singleWhere((faq) => faq.id == id);

Future<void> _pumpFaqs(WidgetTester tester, {String? initialFaqId}) async {
  await tester.pumpWidget(
    LocalizedTestApp(home: HelpFaqScreen(initialFaqId: initialFaqId)),
  );
  await tester.pumpAndSettle();
}

Finder _expanded() => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.expanded == true,
);

void main() {
  test('HelpFacts fa servir les regles de check-in de l’app', () {
    expect(HelpFacts.checkInRadiusMeters, checkInRadiusMeters);
    expect(HelpFacts.checkInMarginMinutes, checkInGrace.inMinutes);
  });

  group('foldHelpText i helpTextMatches', () {
    test('treu majúscules i accents', () {
      expect(
        foldHelpText('Què ÉS l’Agenda · Façana Niño'),
        "que es l'agenda  facana nino",
      );
    });

    test('la cerca buida ho accepta tot i la resta no mira accents', () {
      expect(helpTextMatches('Qualsevol cosa', '   '), isTrue);
      expect(
        helpTextMatches('Per què no puc fer check-in?', 'PER QUE'),
        isTrue,
      );
      expect(helpTextMatches('Assoliments', 'xat'), isFalse);
    });
  });

  group('helpFaqs', () {
    for (final language in ['ca', 'es', 'en']) {
      test('$language: totes les preguntes tenen text i id únic', () async {
        final faqs = helpFaqs(await _strings(language));
        expect(faqs.map((faq) => faq.id).toSet(), hasLength(faqs.length));
        for (final faq in faqs) {
          expect(faq.question.trim(), isNotEmpty, reason: faq.id);
          expect(faq.answer.trim(), isNotEmpty, reason: faq.id);
        }
        // Cada categoria té almenys dues preguntes.
        for (final category in FaqCategory.values) {
          expect(
            faqs.where((faq) => faq.category == category).length,
            greaterThanOrEqualTo(2),
            reason: '$language $category',
          );
        }
      });
    }

    test('les respostes porten les xifres de HelpFacts', () async {
      final faqs = helpFaqs(await _strings());
      expect(
        _faq(HelpFaqIds.checkIn, faqs).answer,
        allOf(
          contains('${HelpFacts.checkInRadiusMeters} m'),
          contains('${HelpFacts.checkInMarginMinutes} minuts'),
        ),
      );
      expect(
        _faq(HelpFaqIds.mobility, faqs).answer,
        contains(HelpFacts.mobilityArea),
      );
      expect(
        _faq('reminders', faqs).answer,
        allOf(
          contains('${HelpFacts.dayBeforeReminderHour}:00'),
          contains('${HelpFacts.reminderLeadMinutes} minuts'),
          contains('${HelpFacts.allDayReminderHour}:00'),
        ),
      );
    });
  });

  group('filterFaqs', () {
    late List<HelpFaq> faqs;
    setUp(() async => faqs = helpFaqs(await _strings()));

    test('sense filtres, totes', () {
      expect(filterFaqs(faqs, null, ''), hasLength(faqs.length));
    });

    test('per categoria', () {
      final account = filterFaqs(faqs, FaqCategory.account, '');
      expect(account, isNotEmpty);
      expect(
        account.every((faq) => faq.category == FaqCategory.account),
        isTrue,
      );
    });

    test('el text també busca a la resposta i sense accents', () {
      final found = filterFaqs(faqs, null, 'bicing').map((faq) => faq.id);
      expect(found, contains(HelpFaqIds.mobility));
      expect(
        filterFaqs(faqs, null, 'PER QUE NO PUC').map((faq) => faq.id),
        contains(HelpFaqIds.checkIn),
      );
    });

    test('combina categoria i text', () {
      expect(filterFaqs(faqs, FaqCategory.account, 'bicing'), isEmpty);
    });
  });

  group('HelpSection', () {
    test('fromName reconeix les seccions i rebutja la resta', () {
      expect(HelpSection.fromName('guides'), HelpSection.guides);
      expect(HelpSection.fromName('faqs'), HelpSection.faqs);
      expect(HelpSection.fromName('glossary'), HelpSection.glossary);
      expect(HelpSection.fromName('tutorial'), HelpSection.tutorial);
      expect(HelpSection.fromName('contact'), HelpSection.contact);
      expect(HelpSection.fromName('no-existeix'), isNull);
      expect(HelpSection.fromName(null), isNull);
    });
  });

  group('Menú d’ajuda', () {
    testWidgets('l’entrada del perfil obre el menú i el menú la secció', (
      tester,
    ) async {
      await tester.pumpWidget(
        const LocalizedTestApp(home: Scaffold(body: HelpEntryTile())),
      );
      expect(find.text('Ajuda'), findsOneWidget);
      expect(find.text('Guies i preguntes'), findsOneWidget);

      await tester.tap(find.byKey(const Key('open-help')));
      await tester.pumpAndSettle();
      expect(find.byType(HelpMenuScreen), findsOneWidget);
      for (final section in HelpSection.values) {
        expect(
          find.byKey(ValueKey('help-section-${section.name}')),
          findsOneWidget,
        );
      }

      await tester.tap(find.byKey(const ValueKey('help-section-faqs')));
      await tester.pumpAndSettle();
      expect(find.byType(HelpFaqScreen), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(HelpMenuScreen), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('help-section-guides')));
      await tester.pumpAndSettle();
      expect(find.byType(HelpGuidesScreen), findsOneWidget);
      expect(find.text('Guies d’ús'), findsOneWidget);
    });

    testWidgets('openHelp amb secció obre la pregunta per sobre del menú', (
      tester,
    ) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => openHelp(
                context,
                section: HelpSection.faqs,
                faqId: HelpFaqIds.mobility,
              ),
              child: const Text('obre'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('obre'));
      await tester.pumpAndSettle();

      expect(find.textContaining('WayGo'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(HelpMenuScreen), findsOneWidget);
    });

    testWidgets('en castellà i anglès el menú es tradueix', (tester) async {
      for (final (language, title) in [
        ('es', 'Preguntas frecuentes'),
        ('en', 'Frequently asked questions'),
      ]) {
        await tester.pumpWidget(
          LocalizedTestApp(
            locale: Locale(language),
            home: const HelpMenuScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget, reason: language);
      }
    });
  });

  group('Pantalla de preguntes freqüents', () {
    testWidgets('només hi ha una pregunta oberta alhora', (tester) async {
      final strings = await _strings();
      await _pumpFaqs(tester);
      expect(_expanded(), findsNothing);

      await tester.tap(find.text(strings.helpFaqFindQuestion));
      await tester.pumpAndSettle();
      expect(find.text(strings.helpFaqFindAnswer), findsOneWidget);
      expect(_expanded(), findsOneWidget);

      await tester.tap(find.text(strings.helpFaqDataQuestion));
      await tester.pumpAndSettle();
      expect(find.text(strings.helpFaqFindAnswer), findsNothing);
      expect(find.text(strings.helpFaqDataAnswer), findsOneWidget);

      // Tornar a tocar-la la tanca.
      await tester.tap(find.text(strings.helpFaqDataQuestion));
      await tester.pumpAndSettle();
      expect(_expanded(), findsNothing);
    });

    testWidgets('la categoria filtra les preguntes', (tester) async {
      final strings = await _strings();
      await _pumpFaqs(tester);

      await tester.ensureVisible(find.text(strings.helpFaqCategoryTechnical));
      await tester.tap(find.text(strings.helpFaqCategoryTechnical));
      await tester.pumpAndSettle();
      expect(find.text(strings.helpFaqSlowQuestion), findsOneWidget);
      expect(find.text(strings.helpFaqFindQuestion), findsNothing);

      await tester.ensureVisible(find.text(strings.helpFaqCategoryAll));
      await tester.tap(find.text(strings.helpFaqCategoryAll));
      await tester.pumpAndSettle();
      expect(find.text(strings.helpFaqFindQuestion), findsOneWidget);
    });

    testWidgets('la cerca filtra i, sense resultats, ho diu', (tester) async {
      final strings = await _strings();
      await _pumpFaqs(tester);
      final search = find.byKey(const ValueKey('help-faq-search'));

      await tester.enterText(search, 'contrasenya');
      await tester.pumpAndSettle();
      expect(find.text(strings.helpFaqPasswordQuestion), findsOneWidget);
      expect(find.text(strings.helpFaqFindQuestion), findsNothing);

      await tester.enterText(search, 'xyz no hi és');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('help-faq-empty')), findsOneWidget);
      expect(find.text('No s\'ha trobat cap pregunta'), findsOneWidget);
    });

    testWidgets('initialFaqId obre la pregunta en entrar', (tester) async {
      final strings = await _strings();
      await _pumpFaqs(tester, initialFaqId: 'password');
      expect(find.text(strings.helpFaqPasswordAnswer), findsOneWidget);
    });
  });
}

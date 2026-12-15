import 'package:caliu/data/event_when.dart';
import 'package:caliu/data/help_guides.dart';
import 'package:caliu/data/share_links_api.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _languages = ['ca', 'es', 'en'];

AppLocalizations _strings(String language) =>
    lookupAppLocalizations(Locale(language));

HelpGuide _guide(AppLocalizations strings, String id) =>
    helpGuides(strings).singleWhere((guide) => guide.id == id);

String _text(HelpGuide guide) =>
    guide.steps.map((step) => '${step.title} ${step.description}').join(' ');

void main() {
  for (final language in _languages) {
    group('guies en «$language»', () {
      final strings = _strings(language);
      final guides = helpGuides(strings);

      test('hi ha les 6 guies, en ordre', () {
        expect(guides.map((guide) => guide.id), [
          'search',
          'favorites',
          'going',
          'event-chat',
          'assistant',
          'achievements',
        ]);
      });

      test('les de procés tenen 4–5 passos i les de conceptes, 4', () {
        for (final guide in guides) {
          if (guide.ordered) {
            expect(
              guide.steps.length,
              inInclusiveRange(4, 5),
              reason: guide.id,
            );
          } else {
            expect(guide.steps, hasLength(4), reason: guide.id);
          }
        }
        expect(
          guides.where((guide) => guide.ordered).map((guide) => guide.id),
          ['search', 'favorites', 'going'],
        );
      });

      test('cap text no és buit ni es repeteix dins d’una guia', () {
        for (final guide in guides) {
          expect(guide.title.trim(), isNotEmpty);
          expect(guide.subtitle.trim(), isNotEmpty);
          expect(guide.subtitle, isNot(contains('\n')));
          final titles = guide.steps.map((step) => step.title).toList();
          expect(titles.toSet(), hasLength(titles.length), reason: guide.id);
          for (final step in guide.steps) {
            expect(step.title.trim(), isNotEmpty);
            expect(step.description.trim(), isNotEmpty);
          }
        }
      });

      test('el check-in fa servir el radi i el marge de l’app', () {
        final checkIn = _guide(strings, 'going').steps[2].description;
        expect(checkIn, contains('$checkInRadiusMeters m'));
        expect(checkIn, contains('${checkInGrace.inMinutes}'));
        expect(checkIn, isNot(contains('{')));
      });

      test('la selecció per compartir fa servir el màxim de l’app', () {
        final select = _guide(strings, 'favorites').steps[2].description;
        expect(select, contains('$shareLinkMaxEvents'));
      });

      test('fa servir els mateixos noms que la interfície', () {
        expect(
          _text(_guide(strings, 'going')),
          contains(strings.goingButtonInactive),
        );
        expect(
          _text(_guide(strings, 'going')),
          contains(strings.checkInButton),
        );
        expect(
          _text(_guide(strings, 'going')),
          contains(strings.profileHistoryTab),
        );
        expect(
          _text(_guide(strings, 'search')),
          contains(strings.searchFilter),
        );
        expect(_text(_guide(strings, 'search')), contains(strings.searchApply));
        expect(
          _text(_guide(strings, 'favorites')),
          contains(strings.profileSavedTab),
        );
        expect(
          _text(_guide(strings, 'favorites')),
          contains(strings.favoritesSelect),
        );
        expect(
          _text(_guide(strings, 'favorites')),
          contains(strings.favoritesShareSelected),
        );
        expect(
          _text(_guide(strings, 'event-chat')),
          contains(strings.eventChatDeleteAction),
        );
        expect(
          _text(_guide(strings, 'event-chat')),
          contains(strings.eventChatMessageRemoved),
        );
        expect(
          _text(_guide(strings, 'assistant')),
          contains(strings.chatUnderstood),
        );
        expect(
          _text(_guide(strings, 'assistant')),
          contains(strings.chatNewConversation),
        );
        expect(
          _text(_guide(strings, 'achievements')),
          contains(strings.achievementUnlockedView),
        );
      });
    });
  }

  test('els avisos del check-in fan servir les mateixes constants', () {
    for (final language in _languages) {
      final strings = _strings(language);
      expect(strings.checkInTooFar(checkInRadiusMeters), contains('200 m'));
      expect(
        strings.checkInOutsideTimeWindow(checkInGrace.inMinutes),
        contains('30'),
      );
    }
  });
}

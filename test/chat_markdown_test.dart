import 'support/localized_test_app.dart';

import 'dart:convert';

import 'package:caliu/data/chat_api.dart';
import 'package:caliu/data/chat_message.dart';
import 'package:caliu/data/chat_plan.dart';
import 'package:caliu/data/event.dart';
import 'package:caliu/widgets/chat/chat_bubble.dart';
import 'package:caliu/widgets/chat/chat_event_card.dart';
import 'package:caliu/widgets/chat/chat_filters_row.dart';
import 'package:caliu/widgets/chat/chat_itinerary_card.dart';
import 'package:caliu/widgets/chat/chat_markdown.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'chat_test_helpers.dart';

/// Divendres 20 de novembre de 2026 al matí.
final _now = DateTime(2026, 11, 20, 10);

const _planJson = {
  'date': '2026-11-21',
  'steps': [
    {
      'order': 1,
      'id': 'evt-1',
      'title': 'Visita guiada al Call',
      'start': '2026-11-21T10:30:00+01:00',
      'end': '2026-11-21T12:00:00+01:00',
      'venue': 'Call jueu',
      'address': '',
      'municipality': 'Girona',
      'coordinates': [2.8259, 41.9875],
      'distanceKm': null,
      'travelMinutes': null,
      'url': '',
    },
  ],
};

Future<void> _pumpBubble(
  WidgetTester tester,
  ChatMessage message, {
  Future<void> Function(Uri)? onOpenLink,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ChatBubble(
            message: message,
            now: _now,
            onOpenEvent: (_) {},
            onOpenLink: onOpenLink,
          ),
        ),
      ),
    ),
  );
}

ChatMessage _assistant(String text, {List<Event> events = const []}) =>
    ChatMessage(
      id: 'a1',
      role: ChatRole.assistant,
      text: text,
      events: events,
    );

/// Tots els fragments de text pintats (dels `Text.rich` del Markdown).
List<TextSpan> _spans(WidgetTester tester) {
  final spans = <TextSpan>[];
  for (final text in tester.widgetList<Text>(find.byType(Text))) {
    text.textSpan?.visitChildren((span) {
      if (span is TextSpan) spans.add(span);
      return true;
    });
  }
  return spans;
}

TextSpan _spanWithText(WidgetTester tester, String text) =>
    _spans(tester).firstWhere((span) => span.text == text);

void main() {
  group('ChatMarkdown.safeLink', () {
    test('només accepta enllaços http i https absoluts', () {
      expect(
        ChatMarkdown.safeLink('https://agenda.cat/a?b=1'),
        Uri.parse('https://agenda.cat/a?b=1'),
      );
      expect(ChatMarkdown.safeLink(' HTTP://agenda.cat '), isNotNull);
      for (final href in [
        null,
        '',
        'javascript:alert(1)',
        'tel:+34600000000',
        'mailto:hola@caliu.cat',
        'file:///etc/passwd',
        'intent://scan',
        '/esdeveniments/1',
        'agenda.cat',
        'https://',
      ]) {
        expect(ChatMarkdown.safeLink(href), isNull, reason: href);
      }
    });
  });

  group('Respostes de l\'assistent amb Markdown (#385)', () {
    testWidgets('la negreta es pinta en negreta i sense asteriscs', (
      tester,
    ) async {
      await _pumpBubble(tester, _assistant('Avui hi ha **jazz** al Born.'));

      expect(find.byType(ChatMarkdown), findsOneWidget);
      expect(find.text('Avui hi ha jazz al Born.'), findsOneWidget);
      expect(find.textContaining('**'), findsNothing);
      expect(
        _spanWithText(tester, 'jazz').style?.fontWeight,
        FontWeight.w700,
      );
    });

    testWidgets('cursiva i títols', (tester) async {
      await _pumpBubble(
        tester,
        _assistant('## Plans\n\nUn concert *gratuït*.'),
      );

      expect(find.text('Plans'), findsOneWidget);
      expect(find.textContaining('#'), findsNothing);
      expect(
        _spanWithText(tester, 'Plans').style?.fontWeight,
        FontWeight.w700,
      );
      expect(
        _spanWithText(tester, 'gratuït').style?.fontStyle,
        FontStyle.italic,
      );
    });

    testWidgets('una llista mostra un element per línia amb pics', (
      tester,
    ) async {
      await _pumpBubble(
        tester,
        _assistant('Opcions:\n\n- Concert\n- Teatre\n- Cinema'),
      );

      expect(find.text('Opcions:'), findsOneWidget);
      for (final item in ['Concert', 'Teatre', 'Cinema']) {
        expect(find.text(item), findsOneWidget);
      }
      expect(find.text('•'), findsNWidgets(3));
      expect(find.textContaining('- '), findsNothing);
      final first = tester.getTopLeft(find.text('Concert'));
      final last = tester.getTopLeft(find.text('Cinema'));
      expect(first.dy, lessThan(last.dy));
    });

    testWidgets('un enllaç http s\'obre amb el callback', (tester) async {
      final opened = <Uri>[];
      await _pumpBubble(
        tester,
        _assistant('Més informació [aquí](https://agenda.cat/e/1).'),
        onOpenLink: (uri) async => opened.add(uri),
      );

      expect(find.text('Més informació aquí.'), findsOneWidget);
      expect(find.textContaining('https://'), findsNothing);
      final link = _spanWithText(tester, 'aquí');
      expect(link.style?.decoration, TextDecoration.underline);

      (link.recognizer! as TapGestureRecognizer).onTap!();
      await tester.pump();
      expect(opened, [Uri.parse('https://agenda.cat/e/1')]);
    });

    testWidgets('un enllaç que no és http/https no s\'obre', (tester) async {
      final opened = <Uri>[];
      await _pumpBubble(
        tester,
        _assistant('[Clica](javascript:alert(1)) o [truca](tel:600000000)'),
        onOpenLink: (uri) async => opened.add(uri),
      );

      for (final text in ['Clica', 'truca']) {
        final recognizer = _spanWithText(tester, text).recognizer;
        (recognizer as TapGestureRecognizer?)?.onTap?.call();
      }
      await tester.pump();
      expect(opened, isEmpty);
    });

    testWidgets('el text sense format es mostra igual i conserva els salts', (
      tester,
    ) async {
      await _pumpBubble(tester, _assistant('Hola!\nQuè et ve de gust?'));

      expect(find.byType(ChatMarkdown), findsOneWidget);
      expect(find.text('Hola!\nQuè et ve de gust?'), findsOneWidget);
    });

    testWidgets('el text de l\'assistent es pot seleccionar', (tester) async {
      await _pumpBubble(tester, _assistant('**Hola**, tens plans?'));

      expect(
        find.ancestor(
          of: find.text('Hola, tens plans?'),
          matching: find.byType(SelectionArea),
        ),
        findsOneWidget,
      );
    });

    testWidgets('les imatges no es carreguen: només el text alternatiu', (
      tester,
    ) async {
      await _pumpBubble(
        tester,
        _assistant('![Cartell del concert](https://example.com/a.png)'),
      );

      expect(find.byType(Image), findsNothing);
      expect(find.text('Cartell del concert'), findsOneWidget);
    });

    testWidgets('el missatge de l\'usuari continua en text pla', (
      tester,
    ) async {
      await _pumpBubble(
        tester,
        const ChatMessage(
          id: 'u1',
          role: ChatRole.user,
          text: 'Vull **teatre**',
        ),
      );

      expect(find.byType(ChatMarkdown), findsNothing);
      expect(
        find.widgetWithText(SelectableText, 'Vull **teatre**'),
        findsOneWidget,
      );
    });

    testWidgets('amb itinerari només es mostra la introducció, amb format', (
      tester,
    ) async {
      await _pumpBubble(
        tester,
        ChatMessage(
          id: 'a1',
          role: ChatRole.assistant,
          text: 'Et proposo un **itinerari**:\n1. Visita\n2. Concert',
          plan: ChatPlan.fromJson(_planJson),
        ),
      );

      expect(find.text('Et proposo un itinerari:'), findsOneWidget);
      expect(find.textContaining('1. Visita'), findsNothing);
      expect(
        _spanWithText(tester, 'itinerari').style?.fontWeight,
        FontWeight.w700,
      );
      expect(find.byType(ChatItineraryCard), findsOneWidget);
    });
  });

  group('Conversa de l\'historial amb esdeveniments (#385)', () {
    final history = {
      'items': [
        {
          'id': '1',
          'role': 'user',
          'content': 'Plans per avui?',
          // Camps d'una resposta: en un missatge de l'usuari s'ignoren.
          'events': [eventJson],
        },
        {
          'id': '2',
          'role': 'assistant',
          'type': 'text',
          'content': 'Et recomano el **Concert al Parc**.',
          'events': [
            eventJson,
            'no-es-un-objecte',
            {'title': 'sense id'},
          ],
          'filters': {'timeOfDay': 'tarda'},
        },
        {
          'id': '3',
          'role': 'assistant',
          'type': 'plan',
          'content': 'Aquí tens un pla:\n1. Visita',
          'plan': _planJson,
        },
        {'id': '4', 'role': 'assistant', 'content': 'Només text'},
      ],
    };

    ChatApi api() => ChatApi(
      client: MockClient(
        (request) async => http.Response(
          jsonEncode(history),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
      baseUrl: 'http://api.test',
    );

    test('fetchMessages recupera targetes, filtres i itinerari', () async {
      final messages = await api().fetchMessages(token: 'tok', sessionId: 's1');

      expect(messages, hasLength(4));
      final user = messages[0];
      expect(user.events, isEmpty);
      expect(user.filters, isNull);

      final text = messages[1];
      expect(text.events.map((e) => e.id), ['evt-1']);
      expect(text.events.single.title, 'Concert al Parc');
      expect(text.filters?.timeOfDay, 'tarda');
      expect(text.plan, isNull);

      final plan = messages[2];
      expect(plan.plan?.steps.single.title, 'Visita guiada al Call');

      // Un backend que encara no els desa: només el text, com abans.
      final plain = messages[3];
      expect(plain.text, 'Només text');
      expect(plain.events, isEmpty);
      expect(plain.filters, isNull);
      expect(plain.plan, isNull);
    });

    testWidgets('la resposta reoberta té el mateix format i les targetes', (
      tester,
    ) async {
      final messages = await tester.runAsync(
        () => api().fetchMessages(token: 'tok', sessionId: 's1'),
      );

      await _pumpBubble(tester, messages![1]);

      expect(find.text('Et recomano el Concert al Parc.'), findsOneWidget);
      expect(find.textContaining('**'), findsNothing);
      expect(find.byType(ChatFiltersRow), findsOneWidget);
      expect(find.byType(ChatEventCard), findsOneWidget);
      expect(
        find.byKey(const ValueKey('chat-event-h2-evt-1')),
        findsOneWidget,
      );
    });
  });
}

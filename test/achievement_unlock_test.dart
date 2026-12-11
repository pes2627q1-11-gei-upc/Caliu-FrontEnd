import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/achievement_unlocks.dart';
import 'package:caliu/data/achievements_api.dart';
import 'package:caliu/data/check_in_api.dart';
import 'package:caliu/data/map_location.dart';
import 'package:caliu/widgets/check_in_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/check_in_fakes.dart';
import 'support/localized_test_app.dart';

Achievement _medal(String id, {required int progress, int target = 1}) =>
    Achievement(
      id: id,
      title: 'Medalla $id',
      description: 'Regla de $id',
      target: target,
      progress: progress,
    );

/// Retorna cada catàleg per ordre i compta les crides.
class _ScriptedAchievements implements AchievementsApi {
  _ScriptedAchievements(this.responses);

  final List<Object> responses;
  int calls = 0;

  @override
  Future<List<Achievement>> fetchAchievements() async {
    final response = responses[calls++];
    if (response is Exception) throw response;
    return response as List<Achievement>;
  }
}

/// La primera consulta queda aturada fins que el test la deixa acabar.
class _GatedAchievements implements AchievementsApi {
  _GatedAchievements(this.before, this.after);

  final List<Achievement> before;
  final List<Achievement> after;
  final gate = Completer<void>();
  int calls = 0;

  @override
  Future<List<Achievement>> fetchAchievements() async {
    if (calls++ == 0) {
      await gate.future;
      return before;
    }
    return after;
  }
}

Future<void> _checkIn(
  WidgetTester tester, {
  required AchievementsApi achievements,
  bool alreadyCheckedIn = false,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      home: Scaffold(
        body: CheckInButton(
          eventId: 'event-1',
          api: CheckInApi(
            session: CheckInSession(),
            client: MockClient(
              (_) async => http.Response(
                jsonEncode(checkInResponse(alreadyCheckedIn: alreadyCheckedIn)),
                alreadyCheckedIn ? 200 : 201,
              ),
            ),
          ),
          locationService: MapLocationService(
            isServiceEnabled: () async => true,
            checkPermission: () async => LocationPermission.whileInUse,
          ),
          currentPosition: () async => checkInPosition(),
          achievementsApi: achievements,
          achievementsBuilder: (_) =>
              const Scaffold(body: Text('Pantalla d’assoliments')),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const ValueKey('check-in-button')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('newlyUnlocked', () {
    test('només les que eren bloquejades i ara no', () {
      final before = [
        _medal('a', progress: 0),
        _medal('b', progress: 1),
        _medal('c', progress: 2, target: 5),
      ];
      final after = [
        _medal('a', progress: 1),
        _medal('b', progress: 2),
        _medal('c', progress: 3, target: 5),
      ];

      expect(newlyUnlocked(before, after).map((a) => a.id), ['a']);
    });

    test('una medalla nova al catàleg no compta', () {
      expect(newlyUnlocked(const [], [_medal('a', progress: 1)]), isEmpty);
    });

    test('mana l’estat que envia el servidor', () {
      const before = [
        Achievement(
          id: 'a',
          title: 'A',
          description: '',
          target: 1,
          progress: 1,
          unlockedByServer: false,
        ),
      ];
      const after = [
        Achievement(
          id: 'a',
          title: 'A',
          description: '',
          target: 1,
          progress: 1,
          unlockedByServer: true,
        ),
      ];

      expect(newlyUnlocked(before, after).map((a) => a.id), ['a']);
    });
  });

  group('CheckInButton: avís de medalles (tasca #250)', () {
    testWidgets('un check-in que desbloqueja una medalla mostra l’avís', (
      tester,
    ) async {
      final achievements = _ScriptedAchievements([
        [_medal('a', progress: 0), _medal('b', progress: 0, target: 5)],
        [_medal('a', progress: 1), _medal('b', progress: 1, target: 5)],
      ]);

      await _checkIn(tester, achievements: achievements);

      expect(achievements.calls, 2);
      expect(find.text('Assistència confirmada!'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('achievement-unlocked')),
        findsOneWidget,
      );
      expect(find.text('Has aconseguit una medalla!'), findsOneWidget);
      expect(find.text('Medalla a'), findsOneWidget);
      expect(find.text('Regla de a'), findsOneWidget);
      expect(find.text('Medalla b'), findsNothing);
    });

    testWidgets('«Veure assoliments» obre la pantalla d’assoliments', (
      tester,
    ) async {
      await _checkIn(
        tester,
        achievements: _ScriptedAchievements([
          [_medal('a', progress: 0)],
          [_medal('a', progress: 1)],
        ]),
      );

      await tester.tap(find.byKey(const ValueKey('achievement-unlocked-view')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('achievement-unlocked')), findsNothing);
      expect(find.text('Pantalla d’assoliments'), findsOneWidget);
    });

    testWidgets('«Tancar» torna a la fitxa', (tester) async {
      await _checkIn(
        tester,
        achievements: _ScriptedAchievements([
          [_medal('a', progress: 0), _medal('b', progress: 0)],
          [_medal('a', progress: 1), _medal('b', progress: 1)],
        ]),
      );
      expect(find.text('Has aconseguit 2 medalles!'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('achievement-unlocked-close')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('achievement-unlocked')), findsNothing);
      expect(find.text('Pantalla d’assoliments'), findsNothing);
      expect(find.byKey(const ValueKey('check-in-button')), findsOneWidget);
    });

    testWidgets('sense medalles noves no hi ha avís', (tester) async {
      await _checkIn(
        tester,
        achievements: _ScriptedAchievements([
          [_medal('a', progress: 1, target: 5)],
          [_medal('a', progress: 2, target: 5)],
        ]),
      );

      expect(find.text('Assistència confirmada!'), findsOneWidget);
      expect(find.byKey(const ValueKey('achievement-unlocked')), findsNothing);
    });

    testWidgets('si ja hi havia check-in, no torna a consultar ni avisa', (
      tester,
    ) async {
      final achievements = _ScriptedAchievements([
        [_medal('a', progress: 0)],
        [_medal('a', progress: 1)],
      ]);

      await _checkIn(
        tester,
        achievements: achievements,
        alreadyCheckedIn: true,
      );

      expect(achievements.calls, 1);
      expect(find.text('La teva assistència ja estava confirmada.'), findsOne);
      expect(find.byKey(const ValueKey('achievement-unlocked')), findsNothing);
    });

    testWidgets('si falla la consulta d’abans, el check-in va igual', (
      tester,
    ) async {
      final achievements = _ScriptedAchievements([
        const AchievementsApiException('Error de xarxa', statusCode: 503),
        [_medal('a', progress: 1)],
      ]);

      await _checkIn(tester, achievements: achievements);

      expect(achievements.calls, 1);
      expect(find.text('Assistència confirmada!'), findsOneWidget);
      expect(find.byKey(const ValueKey('achievement-unlocked')), findsNothing);
    });

    testWidgets('si falla la consulta de després, el check-in va igual', (
      tester,
    ) async {
      await _checkIn(
        tester,
        achievements: _ScriptedAchievements([
          [_medal('a', progress: 0)],
          const AchievementsApiException('Error de xarxa', statusCode: 503),
        ]),
      );

      expect(find.text('Assistència confirmada!'), findsOneWidget);
      expect(find.byKey(const ValueKey('achievement-unlocked')), findsNothing);
    });
    testWidgets('el POST espera la consulta d’abans (revisió de la PR #90)', (
      tester,
    ) async {
      final achievements = _GatedAchievements(
        [_medal('a', progress: 0)],
        [_medal('a', progress: 1)],
      );
      final posts = <http.Request>[];
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: CheckInButton(
              eventId: 'event-1',
              api: CheckInApi(
                session: CheckInSession(),
                client: MockClient((request) async {
                  posts.add(request);
                  return http.Response(jsonEncode(checkInResponse()), 201);
                }),
              ),
              locationService: MapLocationService(
                isServiceEnabled: () async => true,
                checkPermission: () async => LocationPermission.whileInUse,
              ),
              currentPosition: () async => checkInPosition(),
              achievementsApi: achievements,
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('check-in-button')));
      // Ubicació ja obtinguda, però la primera consulta encara no ha acabat.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(achievements.calls, 1);
      expect(posts, isEmpty);

      achievements.gate.complete();
      await tester.pumpAndSettle();

      expect(posts, hasLength(1));
      expect(achievements.calls, 2);
      expect(
        find.byKey(const ValueKey('achievement-unlocked')),
        findsOneWidget,
      );
      expect(find.text('Medalla a'), findsOneWidget);
    });
  });
}

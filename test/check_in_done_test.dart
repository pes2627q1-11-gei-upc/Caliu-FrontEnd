import 'dart:convert';

import 'package:caliu/data/activity_api.dart';
import 'package:caliu/data/check_in_api.dart';
import 'package:caliu/data/event.dart';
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

// #434: un cop fet el check-in, el botó ho mostra («Check-in fet», ple i
// amb un tic), com «Hi aniré» quan es marca.

const _button = ValueKey('check-in-button');

/// Assistències de l'usuari, comptant les consultes.
class _Activity implements ActivityApi {
  _Activity(this.eventIds, {this.error});

  final List<String> eventIds;
  final Object? error;
  var calls = 0;

  @override
  Future<List<ActivityEntry>> fetchActivity() async {
    calls++;
    if (error != null) throw error!;
    return [
      for (final id in eventIds)
        ActivityEntry(
          id: 'a-$id',
          event: Event(id: id, title: 'Concert'),
          at: DateTime.utc(2026, 12, 15, 18),
        ),
    ];
  }
}

MapLocationService _location() => MapLocationService(
  isServiceEnabled: () async => true,
  checkPermission: () async => LocationPermission.whileInUse,
);

void main() {
  late List<http.Request> requests;
  late http.Response Function() respond;

  CheckInApi api({String? token = 'jwt-test'}) => CheckInApi(
    client: MockClient((request) async {
      requests.add(request);
      return respond();
    }),
    session: CheckInSession(token),
  );

  Future<void> pump(
    WidgetTester tester, {
    required CheckInApi checkIn,
    required _Activity activity,
  }) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: CheckInButton(
            eventId: 'event-1',
            api: checkIn,
            activityApi: activity,
            locationService: _location(),
            currentPosition: () async => checkInPosition(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool done(WidgetTester tester) =>
      find.byType(FilledButton).evaluate().isNotEmpty &&
      find.text('Check-in fet').evaluate().isNotEmpty;

  setUp(() {
    // La preferència «Usar la meva ubicació» es llegeix de SharedPreferences.
    SharedPreferences.setMockInitialValues({});
    requests = [];
    respond = () => http.Response(jsonEncode(checkInResponse()), 201);
  });

  testWidgets('si ja hi havia fet check-in, la fitxa ho mostra en obrir-se', (
    tester,
  ) async {
    final activity = _Activity(['altre', 'event-1']);
    await pump(tester, checkIn: api(), activity: activity);

    expect(activity.calls, 1);
    expect(done(tester), isTrue);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    // Tornar-lo a tocar només ho recorda: ni GPS ni petició.
    await tester.tap(find.byKey(_button));
    await tester.pump();
    expect(
      find.text('La teva assistència ja estava confirmada.'),
      findsOneWidget,
    );
    expect(requests, isEmpty);
  });

  testWidgets('si no hi ha fet check-in, el botó és el de sempre', (
    tester,
  ) async {
    await pump(tester, checkIn: api(), activity: _Activity(['altre']));

    expect(done(tester), isFalse);
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.text('Fer check-in'), findsOneWidget);
  });

  testWidgets('fet el check-in, passa a «Check-in fet»', (tester) async {
    await pump(tester, checkIn: api(), activity: _Activity([]));
    expect(done(tester), isFalse);

    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();

    expect(requests, hasLength(1));
    expect(find.text('Assistència confirmada!'), findsOneWidget);
    expect(done(tester), isTrue);
  });

  testWidgets('si el servidor diu que ja estava fet, també ho mostra', (
    tester,
  ) async {
    respond = () =>
        http.Response(jsonEncode(checkInResponse(alreadyCheckedIn: true)), 200);
    await pump(tester, checkIn: api(), activity: _Activity([]));

    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();

    expect(done(tester), isTrue);
  });

  testWidgets('si el check-in falla, el botó no canvia', (tester) async {
    respond = () => http.Response(
      jsonEncode({'error': 'Massa lluny', 'code': 'CHECK_IN_TOO_FAR'}),
      422,
    );
    await pump(tester, checkIn: api(), activity: _Activity([]));

    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();

    expect(done(tester), isFalse);
    expect(find.byType(OutlinedButton), findsOneWidget);
  });

  testWidgets('sense sessió no es consulta l’activitat', (tester) async {
    final activity = _Activity(['event-1']);
    await pump(tester, checkIn: api(token: null), activity: activity);

    expect(activity.calls, 0);
    expect(done(tester), isFalse);
  });

  testWidgets('si no es pot consultar l’activitat, el botó funciona igual', (
    tester,
  ) async {
    await pump(
      tester,
      checkIn: api(),
      activity: _Activity([], error: Exception('xarxa')),
    );

    expect(done(tester), isFalse);
    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();
    expect(done(tester), isTrue);
  });

  testWidgets('també en castellà i en anglès', (tester) async {
    for (final (locale, label) in [
      (const Locale('es'), 'Check-in hecho'),
      (const Locale('en'), 'Checked in'),
    ]) {
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: locale,
          home: Scaffold(
            body: CheckInButton(
              key: ValueKey(locale),
              eventId: 'event-1',
              api: api(),
              activityApi: _Activity(['event-1']),
              locationService: _location(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(label), findsOneWidget);
    }
  });
}

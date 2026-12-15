import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/check_in_api.dart';
import 'package:caliu/data/location_preference.dart';
import 'package:caliu/data/map_location.dart';
import 'package:caliu/event_detail_screen.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/widgets/check_in_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/check_in_fakes.dart';
import 'support/localized_test_app.dart';

const _button = ValueKey('check-in-button');

MapLocationService _location({
  bool enabled = true,
  LocationPermission permission = LocationPermission.whileInUse,
  LocationPermission? requestResult,
  void Function()? onRequest,
  LocationPreference? preference,
}) => MapLocationService(
  isServiceEnabled: () async => enabled,
  checkPermission: () async => permission,
  requestPermission: () async {
    onRequest?.call();
    return requestResult ?? fail('No s’ha de demanar el permís');
  },
  preference: preference,
);

Future<LocationPreference> _preference({required bool enabled}) async {
  SharedPreferences.setMockInitialValues({
    LocationPreference.preferenceKey: enabled,
  });
  final preference = LocationPreference(
    preferences: await SharedPreferences.getInstance(),
  );
  addTearDown(preference.dispose);
  return preference;
}

Future<void> _pump(
  WidgetTester tester, {
  required CheckInApi api,
  String language = 'ca',
  MapLocationService? location,
  Future<Position> Function()? position,
  WidgetBuilder? loginBuilder,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: Locale(language),
      home: Scaffold(
        body: CheckInButton(
          eventId: 'event-1',
          api: api,
          locationService: location ?? _location(),
          currentPosition: position ?? () async => checkInPosition(),
          loginBuilder: loginBuilder,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(_button));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  // A login/permissions dialog keeps the operation pending; the indicator
  // keeps animating until the user decides.
  if (find.byType(AlertDialog).evaluate().isEmpty) {
    await tester.pumpAndSettle();
  }
}

CheckInApi _api(
  Future<http.Response> Function(http.Request) handler, {
  CheckInSession? session,
}) => CheckInApi(
  session: session ?? CheckInSession(),
  client: MockClient(handler),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final language in ['ca', 'es', 'en']) {
    testWidgets('$language: cada resultat HTTP té el missatge corresponent', (
      tester,
    ) async {
      final strings = await AppLocalizations.delegate.load(Locale(language));
      final cases = [
        (201, checkInResponse(), strings.checkInConfirmed),
        (
          200,
          checkInResponse(alreadyCheckedIn: true),
          strings.checkInAlreadyConfirmed,
        ),
        (422, {'code': 'CHECK_IN_TOO_FAR'}, strings.checkInTooFar(200)),
        (
          422,
          {'code': 'CHECK_IN_OUTSIDE_TIME_WINDOW'},
          strings.checkInOutsideTimeWindow(30),
        ),
        (422, {'code': 'CHECK_IN_LOW_ACCURACY'}, strings.checkInLowAccuracy),
        (422, {'code': 'CHECK_IN_NO_LOCATION'}, strings.checkInNoLocation),
        (400, {}, strings.checkInInvalidRequest),
        (401, {}, strings.checkInSessionRequired),
        (404, {}, strings.checkInNotFound),
        (500, {}, strings.checkInError),
        (422, {'code': 'UNKNOWN'}, strings.checkInError),
        (201, {}, strings.checkInResponseError),
      ];
      for (final (status, body, message) in cases) {
        await _pump(
          tester,
          language: language,
          api: _api((_) async => http.Response(jsonEncode(body), status)),
        );
        expect(
          find.text(message),
          findsWidgets,
          reason: '$language $status $body',
        );
        if (status == 401) {
          expect(find.byType(AlertDialog), findsOneWidget);
          await tester.tap(find.text(strings.favoritesNotNow));
          await tester.pumpAndSettle();
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    });

    testWidgets('$language: error de connexió', (tester) async {
      final strings = await AppLocalizations.delegate.load(Locale(language));
      await _pump(
        tester,
        language: language,
        api: _api((_) async => throw http.ClientException('offline')),
      );
      expect(find.text(strings.checkInNetworkError), findsOneWidget);
    });

    testWidgets('$language: errors GPS i permisos sense enviar HTTP', (
      tester,
    ) async {
      final strings = await AppLocalizations.delegate.load(Locale(language));
      final api = _api((_) async => fail('No ha d’enviar HTTP'));
      await _pump(
        tester,
        language: language,
        api: api,
        location: _location(enabled: false),
      );
      expect(find.text(strings.mapBannerServiceOff), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(
        tester,
        language: language,
        api: api,
        position: () async => throw TimeoutException('GPS'),
      );
      expect(find.text(strings.mapBannerGpsFailed), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(
        tester,
        language: language,
        api: api,
        location: _location(
          permission: LocationPermission.denied,
          requestResult: LocationPermission.denied,
        ),
      );
      expect(find.text(strings.checkInLocationRequired), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        tester.widget<OutlinedButton>(find.byKey(_button)).onPressed,
        isNotNull,
      );
    });
  }

  testWidgets(
    'càrrega des del GPS fins a la resposta; doble pulsació protegida',
    (tester) async {
      final position = Completer<Position>();
      final response = Completer<http.Response>();
      var calls = 0;
      final api = _api((request) {
        calls++;
        expect(jsonDecode(request.body), {
          'lat': 41.387,
          'lng': 2.1701,
          'accuracy': 12,
        });
        return response.future;
      });
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: CheckInButton(
              eventId: 'event-1',
              api: api,
              locationService: _location(),
              currentPosition: () => position.future,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_button));
      await tester.tap(find.byKey(_button));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<OutlinedButton>(find.byKey(_button)).onPressed,
        isNull,
      );
      expect(calls, 0);
      position.complete(checkInPosition());
      await tester.pump();
      expect(calls, 1);
      await tester.tap(find.byKey(_button));
      expect(calls, 1);
      response.complete(http.Response(jsonEncode(checkInResponse()), 201));
      await tester.pumpAndSettle();
      expect(find.text('Assistència confirmada!'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      // Once checked in, the button becomes «Check-in fet» (#434).
      expect(
        tester.widget<FilledButton>(find.byKey(_button)).onPressed,
        isNotNull,
      );
      expect(find.text('Check-in fet'), findsOneWidget);
    },
  );

  testWidgets('sense sessió: cancel·lar no consulta ubicació ni envia HTTP', (
    tester,
  ) async {
    await _pump(
      tester,
      api: _api((_) async => fail('No HTTP'), session: CheckInSession(null)),
      location: MapLocationService(
        isServiceEnabled: () async => fail('No GPS'),
      ),
    );
    expect(
      find.text('Inicia sessió per confirmar la teva assistència.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Ara no'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<OutlinedButton>(find.byKey(_button)).onPressed,
      isNotNull,
    );
  });

  testWidgets('iniciar sessió continua el check-in amb el token nou', (
    tester,
  ) async {
    final session = CheckInSession(null);
    var calls = 0;
    await _pump(
      tester,
      api: _api((request) async {
        calls++;
        expect(request.headers['authorization'], 'Bearer jwt-new');
        return http.Response(jsonEncode(checkInResponse()), 201);
      }, session: session),
      loginBuilder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async {
            await session.saveToken('jwt-new');
            if (context.mounted) Navigator.pop(context, true);
          },
          child: const Text('Completar login'),
        ),
      ),
    );
    final strings = await AppLocalizations.delegate.load(const Locale('ca'));
    await tester.tap(find.text(strings.favoritesLoginAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completar login'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('Assistència confirmada!'), findsOneWidget);
  });

  testWidgets(
    'permís denegat: es demana directament i només envia si es concedeix',
    (tester) async {
      var requested = 0;
      var calls = 0;
      await _pump(
        tester,
        api: _api((_) async {
          calls++;
          return http.Response(jsonEncode(checkInResponse()), 201);
        }),
        location: _location(
          permission: LocationPermission.denied,
          requestResult: LocationPermission.whileInUse,
          onRequest: () => requested++,
        ),
      );
      expect(requested, 1);
      expect(calls, 1);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Assistència confirmada!'), findsOneWidget);
    },
  );

  testWidgets('denegat permanentment: no torna a demanar ni envia HTTP', (
    tester,
  ) async {
    await _pump(
      tester,
      api: _api((_) async => fail('No HTTP')),
      location: _location(permission: LocationPermission.deniedForever),
      position: () async => fail('No GPS'),
    );
    expect(
      find.textContaining('Cal la ubicació del dispositiu'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
  });

  for (final language in ['ca', 'es', 'en']) {
    testWidgets(
      '$language: «Usar la meva ubicació» desactivat no llegeix GPS ni envia',
      (tester) async {
        final strings = await AppLocalizations.delegate.load(Locale(language));
        final preference = await _preference(enabled: false);
        await _pump(
          tester,
          language: language,
          api: _api((_) async => fail('No HTTP')),
          location: _location(
            permission: LocationPermission.denied,
            preference: preference,
          ),
          position: () async => fail('No s’ha de llegir el GPS'),
        );
        expect(find.text(strings.mapBannerDisabledByUser), findsOneWidget);
        expect(
          tester.widget<OutlinedButton>(find.byKey(_button)).onPressed,
          isNotNull,
        );
      },
    );
  }
  testWidgets(
    'sortir durant el GPS no envia ni actualitza un widget desmuntat',
    (tester) async {
      final position = Completer<Position>();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: CheckInButton(
              eventId: 'event-1',
              api: _api((_) async => fail('No HTTP')),
              locationService: _location(),
              currentPosition: () => position.future,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_button));
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      position.complete(checkInPosition());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('la fitxa mostra el botó amb l’identificador de l’esdeveniment', (
    tester,
  ) async {
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          const LocalizedTestApp(home: EventDetailScreen(eventId: 'event-1')),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<CheckInButton>(find.byType(CheckInButton)).eventId,
          'event-1',
        );
        expect(find.byKey(_button), findsOneWidget);
      },
      () => MockClient(
        (_) async => http.Response('{"id":"event-1","title":"Concert"}', 200),
      ),
    );
  });

  testWidgets('si és massa lluny, l’avís porta a l’ajuda del check-in', (
    tester,
  ) async {
    await _pump(
      tester,
      api: _api(
        (_) async =>
            http.Response(jsonEncode({'code': 'CHECK_IN_TOO_FAR'}), 422),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('check-in-help')));
    await tester.pumpAndSettle();

    expect(find.text('Preguntes freqüents'), findsOneWidget);
    expect(find.textContaining('menys de 200 m'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('help-section-faqs')), findsOneWidget);
  });

  testWidgets('si l’esdeveniment no existeix, l’avís no porta a l’ajuda', (
    tester,
  ) async {
    await _pump(tester, api: _api((_) async => http.Response('{}', 404)));

    expect(find.byKey(const ValueKey('check-in-help')), findsNothing);
  });
}

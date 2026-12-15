import 'package:caliu/data/activity_api.dart';
import 'package:caliu/data/attended_api.dart';
import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/avatar_api.dart';
import 'package:caliu/data/avatar_controller.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/data/favorites_controller.dart';
import 'package:caliu/data/locale_controller.dart';
import 'package:caliu/help/help_faq_screen.dart';
import 'package:caliu/help/help_screen.dart';
import 'package:caliu/main.dart';
import 'package:caliu/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/locale_preferences_stub.dart';
import 'support/favorites_mocks.dart';

class _MemorySession implements AuthSessionStore {
  _MemorySession([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

class _ProfileFixture {
  _ProfileFixture({String? token}) : session = _MemorySession(token);

  final _MemorySession session;
  final client = MockClient((request) async {
    switch (request.url.path) {
      case '/health':
        return http.Response('{"status":"ok","service":"test"}', 200);
      case '/health/chatbot':
        return http.Response('{"status":"ok","service":"python-service"}', 200);
      case '/users/me':
        return http.Response(
          '{"id":"u1","username":"Nuria_42","email":"nuria@example.cat",'
          '"preferences":[]}',
          200,
        );
      default:
        throw StateError('Crida inesperada: ${request.url}');
    }
  });
  final favorites = FavoritesController(
    MockFavoritesApi(seed: const [], latency: Duration.zero),
  );
  final avatar = AvatarController(MockAvatarApi(latency: Duration.zero));

  Widget app(LocaleController locales) => MyApp(
    localeController: locales,
    home: ProfileScreen(
      localeController: locales,
      authSession: session,
      authApi: AuthApi(client: client, baseUrl: 'http://localhost:3000'),
      eventsApi: EventsApi(client: client, baseUrl: 'http://localhost:3000'),
      favorites: favorites,
      avatar: avatar,
      activityApi: MockActivityApi(seed: const [], latency: Duration.zero),
      attendedApi: MockAttendedApi(seed: const [], latency: Duration.zero),
    ),
  );

  void dispose() {
    client.close();
    favorites.dispose();
    avatar.dispose();
  }
}

Future<LocaleController> _controller({SharedPreferences? preferences}) async {
  final controller = LocaleController(
    preferences: preferences ?? await SharedPreferences.getInstance(),
  );
  addTearDown(controller.dispose);
  await controller.load();
  return controller;
}

Future<_ProfileFixture> _pumpProfile(
  WidgetTester tester,
  LocaleController locales, {
  String? token,
}) async {
  final fixture = _ProfileFixture(token: token);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    fixture.dispose();
  });
  await tester.pumpWidget(fixture.app(locales));
  await tester.pumpAndSettle();
  return fixture;
}

final _accountScrollable = find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

Finder _option(String label) => find.descendant(
  of: find.byType(BottomSheet),
  matching: find.widgetWithText(ListTile, label),
);

Future<void> _openPicker(WidgetTester tester) async {
  final entry = find.byKey(const Key('open-language'));
  // La llista del perfil és lazy: l'entrada pot no estar construïda encara.
  await tester.scrollUntilVisible(entry, 200, scrollable: _accountScrollable);
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, String label) async {
  await _openPicker(tester);
  await tester.tap(_option(label));
  await tester.pumpAndSettle();
}

void _expectEntry(WidgetTester tester, String title, String subtitle) {
  final entry = tester.widget<ListTile>(find.byKey(const Key('open-language')));
  expect((entry.title! as Text).data, title);
  expect((entry.subtitle! as Text).data, subtitle);
}

Future<void> _expectOnAccountList(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    ),
  );
  expect(finder, findsOneWidget);
}

void _expectSelected(WidgetTester tester, String label) {
  final option = tester.widget<ListTile>(_option(label));
  expect((option.trailing! as Icon).icon, Icons.check);
  expect(
    find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byIcon(Icons.check),
    ),
    findsOneWidget,
  );
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    binding.platformDispatcher.localesTestValue = const [Locale('ca')];
  });

  tearDown(() {
    binding.platformDispatcher.clearLocaleTestValue();
    binding.platformDispatcher.clearLocalesTestValue();
  });

  testWidgets('selector real sense sessió: opcions i canvi immediat a anglès', (
    tester,
  ) async {
    final locales = await _controller();
    await _pumpProfile(tester, locales);
    expect(find.text('Inicia sessió'), findsOneWidget);
    _expectEntry(tester, 'Idioma', 'Dispositiu');

    await _openPicker(tester);
    for (final label in ['Dispositiu', 'Català', 'Español', 'English']) {
      expect(_option(label), findsOneWidget);
    }
    _expectSelected(tester, 'Dispositiu');
    await tester.tap(_option('English'));
    await tester.pumpAndSettle();

    expect(locales.locale, const Locale('en'));
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
      const Locale('en'),
    );
    expect(
      Localizations.localeOf(tester.element(find.byType(ProfileScreen))),
      const Locale('en'),
    );
    _expectEntry(tester, 'Language', 'English');
    await _openPicker(tester);
    _expectSelected(tester, 'English');
  });

  testWidgets('selector disponible també amb el compte carregat', (
    tester,
  ) async {
    final locales = await _controller();
    await _pumpProfile(tester, locales, token: 'test-token');
    expect(find.text('Nuria_42'), findsOneWidget);
    await _pick(tester, 'Español');
    expect(locales.locale, const Locale('es'));
    _expectEntry(tester, 'Idioma', 'Español');
  });

  testWidgets(
    'actualitza el subtítol encara que l’idioma efectiu sigui el mateix',
    (tester) async {
      final locales = await _controller();
      await _pumpProfile(tester, locales);
      await _pick(tester, 'Català');
      _expectEntry(tester, 'Idioma', 'Català');
      await _openPicker(tester);
      _expectSelected(tester, 'Català');
    },
  );

  for (final token in [null, 'token-de-prova']) {
    testWidgets(
      'el perfil té la pestanya d’Ajuda ${token == null ? 'sense' : 'amb'} sessió',
      (tester) async {
        final locales = await _controller();
        await _pumpProfile(tester, locales, token: token);
        expect(find.byKey(const Key('open-help')), findsNothing);

        await tester.tap(find.byKey(const Key('profile-help-tab')));
        await tester.pumpAndSettle();
        expect(find.byType(HelpSectionList), findsOneWidget);
        for (final section in HelpSection.values) {
          expect(
            find.byKey(ValueKey('help-section-${section.name}')),
            findsOneWidget,
          );
        }

        await tester.tap(find.byKey(const ValueKey('help-section-faqs')));
        await tester.pumpAndSettle();
        expect(find.byType(HelpFaqScreen), findsOneWidget);
      },
    );
  }

  testWidgets('cancel·lar el selector no modifica la preferència', (
    tester,
  ) async {
    final locales = await _controller();
    final prefs = await SharedPreferences.getInstance();
    await _pumpProfile(tester, locales);
    await _openPicker(tester);
    Navigator.of(tester.element(_option('English'))).pop();
    await tester.pumpAndSettle();
    expect(locales.locale, isNull);
    expect(prefs.getString(LocaleController.preferenceKey), isNull);
    _expectEntry(tester, 'Idioma', 'Dispositiu');
  });

  testWidgets('Dispositiu segueix el sistema i fa fallback a català', (
    tester,
  ) async {
    binding.platformDispatcher.localesTestValue = const [Locale('es')];
    final prefs = await SharedPreferences.getInstance();
    final locales = await _controller(preferences: prefs);
    await locales.setLocale(const Locale('en'));
    await _pumpProfile(tester, locales);

    await _pick(tester, 'Device');
    expect(locales.locale, isNull);
    expect(prefs.getString(LocaleController.preferenceKey), isNull);
    expect(
      Localizations.localeOf(tester.element(find.byType(ProfileScreen))),
      const Locale('es'),
    );
    _expectEntry(tester, 'Idioma', 'Dispositivo');
    await _openPicker(tester);
    _expectSelected(tester, 'Dispositivo');
    Navigator.of(tester.element(_option('Dispositivo'))).pop();
    await tester.pumpAndSettle();

    binding.platformDispatcher.localesTestValue = const [Locale('fr')];
    await tester.pumpAndSettle();
    expect(
      Localizations.localeOf(tester.element(find.byType(ProfileScreen))),
      const Locale('ca'),
    );
    _expectEntry(tester, 'Idioma', 'Dispositiu');
  });

  testWidgets('conserva la tria en reconstruir l’app amb un controller nou', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final locales = await _controller(preferences: prefs);
    final fixture = await _pumpProfile(tester, locales);
    await _pick(tester, 'English');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await prefs.reload();
    final restored = await _controller(preferences: prefs);
    await tester.pumpWidget(fixture.app(restored));
    await tester.pumpAndSettle();
    expect(restored.locale, const Locale('en'));
    _expectEntry(tester, 'Language', 'English');
    await _openPicker(tester);
    _expectSelected(tester, 'English');
  });

  for (final throwsError in [false, true]) {
    for (final label in ['Català', 'Device']) {
      testWidgets(
        'mostra error i conserva l’idioma en triar $label (throw=$throwsError)',
        (tester) async {
          final prefs = LocalePreferencesStub(code: 'en');
          final locales = await _controller(preferences: prefs);
          prefs.failWrites = !throwsError;
          prefs.throwOnWrite = throwsError;
          await _pumpProfile(tester, locales);
          await _pick(tester, label);
          expect(locales.locale, const Locale('en'));
          _expectEntry(tester, 'Language', 'English');
          expect(
            find.text('Could not save the language. Please try again.'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets('bloc 1: Perfil i navegació es mostren en anglès', (
    tester,
  ) async {
    final locales = await _controller();
    await locales.setLocale(const Locale('en'));
    await _pumpProfile(tester, locales);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Access your account'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    await _expectOnAccountList(tester, 'Server status');
  });
  testWidgets('Perfil i navegació es mostren en castellà', (tester) async {
    final locales = await _controller();
    await locales.setLocale(const Locale('es'));
    await _pumpProfile(tester, locales);
    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('Cuenta'), findsOneWidget);
    expect(find.text('Accede a tu cuenta'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    await _expectOnAccountList(tester, 'Estado del servidor');
  });
}

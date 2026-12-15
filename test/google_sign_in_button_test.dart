import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/auth_api.dart';
import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/google_identity.dart';
import 'package:caliu/data/google_sign_in_identity.dart';
import 'package:caliu/data/user_data_sync.dart';
import 'package:caliu/login_screen.dart';
import 'package:caliu/register_screen.dart';
import 'package:caliu/widgets/google_sign_in_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

const _user = GoogleSignInUserData(email: 'laia@example.org', id: 'g-1');

/// Mocked Google plugin.
class _FakePlatform extends GoogleSignInPlatform {
  _FakePlatform({
    this.idToken = 'google-id-token',
    this.error,
    this.canAuthenticate = true,
  });

  String? idToken;
  GoogleSignInException? error;
  bool canAuthenticate;
  final inits = <InitParameters>[];
  int signOuts = 0;
  final events = StreamController<AuthenticationEvent>.broadcast();

  @override
  Future<void> init(InitParameters params) async => inits.add(params);

  @override
  Stream<AuthenticationEvent>? get authenticationEvents => events.stream;

  @override
  bool supportsAuthenticate() => canAuthenticate;

  @override
  Future<AuthenticationResults> authenticate(
    AuthenticateParameters params,
  ) async {
    final error = this.error;
    if (error != null) throw error;
    return AuthenticationResults(
      user: _user,
      authenticationTokens: AuthenticationTokenData(idToken: idToken),
    );
  }

  @override
  Future<AuthenticationResults?> attemptLightweightAuthentication(
    AttemptLightweightAuthenticationParameters params,
  ) async => null;

  @override
  bool authorizationRequiresUserInteraction() => false;

  @override
  Future<ClientAuthorizationTokenData?> clientAuthorizationTokensForScopes(
    ClientAuthorizationTokensForScopesParameters params,
  ) async => null;

  @override
  Future<ServerAuthorizationTokenData?> serverAuthorizationTokensForScopes(
    ServerAuthorizationTokensForScopesParameters params,
  ) async => null;

  @override
  Future<void> signOut(SignOutParams params) async => signOuts++;

  @override
  Future<void> disconnect(DisconnectParams params) async {}
}

GoogleSignInIdentity _identity(
  _FakePlatform platform, {
  bool isWeb = false,
  TargetPlatform target = TargetPlatform.android,
  String iosClientId = '',
}) {
  GoogleSignInPlatform.instance = platform;
  return GoogleSignInIdentity(
    webClientId: 'web-client.apps.googleusercontent.com',
    iosClientId: iosClientId,
    isWeb: isWeb,
    platform: target,
  );
}

class _FakeGoogle implements GoogleIdentity {
  _FakeGoogle({this.token = 'google-id-token'});

  String? token;
  int signOuts = 0;

  /// If there is one, [signIn] waits for it before responding.
  Completer<void>? gate;

  @override
  Future<String?> signIn() async {
    await gate?.future;
    return token;
  }

  @override
  Future<void> signOut() async => signOuts++;
}

class _MemorySession implements AuthSessionStore {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

http.Response _json(Object body, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

final _session = _json({
  'user': {
    'id': 'u1',
    'username': 'laia',
    'email': 'laia@example.org',
    'preferences': <String>[],
  },
  'token': 'jwt-1',
  'tokenType': 'Bearer',
  'expiresIn': 3600,
}, 200);

AuthApi _api(http.Response response, [List<String>? tokens]) => AuthApi(
  baseUrl: 'http://127.0.0.1:3000',
  client: MockClient((request) async {
    tokens?.add(
      (jsonDecode(request.body) as Map<String, dynamic>)['idToken'] as String,
    );
    return response;
  }),
);

final _terms = _json({
  'version': '1.0',
  'url': 'https://example.cat/termes.html',
}, 200);

/// Like [_api], but it also answers `GET /auth/terms`, which the sign-up loads
/// when it opens. [paths] collects the other requests.
AuthApi _registerApi(http.Response response, [List<String>? paths]) => AuthApi(
  baseUrl: 'http://127.0.0.1:3000',
  client: MockClient((request) async {
    if (request.url.path == '/auth/terms') return _terms;
    paths?.add(request.url.path);
    return response;
  }),
);

/// Cancellation notice under the Google button (task #317).
const _cancelledNotice = ValueKey('google-sign-in-cancelled');

void main() {
  testWidgets('reauthentication returns the token without starting a session', (
    tester,
  ) async {
    String? credential;
    final sent = <String>[];
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: GoogleSignInButton(
            identity: _FakeGoogle(),
            isWeb: false,
            authApi: _api(_session, sent),
            onSignedIn: () => fail('Unexpected login'),
            onError: fail,
            onReauthenticate: (value) => credential = value,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('google-sign-in')));
    await tester.pumpAndSettle();
    expect(credential, 'google-id-token');
    expect(sent, isEmpty);
  });

  group('GoogleSignInIdentity (tasca #315)', () {
    test('el client web públic està configurat per defecte', () async {
      final platform = _FakePlatform();
      GoogleSignInPlatform.instance = platform;
      final identity = GoogleSignInIdentity(
        isWeb: false,
        platform: TargetPlatform.android,
      );

      expect(googleSignInConfigured, isTrue);
      expect(
        googleWebClientId,
        '140070008408-miu9e5a62dpjfbm1r4u27bqfunr2rt2t.apps.googleusercontent.com',
      );
      await identity.initialize();
      expect(platform.inits.single.serverClientId, googleWebClientId);
    });

    test('Android: el client web és l’audiència del token', () async {
      final platform = _FakePlatform();
      final identity = _identity(platform);

      expect(await identity.signIn(), 'google-id-token');
      await identity.signIn();

      expect(platform.inits, hasLength(1));
      expect(platform.inits.single.clientId, isNull);
      expect(
        platform.inits.single.serverClientId,
        'web-client.apps.googleusercontent.com',
      );
    });

    test('iOS: fa servir el client iOS si n’hi ha', () async {
      final platform = _FakePlatform();
      await _identity(
        platform,
        target: TargetPlatform.iOS,
        iosClientId: 'ios-client',
      ).signIn();

      expect(platform.inits.single.clientId, 'ios-client');
      expect(
        platform.inits.single.serverClientId,
        'web-client.apps.googleusercontent.com',
      );
    });

    test('iOS sense client iOS: el llegeix de l’Info.plist', () async {
      final platform = _FakePlatform();
      await _identity(platform, target: TargetPlatform.iOS).signIn();

      expect(platform.inits.single.clientId, isNull);
    });

    test('web: el client web, sense serverClientId', () async {
      final platform = _FakePlatform();
      await _identity(platform, isWeb: true).initialize();

      expect(
        platform.inits.single.clientId,
        'web-client.apps.googleusercontent.com',
      );
      expect(platform.inits.single.serverClientId, isNull);
    });

    test('tancar el selector és una cancel·lació (null)', () async {
      final platform = _FakePlatform(
        error: const GoogleSignInException(
          code: GoogleSignInExceptionCode.canceled,
        ),
      );
      expect(await _identity(platform).signIn(), isNull);
    });

    test('els altres errors de Google són GoogleIdentityException', () async {
      final failing = _FakePlatform(
        error: const GoogleSignInException(
          code: GoogleSignInExceptionCode.clientConfigurationError,
        ),
      );
      await expectLater(
        _identity(failing).signIn(),
        throwsA(isA<GoogleIdentityException>()),
      );

      final noToken = _FakePlatform(idToken: null);
      await expectLater(
        _identity(noToken).signIn(),
        throwsA(isA<GoogleIdentityException>()),
      );

      final unsupported = _FakePlatform(canAuthenticate: false);
      await expectLater(
        _identity(unsupported).signIn(),
        throwsA(isA<GoogleIdentityException>()),
      );
    });

    test('signOut oblida el compte', () async {
      final platform = _FakePlatform();
      await _identity(platform).signOut();
      expect(platform.signOuts, 1);
    });

    test('web: webSignIns dona el token de cada entrada', () async {
      final platform = _FakePlatform();
      final identity = _identity(platform, isWeb: true);
      await identity.initialize();
      final tokens = <String>[];
      final subscription = identity.webSignIns.listen(tokens.add);

      platform.events
        ..add(AuthenticationEventSignOut())
        ..add(
          const AuthenticationEventSignIn(
            user: _user,
            authenticationTokens: AuthenticationTokenData(idToken: null),
          ),
        )
        ..add(
          const AuthenticationEventSignIn(
            user: _user,
            authenticationTokens: AuthenticationTokenData(idToken: 'web-tok'),
          ),
        );
      await pumpEventQueue();

      expect(tokens, ['web-tok']);
      await subscription.cancel();
    });
  });

  group('Botó «Continua amb Google» al login', () {
    Future<void> pumpLogin(
      WidgetTester tester, {
      GoogleIdentity? google,
      AuthApi? api,
      AuthSessionStore? session,
    }) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    builder: (_) => LoginScreen(
                      authApi: api ?? _api(_session),
                      authSession: session ?? _MemorySession(),
                      userData: UserDataSync(),
                      showForgotPassword: false,
                      googleIdentity: google,
                    ),
                  ),
                ),
                child: const Text('Obre el login'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Obre el login'));
      await tester.pumpAndSettle();
    }

    testWidgets('el botó respecta la configuració del client web', (
      tester,
    ) async {
      await pumpLogin(tester);

      final expected = googleSignInConfigured ? findsOneWidget : findsNothing;
      expect(find.byKey(const ValueKey('google-sign-in')), expected);
      expect(find.text('Continua amb Google'), expected);
    });

    testWidgets('entra amb Google i tanca el login', (tester) async {
      final session = _MemorySession();
      final tokens = <String>[];
      await pumpLogin(
        tester,
        google: _FakeGoogle(),
        api: _api(_session, tokens),
        session: session,
      );

      expect(find.text('o'), findsOneWidget);
      await tester.ensureVisible(find.text('Continua amb Google'));
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();

      expect(tokens, ['google-id-token']);
      expect(session.token, 'jwt-1');
      expect(find.text('Obre el login'), findsOneWidget);
    });

    testWidgets('un error es mostra a la pantalla de login', (tester) async {
      await pumpLogin(
        tester,
        google: _FakeGoogle(),
        api: _api(_json({'error': 'x'}, 401)),
      );

      await tester.ensureVisible(find.text('Continua amb Google'));
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          "No s'ha pogut confirmar el compte de Google. Torna-ho a provar.",
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel·lar mostra un avís, no un error', (tester) async {
      final google = _FakeGoogle(token: null);
      await pumpLogin(tester, google: google);

      await tester.ensureVisible(find.text('Continua amb Google'));
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_outline), findsNothing);
      expect(find.byKey(_cancelledNotice), findsOneWidget);
      expect(find.textContaining('Has cancel·lat'), findsOneWidget);
      expect(find.text('Continua amb Google'), findsOneWidget);
      expect(google.signOuts, 1);
    });

    testWidgets('un error amaga l’avís de cancel·lació', (tester) async {
      final google = _FakeGoogle(token: null);
      await pumpLogin(tester, google: google, api: _api(_json({}, 401)));

      await tester.ensureVisible(find.text('Continua amb Google'));
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();
      expect(find.byKey(_cancelledNotice), findsOneWidget);

      google.token = 'google-id-token';
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();

      expect(find.byKey(_cancelledNotice), findsNothing);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('cancel·lar amaga l’error anterior', (tester) async {
      final google = _FakeGoogle();
      await pumpLogin(tester, google: google, api: _api(_json({}, 401)));

      await tester.ensureVisible(find.text('Continua amb Google'));
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.error_outline), findsOneWidget);

      google.token = null;
      await tester.ensureVisible(find.text('Continua amb Google'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_outline), findsNothing);
      expect(find.byKey(_cancelledNotice), findsOneWidget);
    });

    testWidgets('un altre intent amaga l’avís', (tester) async {
      final google = _FakeGoogle(token: null);
      await pumpLogin(tester, google: google);

      await tester.ensureVisible(find.text('Continua amb Google'));
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();
      expect(find.byKey(_cancelledNotice), findsOneWidget);

      final gate = google.gate = Completer<void>();
      await tester.tap(find.text('Continua amb Google'));
      await tester.pump();
      expect(find.byKey(_cancelledNotice), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(_cancelledNotice), findsOneWidget);
    });
  });

  group('Botó «Continua amb Google» al registre', () {
    Future<void> pumpRegister(
      WidgetTester tester, {
      GoogleIdentity? google,
      AuthApi? api,
      AuthSessionStore? session,
    }) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    builder: (_) => RegisterScreen(
                      authApi: api ?? _registerApi(_session),
                      authSession: session ?? _MemorySession(),
                      userData: UserDataSync(),
                      googleIdentity: google,
                    ),
                  ),
                ),
                child: const Text('Obre el registre'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Obre el registre'));
      await tester.pumpAndSettle();
    }

    testWidgets('el botó respecta la configuració del client web', (
      tester,
    ) async {
      await pumpRegister(tester);

      final expected = googleSignInConfigured ? findsOneWidget : findsNothing;
      expect(find.byKey(const ValueKey('google-sign-in')), expected);
      expect(find.text('Continua amb Google'), expected);
    });

    testWidgets('entra amb Google i tanca el registre', (tester) async {
      final session = _MemorySession();
      final paths = <String>[];
      await pumpRegister(
        tester,
        google: _FakeGoogle(),
        api: _registerApi(_session, paths),
        session: session,
      );

      expect(find.text('o'), findsOneWidget);
      await tester.ensureVisible(find.text('Continua amb Google'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();

      expect(paths, ['/auth/google']);
      expect(session.token, 'jwt-1');
      expect(find.text('Obre el registre'), findsOneWidget);
    });

    testWidgets('un error es mostra al registre', (tester) async {
      await pumpRegister(
        tester,
        google: _FakeGoogle(),
        api: _registerApi(_json({'error': 'x'}, 401)),
      );

      await tester.ensureVisible(find.text('Continua amb Google'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          "No s'ha pogut confirmar el compte de Google. Torna-ho a provar.",
        ),
        findsOneWidget,
      );
      expect(find.text('Obre el registre'), findsNothing);
    });

    testWidgets('cancel·lar també avisa al registre', (tester) async {
      final paths = <String>[];
      await pumpRegister(
        tester,
        google: _FakeGoogle(token: null),
        api: _registerApi(_session, paths),
      );

      await tester.ensureVisible(find.text('Continua amb Google'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continua amb Google'));
      await tester.pumpAndSettle();

      expect(paths, isEmpty);
      expect(find.byKey(_cancelledNotice), findsOneWidget);
      expect(find.text('Obre el registre'), findsNothing);
    });
  });

  group('Botó de Google al web', () {
    testWidgets('mostra el botó de Google i continua el flux amb el token', (
      tester,
    ) async {
      final webTokens = StreamController<String>();
      final session = _MemorySession();
      final sentTokens = <String>[];
      var signedIn = false;
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: GoogleSignInButton(
              identity: _FakeGoogle(),
              isWeb: true,
              webSignIns: webTokens.stream,
              webButton: () => const Text('Botó de Google'),
              authApi: _api(_session, sentTokens),
              authSession: session,
              userData: UserDataSync(),
              onSignedIn: () => signedIn = true,
              onError: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Botó de Google'), findsOneWidget);
      expect(find.byKey(const ValueKey('google-sign-in')), findsNothing);

      webTokens.add('web-tok');
      await tester.pumpAndSettle();

      expect(sentTokens, ['web-tok']);
      expect(session.token, 'jwt-1');
      expect(signedIn, isTrue);
      await webTokens.close();
    });

    testWidgets('al web, el botó respecta la configuració del client web', (
      tester,
    ) async {
      GoogleSignInPlatform.instance = _FakePlatform();
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: GoogleSignInButton(
              isWeb: true,
              webButton: () => const Text('Botó de Google'),
              onSignedIn: () {},
              onError: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Botó de Google'),
        googleSignInConfigured ? findsOneWidget : findsNothing,
      );
    });
  });
}

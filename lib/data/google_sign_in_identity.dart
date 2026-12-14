import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart' hide GoogleIdentity;

import 'google_identity.dart';

/// Client web del projecte de Google Cloud (el mateix `GOOGLE_WEB_CLIENT_ID`
/// del backend): és l'audiència de l'ID token que verifica `POST
/// /auth/google`. No és cap secret. Ja està configurat per defecte i es pot
/// sobreescriure en compilar (també amb `--dart-define-from-file=.env`):
///   flutter run --dart-define=GOOGLE_WEB_CLIENT_ID=xxx.apps.googleusercontent.com
const googleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: '140070008408-miu9e5a62dpjfbm1r4u27bqfunr2rt2t.apps.googleusercontent.com',
);

/// Client iOS (opcional): si no s'hi passa, el plugin el llegeix de
/// `GIDClientID` a `ios/Runner/Info.plist`.
const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

/// Sense el client web, el botó «Continua amb Google» no es mostra.
const googleSignInConfigured = googleWebClientId != '';

/// Selector de comptes de Google amb `google_sign_in` (H.U #233, tasca #315).
///
/// - Android i iOS: [signIn] obre el selector del sistema.
/// - Web: Google obliga a fer servir el seu botó ([webSignIns] dona el token
///   quan l'usuari hi entra), i [signIn] no està disponible.
///
/// En tots els casos l'ID token té com a audiència el client web, que és el
/// que el backend espera.
class GoogleSignInIdentity implements GoogleIdentity {
  GoogleSignInIdentity({
    GoogleSignIn? googleSignIn,
    this.webClientId = googleWebClientId,
    this.iosClientId = googleIosClientId,
    bool? isWeb,
    TargetPlatform? platform,
  }) : _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
       _isWeb = isWeb ?? kIsWeb,
       _platform = platform ?? defaultTargetPlatform;

  /// Instància de l'app.
  static final GoogleSignInIdentity shared = GoogleSignInIdentity();

  final GoogleSignIn _googleSignIn;
  final String webClientId;
  final String iosClientId;
  final bool _isWeb;
  final TargetPlatform _platform;

  Future<void>? _initialized;

  /// Inicialitza el plugin un sol cop. Al web cal fer-ho abans de pintar el
  /// botó de Google.
  Future<void> initialize() => _initialized ??= _googleSignIn.initialize(
    clientId: _isWeb
        ? webClientId
        : (_platform == TargetPlatform.iOS && iosClientId.isNotEmpty
              ? iosClientId
              : null),
    // Al web no s'admet: allà el client web ja és l'audiència.
    serverClientId: _isWeb ? null : webClientId,
  );

  @override
  Future<String?> signIn() async {
    try {
      await initialize();
      if (!_googleSignIn.supportsAuthenticate()) {
        throw const GoogleIdentityException();
      }
      final account = await _googleSignIn.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw const GoogleIdentityException();
      }
      return token;
    } on GoogleSignInException catch (error) {
      // Tancar el selector no és cap error (tasca #317).
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      throw const GoogleIdentityException();
    }
  }

  @override
  Future<void> signOut() async {
    await initialize();
    await _googleSignIn.signOut();
  }

  /// Web: ID token de cada entrada amb el botó de Google.
  Stream<String> get webSignIns => _googleSignIn.authenticationEvents
      .map(
        (event) => switch (event) {
          GoogleSignInAuthenticationEventSignIn(:final user) =>
            user.authentication.idToken,
          _ => null,
        },
      )
      .where((token) => token != null && token.isNotEmpty)
      .cast<String>()
      .handleError((Object _) {
        // Un error del botó de Google no ha de trencar el stream: es pot
        // tornar a provar.
      });
}

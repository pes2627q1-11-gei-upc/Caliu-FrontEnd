import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart' hide GoogleIdentity;

import 'google_identity.dart';

/// Web client of the Google Cloud project (the same `GOOGLE_WEB_CLIENT_ID`
/// as the backend): it is the audience of the ID token verified by `POST
/// /auth/google`. It is not a secret. It is already configured by default and can
/// be overridden at compile time (also with `--dart-define-from-file=.env`):
///   flutter run --dart-define=GOOGLE_WEB_CLIENT_ID=xxx.apps.googleusercontent.com
const googleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: '140070008408-miu9e5a62dpjfbm1r4u27bqfunr2rt2t.apps.googleusercontent.com',
);

/// iOS client (optional): if not passed, the plugin reads it from
/// `GIDClientID` in `ios/Runner/Info.plist`.
const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

/// Without the web client, the «Continua amb Google» button is not shown.
const googleSignInConfigured = googleWebClientId != '';

/// Google account picker with `google_sign_in` (H.U #233, task #315).
///
/// - Android and iOS: [signIn] opens the system picker.
/// - Web: Google requires using its button ([webSignIns] gives the token
///   when the user signs in with it), and [signIn] is not available.
///
/// In all cases the ID token has the web client as audience, which is
/// what the backend expects.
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

  /// App instance.
  static final GoogleSignInIdentity shared = GoogleSignInIdentity();

  final GoogleSignIn _googleSignIn;
  final String webClientId;
  final String iosClientId;
  final bool _isWeb;
  final TargetPlatform _platform;

  Future<void>? _initialized;

  /// Initializes the plugin only once. On the web it must be done before
  /// painting the Google button.
  Future<void> initialize() => _initialized ??= _googleSignIn.initialize(
    clientId: _isWeb
        ? webClientId
        : (_platform == TargetPlatform.iOS && iosClientId.isNotEmpty
              ? iosClientId
              : null),
    // Not supported on the web: there the web client is already the audience.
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
      // Closing the picker is not an error (task #317).
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      throw const GoogleIdentityException();
    }
  }

  @override
  Future<void> signOut() async {
    await initialize();
    await _googleSignIn.signOut();
  }

  /// Web: ID token of each sign-in with the Google button.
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
        // A Google button error must not break the stream: it can be
        // tried again.
      });
}

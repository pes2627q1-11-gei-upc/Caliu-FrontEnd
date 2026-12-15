/// Backend code when the Google account does not have a Caliu account yet:
/// a username must be chosen and the terms accepted (task #316).
const googleRegistrationRequiredCode = 'GOOGLE_REGISTRATION_REQUIRED';

/// App's own code for the 403 of `POST /auth/google`: there is already an
/// account with this email and the password is needed to link Google to it.
const googleLinkPasswordCode = 'GOOGLE_LINK_PASSWORD_REQUIRED';

/// Device Google account picker (H.U #233).
///
/// The implementation with `google_sign_in` is task #315; the flow
/// ([signInWithGoogle]) and the tests only depend on this interface.
abstract interface class GoogleIdentity {
  /// ID token of the chosen account, or null if the user closes the picker.
  /// Throws [GoogleIdentityException] if Google cannot provide it.
  Future<String?> signIn();

  /// Forgets the chosen account, so the next attempt asks again.
  Future<void> signOut();
}

/// Google could not provide the token (no network, Play Services, etc.).
class GoogleIdentityException implements Exception {
  const GoogleIdentityException([this.message = 'i18n.googleSignInFailed']);

  final String message;

  @override
  String toString() => message;
}

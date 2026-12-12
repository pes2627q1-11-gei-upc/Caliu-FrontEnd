/// Codi del backend quan el compte de Google encara no té compte a Caliu:
/// cal triar un nom d'usuari i acceptar els termes (tasca #316).
const googleRegistrationRequiredCode = 'GOOGLE_REGISTRATION_REQUIRED';

/// Codi propi de l'app per al 403 de `POST /auth/google`: ja hi ha un compte
/// amb aquest correu i cal la contrasenya per vincular-hi Google.
const googleLinkPasswordCode = 'GOOGLE_LINK_PASSWORD_REQUIRED';

/// Selector de comptes de Google del dispositiu (H.U #233).
///
/// La implementació amb `google_sign_in` és la tasca #315; el flux
/// ([signInWithGoogle]) i els tests només depenen d'aquesta interfície.
abstract interface class GoogleIdentity {
  /// ID token del compte triat, o null si l'usuari tanca el selector.
  /// Llança [GoogleIdentityException] si Google no el pot donar.
  Future<String?> signIn();

  /// Oblida el compte triat, perquè el proper intent torni a preguntar.
  Future<void> signOut();
}

/// Google no ha pogut donar el token (sense xarxa, Play Services, etc.).
class GoogleIdentityException implements Exception {
  const GoogleIdentityException([this.message = 'i18n.googleSignInFailed']);

  final String message;

  @override
  String toString() => message;
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ca.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ca'),
    Locale('en'),
    Locale('es'),
  ];

  /// Títol de la secció de preferències de notificació del perfil
  ///
  /// In ca, this message translates to:
  /// **'Notificacions'**
  String get notificationSettingsTitle;

  /// Interruptor de notificacions d'esdeveniments propers
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniments propers'**
  String get notificationSettingsNearbyEvents;

  /// Interruptor de notificacions de missatges del xat
  ///
  /// In ca, this message translates to:
  /// **'Missatges del xat'**
  String get notificationSettingsChatMessages;

  /// Interruptor dels recordatoris abans dels actes marcats
  ///
  /// In ca, this message translates to:
  /// **'Recordatoris de «Hi aniré»'**
  String get notificationSettingsEventReminders;

  /// Error en carregar les preferències de notificació
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar les preferències de notificació. Torna-ho a provar.'**
  String get notificationSettingsLoadError;

  /// Error en desar una notificació després de revertir el canvi optimista
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut desar la preferència de notificació. S’ha desfet el canvi. Torna-ho a provar.'**
  String get notificationSettingsSaveError;

  /// Títol de l'aplicació
  ///
  /// In ca, this message translates to:
  /// **'Caliu'**
  String get appTitle;

  /// Etiqueta de la pestanya Inici a la barra inferior
  ///
  /// In ca, this message translates to:
  /// **'Inici'**
  String get navHome;

  /// Etiqueta de la pestanya Mapa a la barra inferior
  ///
  /// In ca, this message translates to:
  /// **'Mapa'**
  String get navMap;

  /// Etiqueta de la pestanya Perfil a la barra inferior
  ///
  /// In ca, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// Etiqueta de la pestanya Xat a la barra inferior
  ///
  /// In ca, this message translates to:
  /// **'Xat'**
  String get navChat;

  /// Títol del selector d'idioma al perfil
  ///
  /// In ca, this message translates to:
  /// **'Idioma'**
  String get languageTitle;

  /// Opció per seguir l'idioma del dispositiu
  ///
  /// In ca, this message translates to:
  /// **'Dispositiu'**
  String get languageDevice;

  /// Error en desar la tria del selector d’idioma
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut desar l’idioma. Torna-ho a provar.'**
  String get languageSaveError;

  /// Títol de l'interruptor d'ubicació al perfil (#301)
  ///
  /// In ca, this message translates to:
  /// **'Usar la meva ubicació'**
  String get locationPrefTitle;

  /// Subtítol quan l'ús de la ubicació està activat
  ///
  /// In ca, this message translates to:
  /// **'El mapa es centra on ets.'**
  String get locationPrefOnSubtitle;

  /// Subtítol quan l'ús de la ubicació està desactivat
  ///
  /// In ca, this message translates to:
  /// **'Desactivada: el mapa funciona sense ubicació.'**
  String get locationPrefOffSubtitle;

  /// Avís que el permís d'ubicació el gestiona el sistema operatiu
  ///
  /// In ca, this message translates to:
  /// **'Caliu no pot retirar el permís del sistema. Si vols revocar-lo del tot, fes-ho a la configuració del dispositiu.'**
  String get locationPrefOsNote;

  /// Botó per obrir la configuració del sistema des del perfil
  ///
  /// In ca, this message translates to:
  /// **'Obrir configuració del sistema'**
  String get locationPrefOpenSettings;

  /// Error en desar l'interruptor d'ubicació
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut desar la preferència d’ubicació. Torna-ho a provar.'**
  String get locationSaveError;

  /// Banner del mapa quan l'usuari ha desactivat la ubicació a l'app
  ///
  /// In ca, this message translates to:
  /// **'Has desactivat la ubicació. Pots tornar-la a activar al Perfil.'**
  String get mapBannerDisabledByUser;

  /// Text de la interfície: profileSessionReadError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut llegir la sessió desada al dispositiu.'**
  String get profileSessionReadError;

  /// Text de la interfície: profileSessionExpired.
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Inicia sessió de nou.'**
  String get profileSessionExpired;

  /// Text de la interfície: profileSessionClearError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut esborrar la sessió desada al dispositiu.'**
  String get profileSessionClearError;

  /// Text de la interfície: profileUpdateError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut actualitzar el perfil. Torna-ho a provar.'**
  String get profileUpdateError;

  /// Text de la interfície: profileUnknownError.
  ///
  /// In ca, this message translates to:
  /// **'Error desconegut'**
  String get profileUnknownError;

  /// Text de la interfície: profileCatalan.
  ///
  /// In ca, this message translates to:
  /// **'Català'**
  String get profileCatalan;

  /// Text de la interfície: profileSpanish.
  ///
  /// In ca, this message translates to:
  /// **'Español'**
  String get profileSpanish;

  /// Text de la interfície: profileEnglish.
  ///
  /// In ca, this message translates to:
  /// **'English'**
  String get profileEnglish;

  /// Text de la interfície: profileOwnTitle.
  ///
  /// In ca, this message translates to:
  /// **'El meu perfil'**
  String get profileOwnTitle;

  /// Text de la interfície: profileLogoutTitle.
  ///
  /// In ca, this message translates to:
  /// **'Tancar sessió?'**
  String get profileLogoutTitle;

  /// Text de la interfície: profileLogoutBody.
  ///
  /// In ca, this message translates to:
  /// **'Hauràs de tornar a iniciar sessió per accedir a les dades del teu perfil.'**
  String get profileLogoutBody;

  /// Text de la interfície: profileCancel.
  ///
  /// In ca, this message translates to:
  /// **'Cancel·la'**
  String get profileCancel;

  /// Text de la interfície: profileLogout.
  ///
  /// In ca, this message translates to:
  /// **'Tanca la sessió'**
  String get profileLogout;

  /// Text de la interfície: profileLogoutUnconfirmedTitle.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut confirmar el tancament'**
  String get profileLogoutUnconfirmedTitle;

  /// Text de la interfície: profileLogoutUnconfirmedBody.
  ///
  /// In ca, this message translates to:
  /// **'El servidor pot mantenir activa aquesta sessió. Pots reintentar o tancar-la només en aquest dispositiu; en aquest cas el token remot podria continuar vàlid fins que caduqui.'**
  String get profileLogoutUnconfirmedBody;

  /// Text de la interfície: profileKeepSession.
  ///
  /// In ca, this message translates to:
  /// **'Mantén la sessió'**
  String get profileKeepSession;

  /// Text de la interfície: profileRetry.
  ///
  /// In ca, this message translates to:
  /// **'Reintenta'**
  String get profileRetry;

  /// Text de la interfície: profileLogoutLocal.
  ///
  /// In ca, this message translates to:
  /// **'Tanca només aquí'**
  String get profileLogoutLocal;

  /// Text de la interfície: profileTitle.
  ///
  /// In ca, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// Text de la interfície: profileAccountTab.
  ///
  /// In ca, this message translates to:
  /// **'Compte'**
  String get profileAccountTab;

  /// Text de la interfície: profileSavedTab.
  ///
  /// In ca, this message translates to:
  /// **'Guardats'**
  String get profileSavedTab;

  /// Text de la interfície: profileActivityTab.
  ///
  /// In ca, this message translates to:
  /// **'Activitat'**
  String get profileActivityTab;

  /// Text de la interfície: profileHistoryTab.
  ///
  /// In ca, this message translates to:
  /// **'Historial'**
  String get profileHistoryTab;

  /// Text de la interfície: profileServerTitle.
  ///
  /// In ca, this message translates to:
  /// **'Estat del servidor'**
  String get profileServerTitle;

  /// Text de la interfície: profileServerInstructions.
  ///
  /// In ca, this message translates to:
  /// **'Comprova que el mòbil arriba a l’API ({url}). Estira cap avall per tornar a provar.'**
  String profileServerInstructions(String url);

  /// Text de la interfície: profileChatbotServerInstructions.
  ///
  /// In ca, this message translates to:
  /// **'Comprova, a través de l’API, que el xatbot respon ({url}). Si el servei estava adormit, pot trigar uns segons.'**
  String profileChatbotServerInstructions(String url);

  /// Text de la interfície: profileCheckAgain.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a comprovar'**
  String get profileCheckAgain;

  /// Text de la interfície: profileUnnamedUser.
  ///
  /// In ca, this message translates to:
  /// **'Sense nom d’usuari'**
  String get profileUnnamedUser;

  /// Text de la interfície: profileEditUsername.
  ///
  /// In ca, this message translates to:
  /// **'Edita el nom d’usuari'**
  String get profileEditUsername;

  /// Text de la interfície: profileFollowers.
  ///
  /// In ca, this message translates to:
  /// **'Seguidors'**
  String get profileFollowers;

  /// Text de la interfície: profileFollowing.
  ///
  /// In ca, this message translates to:
  /// **'Seguits'**
  String get profileFollowing;

  /// Text de la interfície: profileNoPreferences.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tens preferències desades.'**
  String get profileNoPreferences;

  /// Text de la interfície: profilePreferences.
  ///
  /// In ca, this message translates to:
  /// **'Preferències: {categories}'**
  String profilePreferences(String categories);

  /// Text de la interfície: profileEditPreferences.
  ///
  /// In ca, this message translates to:
  /// **'Edita les preferències'**
  String get profileEditPreferences;

  /// Text de la interfície: profileAchievements.
  ///
  /// In ca, this message translates to:
  /// **'Assoliments'**
  String get profileAchievements;

  /// Text de la interfície: profileSigningOut.
  ///
  /// In ca, this message translates to:
  /// **'Tancant sessió…'**
  String get profileSigningOut;

  /// Botó per eliminar el compte (H.U #33).
  ///
  /// In ca, this message translates to:
  /// **'Elimina el compte'**
  String get profileDeleteAccount;

  /// Text del botó mentre s’elimina el compte.
  ///
  /// In ca, this message translates to:
  /// **'Eliminant el compte…'**
  String get profileDeletingAccount;

  /// Títol de la primera confirmació per eliminar el compte.
  ///
  /// In ca, this message translates to:
  /// **'Vols eliminar el compte?'**
  String get profileDeleteAccountTitle;

  /// Text de la primera confirmació per eliminar el compte.
  ///
  /// In ca, this message translates to:
  /// **'S’esborraran el teu perfil, els preferits, els plans i tot l’historial. Aquesta acció no es pot desfer.'**
  String get profileDeleteAccountBody;

  /// Botó per passar a la segona confirmació.
  ///
  /// In ca, this message translates to:
  /// **'Continua'**
  String get profileDeleteAccountContinue;

  /// Títol de la segona confirmació per eliminar el compte.
  ///
  /// In ca, this message translates to:
  /// **'N’estàs segur?'**
  String get profileDeleteAccountConfirmTitle;

  /// No description provided for @deleteAccountWithGoogle.
  ///
  /// In ca, this message translates to:
  /// **'Confirma la identitat amb la contrasenya o amb el compte de Google vinculat. Prem el botó d’eliminació per esborrar definitivament el compte i les dades.'**
  String get deleteAccountWithGoogle;

  /// Text de la segona confirmació per eliminar el compte.
  ///
  /// In ca, this message translates to:
  /// **'És l’última confirmació. Escriu la teva contrasenya per eliminar el compte. Un cop eliminat, no podràs recuperar el compte ni les dades.'**
  String get profileDeleteAccountConfirmBody;

  /// Botó final per eliminar el compte.
  ///
  /// In ca, this message translates to:
  /// **'Elimina definitivament'**
  String get profileDeleteAccountConfirm;

  /// Avís després d’eliminar el compte.
  ///
  /// In ca, this message translates to:
  /// **'S’ha eliminat el compte'**
  String get profileAccountDeleted;

  /// Text de la interfície: profileAccessAccount.
  ///
  /// In ca, this message translates to:
  /// **'Accedeix al teu compte'**
  String get profileAccessAccount;

  /// Text de la interfície: profileSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get profileSignIn;

  /// Text de la interfície: profileRegisterPrompt.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tens compte? Registra’t'**
  String get profileRegisterPrompt;

  /// Text de la interfície: profileChangeUsername.
  ///
  /// In ca, this message translates to:
  /// **'Canvia el nom d’usuari'**
  String get profileChangeUsername;

  /// Text de la interfície: profileUsername.
  ///
  /// In ca, this message translates to:
  /// **'Nom d’usuari'**
  String get profileUsername;

  /// Text de la interfície: profileSave.
  ///
  /// In ca, this message translates to:
  /// **'Desa'**
  String get profileSave;

  /// Text de la interfície: profileConnected.
  ///
  /// In ca, this message translates to:
  /// **'Connectat'**
  String get profileConnected;

  /// Text de la interfície: profileDisconnected.
  ///
  /// In ca, this message translates to:
  /// **'No es pot connectar'**
  String get profileDisconnected;

  /// Text de la interfície: profileServerStatus.
  ///
  /// In ca, this message translates to:
  /// **'estat: {status}'**
  String profileServerStatus(String status);

  /// Text de la interfície: navForYou.
  ///
  /// In ca, this message translates to:
  /// **'Per a tu'**
  String get navForYou;

  /// Text de la interfície: profileChangePhoto.
  ///
  /// In ca, this message translates to:
  /// **'Canvia la foto de perfil'**
  String get profileChangePhoto;

  /// Text de la interfície: profileTakePhoto.
  ///
  /// In ca, this message translates to:
  /// **'Fes una foto'**
  String get profileTakePhoto;

  /// Text de la interfície: profileChoosePhoto.
  ///
  /// In ca, this message translates to:
  /// **'Tria de la galeria'**
  String get profileChoosePhoto;

  /// Text de la interfície: profilePickerError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut obrir la càmera o la galeria'**
  String get profilePickerError;

  /// Text de la interfície: profilePhotoUpdated.
  ///
  /// In ca, this message translates to:
  /// **'Foto de perfil actualitzada'**
  String get profilePhotoUpdated;

  /// Text de la interfície: profileUploadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut pujar la foto'**
  String get profileUploadError;

  /// Text de la interfície: profileCropError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut retallar la imatge'**
  String get profileCropError;

  /// Text de la interfície: profileCropTitle.
  ///
  /// In ca, this message translates to:
  /// **'Retalla la foto'**
  String get profileCropTitle;

  /// Text de la interfície: profileCropInstructions.
  ///
  /// In ca, this message translates to:
  /// **'Mou i amplia la foto perquè quedi dins del quadrat.'**
  String get profileCropInstructions;

  /// Text de la interfície: profileCropCancel.
  ///
  /// In ca, this message translates to:
  /// **'Cancel·la'**
  String get profileCropCancel;

  /// Text de la interfície: profileCropping.
  ///
  /// In ca, this message translates to:
  /// **'Retallant…'**
  String get profileCropping;

  /// Text de la interfície: profileCropDone.
  ///
  /// In ca, this message translates to:
  /// **'Fet'**
  String get profileCropDone;

  /// Text de la interfície: authUsernameRequired.
  ///
  /// In ca, this message translates to:
  /// **'El nom d’usuari és obligatori.'**
  String get authUsernameRequired;

  /// Text de la interfície: authUsernameLength.
  ///
  /// In ca, this message translates to:
  /// **'El nom d’usuari ha de tenir entre 3 i 30 caràcters.'**
  String get authUsernameLength;

  /// Text de la interfície: authUsernameCharacters.
  ///
  /// In ca, this message translates to:
  /// **'Utilitza només lletres, números, punt, guió o guió baix.'**
  String get authUsernameCharacters;

  /// Text de la interfície: authEmailRequired.
  ///
  /// In ca, this message translates to:
  /// **'El correu electrònic és obligatori.'**
  String get authEmailRequired;

  /// Text de la interfície: authEmailInvalid.
  ///
  /// In ca, this message translates to:
  /// **'Introdueix un correu electrònic vàlid.'**
  String get authEmailInvalid;

  /// Text de la interfície: authPasswordRequired.
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya és obligatòria.'**
  String get authPasswordRequired;

  /// Text de la interfície: authPasswordShort.
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya ha de tenir almenys 8 caràcters.'**
  String get authPasswordShort;

  /// Text de la interfície: authPasswordLong.
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya no pot superar els 72 bytes UTF-8.'**
  String get authPasswordLong;

  /// Text de la interfície: authPasswordControls.
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya no pot contenir caràcters de control.'**
  String get authPasswordControls;

  /// Text de la interfície: authPasswordMismatch.
  ///
  /// In ca, this message translates to:
  /// **'Les contrasenyes no coincideixen.'**
  String get authPasswordMismatch;

  /// Text de la interfície: loginPasswordChanged.
  ///
  /// In ca, this message translates to:
  /// **'Contrasenya canviada. Ja pots iniciar sessió amb la nova.'**
  String get loginPasswordChanged;

  /// Text de la interfície: loginSessionSaveError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut desar la sessió de forma segura. Torna-ho a provar.'**
  String get loginSessionSaveError;

  /// Text de la interfície: loginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get loginTitle;

  /// Text de la interfície: loginWelcome.
  ///
  /// In ca, this message translates to:
  /// **'Benvingut/da de nou'**
  String get loginWelcome;

  /// Text de la interfície: loginIntro.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per accedir al teu perfil i les teves preferències.'**
  String get loginIntro;

  /// Text de la interfície: loginEmail.
  ///
  /// In ca, this message translates to:
  /// **'Correu electrònic'**
  String get loginEmail;

  /// Text de la interfície: loginPassword.
  ///
  /// In ca, this message translates to:
  /// **'Contrasenya'**
  String get loginPassword;

  /// Text de la interfície: loginShowPassword.
  ///
  /// In ca, this message translates to:
  /// **'Mostra la contrasenya'**
  String get loginShowPassword;

  /// Text de la interfície: loginHidePassword.
  ///
  /// In ca, this message translates to:
  /// **'Amaga la contrasenya'**
  String get loginHidePassword;

  /// Text de la interfície: loginForgotPassword.
  ///
  /// In ca, this message translates to:
  /// **'He oblidat la contrasenya'**
  String get loginForgotPassword;

  /// Text de la interfície: registerSessionSaveError.
  ///
  /// In ca, this message translates to:
  /// **'El compte s’ha creat, però no s’ha pogut desar la sessió de forma segura. Inicia sessió per continuar.'**
  String get registerSessionSaveError;

  /// Text de la interfície: registerTitle.
  ///
  /// In ca, this message translates to:
  /// **'Crear compte'**
  String get registerTitle;

  /// Text de la interfície: registerWelcome.
  ///
  /// In ca, this message translates to:
  /// **'Uneix-te a Caliu'**
  String get registerWelcome;

  /// Text de la interfície: registerIntro.
  ///
  /// In ca, this message translates to:
  /// **'Crea el teu compte per accedir a les funcionalitats personalitzades.'**
  String get registerIntro;

  /// Text de la interfície: registerUsername.
  ///
  /// In ca, this message translates to:
  /// **'Nom d’usuari'**
  String get registerUsername;

  /// Text de la interfície: registerEmail.
  ///
  /// In ca, this message translates to:
  /// **'Correu electrònic'**
  String get registerEmail;

  /// Text de la interfície: registerPassword.
  ///
  /// In ca, this message translates to:
  /// **'Contrasenya'**
  String get registerPassword;

  /// Text de la interfície: registerPasswordHelp.
  ///
  /// In ca, this message translates to:
  /// **'Mínim 8 caràcters Unicode i màxim 72 bytes UTF-8.'**
  String get registerPasswordHelp;

  /// Text de la interfície: registerShowPassword.
  ///
  /// In ca, this message translates to:
  /// **'Mostra la contrasenya'**
  String get registerShowPassword;

  /// Text de la interfície: registerHidePassword.
  ///
  /// In ca, this message translates to:
  /// **'Amaga la contrasenya'**
  String get registerHidePassword;

  /// Text de la interfície: registerConfirmPassword.
  ///
  /// In ca, this message translates to:
  /// **'Repeteix la contrasenya'**
  String get registerConfirmPassword;

  /// Text de la interfície: passwordResetSendError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut enviar el correu. Torna-ho a provar.'**
  String get passwordResetSendError;

  /// Text de la interfície: passwordResetTitle.
  ///
  /// In ca, this message translates to:
  /// **'He oblidat la contrasenya'**
  String get passwordResetTitle;

  /// Text de la interfície: passwordResetRecover.
  ///
  /// In ca, this message translates to:
  /// **'Recupera el teu compte'**
  String get passwordResetRecover;

  /// Text de la interfície: passwordResetIntro.
  ///
  /// In ca, this message translates to:
  /// **'Escriu el correu del teu compte i t\'enviarem un codi per establir una contrasenya nova.'**
  String get passwordResetIntro;

  /// Text de la interfície: passwordResetEmail.
  ///
  /// In ca, this message translates to:
  /// **'Correu electrònic'**
  String get passwordResetEmail;

  /// Text de la interfície: passwordResetSend.
  ///
  /// In ca, this message translates to:
  /// **'Envia les instruccions'**
  String get passwordResetSend;

  /// Text de la interfície: passwordResetHaveCode.
  ///
  /// In ca, this message translates to:
  /// **'Ja tinc un codi'**
  String get passwordResetHaveCode;

  /// Text de la interfície: passwordResetCheckEmail.
  ///
  /// In ca, this message translates to:
  /// **'Revisa el teu correu'**
  String get passwordResetCheckEmail;

  /// Text de la interfície: passwordResetEmailSent.
  ///
  /// In ca, this message translates to:
  /// **'Si {email} correspon a un compte de Caliu, rebràs un correu amb un codi per canviar la contrasenya. El codi caduca d’aquí a una estona.'**
  String passwordResetEmailSent(String email);

  /// Text de la interfície: passwordResetEnterCode.
  ///
  /// In ca, this message translates to:
  /// **'Introdueix el codi'**
  String get passwordResetEnterCode;

  /// Text de la interfície: passwordResetResend.
  ///
  /// In ca, this message translates to:
  /// **'No l\'he rebut: torna a enviar'**
  String get passwordResetResend;

  /// Text de la interfície: passwordResetChangeError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut canviar la contrasenya. Torna-ho a provar.'**
  String get passwordResetChangeError;

  /// Text de la interfície: newPasswordTitle.
  ///
  /// In ca, this message translates to:
  /// **'Nova contrasenya'**
  String get newPasswordTitle;

  /// Text de la interfície: newPasswordIntro.
  ///
  /// In ca, this message translates to:
  /// **'Escriu el codi que t\'hem enviat per correu i la contrasenya nova.'**
  String get newPasswordIntro;

  /// Text de la interfície: newPasswordCode.
  ///
  /// In ca, this message translates to:
  /// **'Codi del correu'**
  String get newPasswordCode;

  /// Text de la interfície: newPasswordCodeRequired.
  ///
  /// In ca, this message translates to:
  /// **'Escriu el codi del correu.'**
  String get newPasswordCodeRequired;

  /// Text de la interfície: newPasswordLabel.
  ///
  /// In ca, this message translates to:
  /// **'Contrasenya nova'**
  String get newPasswordLabel;

  /// Text de la interfície: newPasswordShow.
  ///
  /// In ca, this message translates to:
  /// **'Mostra la contrasenya'**
  String get newPasswordShow;

  /// Text de la interfície: newPasswordHide.
  ///
  /// In ca, this message translates to:
  /// **'Amaga la contrasenya'**
  String get newPasswordHide;

  /// Text de la interfície: newPasswordConfirm.
  ///
  /// In ca, this message translates to:
  /// **'Repeteix la contrasenya nova'**
  String get newPasswordConfirm;

  /// Text de la interfície: newPasswordSave.
  ///
  /// In ca, this message translates to:
  /// **'Canvia la contrasenya'**
  String get newPasswordSave;

  /// Text de la interfície: eventDatePending.
  ///
  /// In ca, this message translates to:
  /// **'Data per confirmar'**
  String get eventDatePending;

  /// Text de la interfície: eventToday.
  ///
  /// In ca, this message translates to:
  /// **'Avui'**
  String get eventToday;

  /// Text de la interfície: eventTomorrow.
  ///
  /// In ca, this message translates to:
  /// **'Demà'**
  String get eventTomorrow;

  /// Text de la interfície: eventUntil.
  ///
  /// In ca, this message translates to:
  /// **'Fins al {date}'**
  String eventUntil(String date);

  /// Text de la interfície: eventDateTime.
  ///
  /// In ca, this message translates to:
  /// **'{date} · {time} h'**
  String eventDateTime(String date, String time);

  /// Text de la interfície: eventKilometers.
  ///
  /// In ca, this message translates to:
  /// **'{distance} km'**
  String eventKilometers(String distance);

  /// Text de la interfície: eventFree.
  ///
  /// In ca, this message translates to:
  /// **'Gratuït'**
  String get eventFree;

  /// Text de la interfície: eventLoadError.
  ///
  /// In ca, this message translates to:
  /// **'Error carregant l\'esdeveniment'**
  String get eventLoadError;

  /// Text de la interfície: eventInvalidOfficialUrl.
  ///
  /// In ca, this message translates to:
  /// **'L’enllaç oficial no és vàlid'**
  String get eventInvalidOfficialUrl;

  /// Text de la interfície: eventOpenUrlError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut obrir l’enllaç'**
  String get eventOpenUrlError;

  /// Text de la interfície: eventLocationUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'La ubicació de l’esdeveniment no està disponible'**
  String get eventLocationUnavailable;

  /// Text de la interfície: eventRouteError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut obrir la ruta a Google Maps'**
  String get eventRouteError;

  /// Text de la interfície: eventRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get eventRetry;

  /// Text de la interfície: eventShare.
  ///
  /// In ca, this message translates to:
  /// **'Compartir'**
  String get eventShare;

  /// Etiqueta de la data al text compartit d’un esdeveniment.
  ///
  /// In ca, this message translates to:
  /// **'Data'**
  String get eventShareDate;

  /// Etiqueta del lloc al text compartit d’un esdeveniment.
  ///
  /// In ca, this message translates to:
  /// **'Lloc'**
  String get eventSharePlace;

  /// Avís quan falla el menú de compartir del dispositiu.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut compartir l’esdeveniment. Torna-ho a provar.'**
  String get eventShareError;

  /// Text de la interfície: eventCalendarError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut obrir Google Calendar'**
  String get eventCalendarError;

  /// Text de la interfície: eventAddToCalendar.
  ///
  /// In ca, this message translates to:
  /// **'Afegir al calendari'**
  String get eventAddToCalendar;

  /// Text de la interfície: eventShowOnMap.
  ///
  /// In ca, this message translates to:
  /// **'Veure al mapa'**
  String get eventShowOnMap;

  /// Text de la interfície: eventAbout.
  ///
  /// In ca, this message translates to:
  /// **'SOBRE L\'ESDEVENIMENT'**
  String get eventAbout;

  /// Text de la interfície: eventOfficialWebsite.
  ///
  /// In ca, this message translates to:
  /// **'Web oficial'**
  String get eventOfficialWebsite;

  /// Text de la interfície: eventDirections.
  ///
  /// In ca, this message translates to:
  /// **'Veure ruta'**
  String get eventDirections;

  /// Text de la interfície: eventViewDetails.
  ///
  /// In ca, this message translates to:
  /// **'Veure fitxa'**
  String get eventViewDetails;

  /// Text de la interfície: mapRationaleTitle.
  ///
  /// In ca, this message translates to:
  /// **'Ubicació'**
  String get mapRationaleTitle;

  /// Text de la interfície: mapRationaleBody.
  ///
  /// In ca, this message translates to:
  /// **'Caliu fa servir la teva ubicació per centrar el mapa i mostrar-te esdeveniments a prop. No la compartim amb tercers.'**
  String get mapRationaleBody;

  /// Text de la interfície: mapRationaleContinue.
  ///
  /// In ca, this message translates to:
  /// **'Continuar'**
  String get mapRationaleContinue;

  /// Text de la interfície: mapRationaleNotNow.
  ///
  /// In ca, this message translates to:
  /// **'Ara no'**
  String get mapRationaleNotNow;

  /// Text de la interfície: mapBannerDenied.
  ///
  /// In ca, this message translates to:
  /// **'Sense ubicació: explora Catalunya o cerca per comarca i municipi.'**
  String get mapBannerDenied;

  /// Text de la interfície: mapBannerDeniedForever.
  ///
  /// In ca, this message translates to:
  /// **'Permís d\'ubicació bloquejat. Obre la configuració per activar-lo.'**
  String get mapBannerDeniedForever;

  /// Text de la interfície: mapBannerServiceOff.
  ///
  /// In ca, this message translates to:
  /// **'Els serveis d\'ubicació estan desactivats.'**
  String get mapBannerServiceOff;

  /// Text de la interfície: mapBannerGpsFailed.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut obtenir el GPS.'**
  String get mapBannerGpsFailed;

  /// Text de la interfície: mapSettings.
  ///
  /// In ca, this message translates to:
  /// **'Configuració'**
  String get mapSettings;

  /// Text de la interfície: mapRetry.
  ///
  /// In ca, this message translates to:
  /// **'Reintentar'**
  String get mapRetry;

  /// Text de la interfície: mapOpenSettingsTitle.
  ///
  /// In ca, this message translates to:
  /// **'Permís d\'ubicació'**
  String get mapOpenSettingsTitle;

  /// Text de la interfície: mapOpenSettingsBody.
  ///
  /// In ca, this message translates to:
  /// **'Has bloquejat l\'accés a la ubicació. Sense aquest permís no podem centrar el mapa a la teva posició.\n\nVols obrir la configuració de l\'app per activar-lo?'**
  String get mapOpenSettingsBody;

  /// Text de la interfície: mapOpenSettingsConfirm.
  ///
  /// In ca, this message translates to:
  /// **'Obrir configuració'**
  String get mapOpenSettingsConfirm;

  /// Text de la interfície: locationHelpTitle.
  ///
  /// In ca, this message translates to:
  /// **'Activa la ubicació al navegador'**
  String get locationHelpTitle;

  /// Text de la interfície: locationHelpBody.
  ///
  /// In ca, this message translates to:
  /// **'Des del navegador, Caliu no pot obrir la configuració del mòbil. Per activar la ubicació:\n\n• iPhone: Configuració › Privadesa i seguretat › Localització. Activa-la i, a la llista, toca el navegador (Llocs web de Safari o Chrome) i tria «Mentre s\'utilitza l\'app». Si encara no funciona, a Safari: Configuració › Apps › Safari › Ubicació › Preguntar.\n\nA Safari, obre Caliu i toca Menú de pàgina › Configuració del lloc web › Ubicació. Tria «Preguntar» o «Permetre».\n\n• Android: toca la icona de l\'esquerra de l\'adreça › Permisos › Ubicació › Permet.\n\n• Ordinador: fes clic a la icona de l\'esquerra de l\'adreça i permet la ubicació.\n\nDesprés, torna a carregar la pàgina.'**
  String get locationHelpBody;

  /// Text de la interfície: locationAppTitle.
  ///
  /// In ca, this message translates to:
  /// **'Activa la ubicació per a Caliu'**
  String get locationAppTitle;

  /// Text de la interfície: locationAppBody.
  ///
  /// In ca, this message translates to:
  /// **'Android › Configuració › Aplicacions › Caliu › Permisos › Ubicació › Permet mentre s’utilitza l’app.\n\niPhone › Configuració › Privadesa i seguretat › Localització › Caliu › Mentre s’utilitza l’app.\n\nTorna a Caliu i prova-ho de nou.'**
  String get locationAppBody;

  /// Text de la interfície: locationHelpOk.
  ///
  /// In ca, this message translates to:
  /// **'Entesos'**
  String get locationHelpOk;

  /// Text de la interfície: mapComarcaLabel.
  ///
  /// In ca, this message translates to:
  /// **'Comarca'**
  String get mapComarcaLabel;

  /// Text de la interfície: mapLocalityHint.
  ///
  /// In ca, this message translates to:
  /// **'Comarca o municipi'**
  String get mapLocalityHint;

  /// Text de la interfície: mapMunicipalityLabel.
  ///
  /// In ca, this message translates to:
  /// **'Municipi'**
  String get mapMunicipalityLabel;

  /// Text de la interfície: mapAllComarques.
  ///
  /// In ca, this message translates to:
  /// **'Totes les comarques'**
  String get mapAllComarques;

  /// Text de la interfície: mapAllMunicipalities.
  ///
  /// In ca, this message translates to:
  /// **'Tots els municipis'**
  String get mapAllMunicipalities;

  /// Text de la interfície: mapLocationsLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les comarques i els municipis.'**
  String get mapLocationsLoadError;

  /// Text de la interfície: mapNoEventsForPlace.
  ///
  /// In ca, this message translates to:
  /// **'No hi ha esdeveniments en aquesta localitat.'**
  String get mapNoEventsForPlace;

  /// Estat buit del mapa quan hi ha esdeveniments però cap té coordenades.
  ///
  /// In ca, this message translates to:
  /// **'Els esdeveniments d\'aquesta localitat no tenen coordenades per mostrar-los al mapa.'**
  String get mapNoCoordinatesForPlace;

  /// Text de la interfície: mapEventsLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els esdeveniments.'**
  String get mapEventsLoadError;

  /// Text de la interfície: mapNoEventsInRadius.
  ///
  /// In ca, this message translates to:
  /// **'Cap esdeveniment amb ubicació en aquest radi.'**
  String get mapNoEventsInRadius;

  /// Text de la interfície: mapOpenMapsError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut obrir Google Maps'**
  String get mapOpenMapsError;

  /// Text de la interfície: mapTitle.
  ///
  /// In ca, this message translates to:
  /// **'Mapa'**
  String get mapTitle;

  /// Text de la interfície: mapRecenter.
  ///
  /// In ca, this message translates to:
  /// **'Centrar a la meva ubicació'**
  String get mapRecenter;

  /// Text de la interfície: mapEnableLocation.
  ///
  /// In ca, this message translates to:
  /// **'Activar ubicació'**
  String get mapEnableLocation;

  /// Text de la interfície: mapSearch.
  ///
  /// In ca, this message translates to:
  /// **'Cerca'**
  String get mapSearch;

  /// Text de la interfície: mapRefresh.
  ///
  /// In ca, this message translates to:
  /// **'Actualitzar'**
  String get mapRefresh;

  /// Text de la interfície: mapOpenInMaps.
  ///
  /// In ca, this message translates to:
  /// **'Obrir a Google Maps ↗'**
  String get mapOpenInMaps;

  /// Text de la interfície: searchLoadError.
  ///
  /// In ca, this message translates to:
  /// **'Error cercant esdeveniments'**
  String get searchLoadError;

  /// Text de la interfície: searchLocationsError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar les comarques i els municipis.'**
  String get searchLocationsError;

  /// Text de la interfície: searchFilter.
  ///
  /// In ca, this message translates to:
  /// **'Filtrar'**
  String get searchFilter;

  /// Text de la interfície: searchCloseFilters.
  ///
  /// In ca, this message translates to:
  /// **'Tancar filtres'**
  String get searchCloseFilters;

  /// Text de la interfície: searchReset.
  ///
  /// In ca, this message translates to:
  /// **'Restablir tot'**
  String get searchReset;

  /// Text de la interfície: searchHint.
  ///
  /// In ca, this message translates to:
  /// **'Cerca esdeveniments, llocs…'**
  String get searchHint;

  /// Text de la interfície: searchClear.
  ///
  /// In ca, this message translates to:
  /// **'Esborrar cerca'**
  String get searchClear;

  /// Text de la interfície: searchCategories.
  ///
  /// In ca, this message translates to:
  /// **'CATEGORIES'**
  String get searchCategories;

  /// Text de la interfície: searchAllCounties.
  ///
  /// In ca, this message translates to:
  /// **'Totes les comarques'**
  String get searchAllCounties;

  /// Text de la interfície: searchAllMunicipalities.
  ///
  /// In ca, this message translates to:
  /// **'Tots els municipis'**
  String get searchAllMunicipalities;

  /// Text de la interfície: searchCounty.
  ///
  /// In ca, this message translates to:
  /// **'Comarca'**
  String get searchCounty;

  /// Text de la interfície: searchMunicipality.
  ///
  /// In ca, this message translates to:
  /// **'Municipi'**
  String get searchMunicipality;

  /// Text de la interfície: searchNoLocations.
  ///
  /// In ca, this message translates to:
  /// **'No hi ha localitats disponibles.'**
  String get searchNoLocations;

  /// Text de la interfície: searchReloadLocations.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a carregar localitats'**
  String get searchReloadLocations;

  /// Text de la interfície: searchPrice.
  ///
  /// In ca, this message translates to:
  /// **'PREU'**
  String get searchPrice;

  /// Text de la interfície: searchAnyPrice.
  ///
  /// In ca, this message translates to:
  /// **'Tots'**
  String get searchAnyPrice;

  /// Text de la interfície: searchFree.
  ///
  /// In ca, this message translates to:
  /// **'Gratuïts'**
  String get searchFree;

  /// Text de la interfície: searchPaid.
  ///
  /// In ca, this message translates to:
  /// **'De pagament'**
  String get searchPaid;

  /// Text de la interfície: searchDateTime.
  ///
  /// In ca, this message translates to:
  /// **'DATA I HORA'**
  String get searchDateTime;

  /// Text de la interfície: searchCounting.
  ///
  /// In ca, this message translates to:
  /// **'Comptant…'**
  String get searchCounting;

  /// Text de la interfície: searchUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'No disponible'**
  String get searchUnavailable;

  /// Text de la interfície: searchApply.
  ///
  /// In ca, this message translates to:
  /// **'Aplicar filtres'**
  String get searchApply;

  /// Text de la interfície: searchRadius.
  ///
  /// In ca, this message translates to:
  /// **'RADI DE DISTÀNCIA'**
  String get searchRadius;

  /// Text de la interfície: searchLocating.
  ///
  /// In ca, this message translates to:
  /// **'Obtenint ubicació…'**
  String get searchLocating;

  /// Text de la interfície: searchRemoveRadius.
  ///
  /// In ca, this message translates to:
  /// **'Treure radi'**
  String get searchRemoveRadius;

  /// Text de la interfície: searchTitle.
  ///
  /// In ca, this message translates to:
  /// **'Cerca'**
  String get searchTitle;

  /// Text de la interfície: searchFilters.
  ///
  /// In ca, this message translates to:
  /// **'Filtres'**
  String get searchFilters;

  /// Text de la interfície: searchSearching.
  ///
  /// In ca, this message translates to:
  /// **'Cercant…'**
  String get searchSearching;

  /// Text de la interfície: searchSubmit.
  ///
  /// In ca, this message translates to:
  /// **'Cercar'**
  String get searchSubmit;

  /// Text de la interfície: searchRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get searchRetry;

  /// Text de la interfície: searchEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Cap esdeveniment amb aquests criteris'**
  String get searchEmpty;

  /// Text de la interfície: searchEventCount.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{{count} esdeveniment} other{{count} esdeveniments}}'**
  String searchEventCount(int count);

  /// Text de la interfície: searchToday.
  ///
  /// In ca, this message translates to:
  /// **'Avui'**
  String get searchToday;

  /// Text de la interfície: searchTomorrow.
  ///
  /// In ca, this message translates to:
  /// **'Demà'**
  String get searchTomorrow;

  /// Text de la interfície: searchWeekend.
  ///
  /// In ca, this message translates to:
  /// **'Cap de setmana'**
  String get searchWeekend;

  /// Text de la interfície: searchLocationRequired.
  ///
  /// In ca, this message translates to:
  /// **'No podem aplicar el radi sense la teva ubicació. Activa-la i torna-ho a provar.'**
  String get searchLocationRequired;

  /// Text de la interfície: searchCountError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut calcular el recompte.'**
  String get searchCountError;

  /// Text de la interfície: preferencesLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar les categories o preferències. Torna-ho a provar.'**
  String get preferencesLoadError;

  /// Text de la interfície: preferencesSaveError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut desar les preferències. Torna-ho a provar.'**
  String get preferencesSaveError;

  /// Text de la interfície: preferencesTitle.
  ///
  /// In ca, this message translates to:
  /// **'Preferències culturals'**
  String get preferencesTitle;

  /// Text de la interfície: preferencesRetry.
  ///
  /// In ca, this message translates to:
  /// **'Torna-ho a provar'**
  String get preferencesRetry;

  /// Text de la interfície: preferencesRadius.
  ///
  /// In ca, this message translates to:
  /// **'Radi d’activitat'**
  String get preferencesRadius;

  /// Text de la interfície: preferencesRadiusDescription.
  ///
  /// In ca, this message translates to:
  /// **'El mapa i la cerca mostraran els esdeveniments a menys de {distance} km de la teva ubicació.'**
  String preferencesRadiusDescription(String distance);

  /// Text de la interfície: preferencesNoDistanceLimit.
  ///
  /// In ca, this message translates to:
  /// **'Sense límit de distància.'**
  String get preferencesNoDistanceLimit;

  /// Text de la interfície: preferencesNoCategories.
  ///
  /// In ca, this message translates to:
  /// **'Ara mateix no hi ha categories disponibles.'**
  String get preferencesNoCategories;

  /// Text de la interfície: preferencesChooseCategories.
  ///
  /// In ca, this message translates to:
  /// **'Tria les categories que t’interessen'**
  String get preferencesChooseCategories;

  /// Text de la interfície: preferencesSave.
  ///
  /// In ca, this message translates to:
  /// **'Desa preferències'**
  String get preferencesSave;

  /// Text de la interfície: publicSharedEvents.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, =0{Cap acte compartit} one{1 acte compartit} other{{count} actes compartits}}'**
  String publicSharedEvents(int count);

  /// Text de la interfície: publicFollowersNoun.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{seguidor} other{seguidors}}'**
  String publicFollowersNoun(int count);

  /// Text de la interfície: publicFollowingNoun.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{seguit} other{seguits}}'**
  String publicFollowingNoun(int count);

  /// Text de la interfície: publicLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar el perfil'**
  String get publicLoadError;

  /// Text de la interfície: publicFollowError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut actualitzar el seguiment'**
  String get publicFollowError;

  /// Text de la interfície: publicUnfollowed.
  ///
  /// In ca, this message translates to:
  /// **'Has deixat de seguir {username}'**
  String publicUnfollowed(String username);

  /// Text de la interfície: publicFollowed.
  ///
  /// In ca, this message translates to:
  /// **'Ara segueixes {username}'**
  String publicFollowed(String username);

  /// Text de la interfície: publicLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure perfils d\'altres usuaris.'**
  String get publicLoginNotice;

  /// Text de la interfície: publicLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure perfils d\'altres usuaris'**
  String get publicLoginTitle;

  /// Text de la interfície: publicSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get publicSignIn;

  /// Text de la interfície: publicNotFound.
  ///
  /// In ca, this message translates to:
  /// **'Aquest usuari no existeix'**
  String get publicNotFound;

  /// Text de la interfície: publicNotFoundBody.
  ///
  /// In ca, this message translates to:
  /// **'Potser ha canviat de nom o ha eliminat el compte. Comprova l\'enllaç i torna-ho a provar.'**
  String get publicNotFoundBody;

  /// Text de la interfície: publicRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get publicRetry;

  /// Text de la interfície: publicSharedEventsHelp.
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniments als quals heu anat tots dos'**
  String get publicSharedEventsHelp;

  /// Text de la interfície: publicFollowing.
  ///
  /// In ca, this message translates to:
  /// **'Seguint'**
  String get publicFollowing;

  /// Text de la interfície: publicFollow.
  ///
  /// In ca, this message translates to:
  /// **'Seguir'**
  String get publicFollow;

  /// Text de la interfície: followListCount.
  ///
  /// In ca, this message translates to:
  /// **'{label} · {count}'**
  String followListCount(String label, int count);

  /// Text de la interfície: followListLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les llistes'**
  String get followListLoadError;

  /// Text de la interfície: followListFollowers.
  ///
  /// In ca, this message translates to:
  /// **'Seguidors'**
  String get followListFollowers;

  /// Text de la interfície: followListFollowing.
  ///
  /// In ca, this message translates to:
  /// **'Seguits'**
  String get followListFollowing;

  /// Text de la interfície: followListRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get followListRetry;

  /// Text de la interfície: followListNoFollowers.
  ///
  /// In ca, this message translates to:
  /// **'Encara no té seguidors'**
  String get followListNoFollowers;

  /// Text de la interfície: followListNoFollowing.
  ///
  /// In ca, this message translates to:
  /// **'Encara no segueix ningú'**
  String get followListNoFollowing;

  /// Text de la interfície: followListYouFollow.
  ///
  /// In ca, this message translates to:
  /// **'El segueixes'**
  String get followListYouFollow;

  /// Text de la interfície: achievementsUnlocked.
  ///
  /// In ca, this message translates to:
  /// **'Aconseguida'**
  String get achievementsUnlocked;

  /// Text de la interfície: achievementsFraction.
  ///
  /// In ca, this message translates to:
  /// **'{progress}/{target}'**
  String achievementsFraction(int progress, int target);

  /// Text de la interfície: achievementsLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els assoliments'**
  String get achievementsLoadError;

  /// Text de la interfície: achievementsLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure els teus assoliments.'**
  String get achievementsLoginNotice;

  /// Text de la interfície: achievementsTitle.
  ///
  /// In ca, this message translates to:
  /// **'Assoliments'**
  String get achievementsTitle;

  /// Text de la interfície: achievementsLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure els teus assoliments'**
  String get achievementsLoginTitle;

  /// Text de la interfície: achievementsSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get achievementsSignIn;

  /// Text de la interfície: achievementsRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get achievementsRetry;

  /// Botó per tornar a carregar el progrés dels assoliments (tasca #251).
  ///
  /// In ca, this message translates to:
  /// **'Actualitza'**
  String get achievementsRefresh;

  /// Text de la interfície: achievementsEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no hi ha assoliments disponibles'**
  String get achievementsEmpty;

  /// Text de la interfície: achievementsCollection.
  ///
  /// In ca, this message translates to:
  /// **'{unlocked} de {total, plural, one{{total} medalla} other{{total} medalles}}'**
  String achievementsCollection(int unlocked, int total);

  /// Text de la interfície: achievementsComplete.
  ///
  /// In ca, this message translates to:
  /// **'Has completat la col·lecció!'**
  String get achievementsComplete;

  /// Text de la interfície: achievementsKeepGoing.
  ///
  /// In ca, this message translates to:
  /// **'Continua participant per completar la col·lecció.'**
  String get achievementsKeepGoing;

  /// Text de la interfície: achievementsMedalUnlocked.
  ///
  /// In ca, this message translates to:
  /// **'Medalla aconseguida'**
  String get achievementsMedalUnlocked;

  /// Text de la interfície: achievementsMedalLocked.
  ///
  /// In ca, this message translates to:
  /// **'Medalla bloquejada'**
  String get achievementsMedalLocked;

  /// Text de la interfície: achievementsUnlockedExclamation.
  ///
  /// In ca, this message translates to:
  /// **'Aconseguida!'**
  String get achievementsUnlockedExclamation;

  /// Text de la interfície: achievementsProgress.
  ///
  /// In ca, this message translates to:
  /// **'Progrés: {progress} de {target}'**
  String achievementsProgress(int progress, int target);

  /// Text de la interfície: activityToday.
  ///
  /// In ca, this message translates to:
  /// **'avui'**
  String get activityToday;

  /// Text de la interfície: activityYesterday.
  ///
  /// In ca, this message translates to:
  /// **'ahir'**
  String get activityYesterday;

  /// Text de la interfície: activityDaysAgo.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{fa 1 dia} other{fa {count} dies}}'**
  String activityDaysAgo(int count);

  /// Text de la interfície: activityRecentPeriod.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{Darrer mes} other{Darrers {count} mesos}}'**
  String activityRecentPeriod(int count);

  /// Text de la interfície: activityLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'activitat'**
  String get activityLoadError;

  /// Text de la interfície: activityLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure la teva activitat.'**
  String get activityLoginNotice;

  /// Text de la interfície: activityLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure la teva activitat'**
  String get activityLoginTitle;

  /// Text de la interfície: activitySignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get activitySignIn;

  /// Text de la interfície: activityRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get activityRetry;

  /// Text de la interfície: activityEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no hi ha activitat'**
  String get activityEmpty;

  /// Text de la interfície: activityEmptyBody.
  ///
  /// In ca, this message translates to:
  /// **'Aquí veuràs els esdeveniments als quals assisteixis.'**
  String get activityEmptyBody;

  /// Text de la interfície: activityNoRecent.
  ///
  /// In ca, this message translates to:
  /// **'Cap assistència en aquest període.'**
  String get activityNoRecent;

  /// Text de la interfície: activityOlder.
  ///
  /// In ca, this message translates to:
  /// **'Anteriors'**
  String get activityOlder;

  /// Text de la interfície: activitySectionCount.
  ///
  /// In ca, this message translates to:
  /// **'{title} · {count}'**
  String activitySectionCount(String title, int count);

  /// Text de la interfície: activityAttendedWhen.
  ///
  /// In ca, this message translates to:
  /// **'Has assistit a · {when}'**
  String activityAttendedWhen(String when);

  /// Text de la interfície: attendedYearCount.
  ///
  /// In ca, this message translates to:
  /// **'{year} · {count, plural, one{{count} esdeveniment} other{{count} esdeveniments}}'**
  String attendedYearCount(String year, int count);

  /// Text de la interfície: attendedLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'historial'**
  String get attendedLoadError;

  /// Text de la interfície: attendedLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure el teu historial.'**
  String get attendedLoginNotice;

  /// Text de la interfície: attendedLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure el teu historial'**
  String get attendedLoginTitle;

  /// Text de la interfície: attendedSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get attendedSignIn;

  /// Text de la interfície: attendedRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get attendedRetry;

  /// Text de la interfície: attendedEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no has assistit a cap esdeveniment'**
  String get attendedEmpty;

  /// Text de la interfície: attendedEmptyBody.
  ///
  /// In ca, this message translates to:
  /// **'Quan assisteixis a exposicions, fires o concerts, els trobaràs aquí per recordar-los.'**
  String get attendedEmptyBody;

  /// Text de la interfície: favoritesRemoveError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut treure dels preferits'**
  String get favoritesRemoveError;

  /// Text de la interfície: favoritesRestoreError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut tornar a afegir als preferits'**
  String get favoritesRestoreError;

  /// Text de la interfície: favoritesRemoved.
  ///
  /// In ca, this message translates to:
  /// **'\"{title}\" eliminat de preferits'**
  String favoritesRemoved(String title);

  /// Text de la interfície: favoritesUndo.
  ///
  /// In ca, this message translates to:
  /// **'Desfer'**
  String get favoritesUndo;

  /// Text de la interfície: favoritesLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure els teus preferits'**
  String get favoritesLoginTitle;

  /// Text de la interfície: favoritesSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get favoritesSignIn;

  /// Text de la interfície: favoritesRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get favoritesRetry;

  /// Text de la interfície: favoritesEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tens preferits'**
  String get favoritesEmpty;

  /// Text de la interfície: favoritesEmptyBody.
  ///
  /// In ca, this message translates to:
  /// **'Toca el cor d\'un esdeveniment per guardar-lo aquí i trobar-lo fàcilment.'**
  String get favoritesEmptyBody;

  /// Text de la interfície: favoritesRemove.
  ///
  /// In ca, this message translates to:
  /// **'Treure'**
  String get favoritesRemove;

  /// Text de la interfície: favoritesLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per guardar els teus preferits.'**
  String get favoritesLoginNotice;

  /// Text de la interfície: favoritesLoginDialogTitle.
  ///
  /// In ca, this message translates to:
  /// **'Guarda els teus preferits'**
  String get favoritesLoginDialogTitle;

  /// Text de la interfície: favoritesLoginDialogBody.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per guardar esdeveniments a Preferits i trobar-los des de qualsevol dispositiu.'**
  String get favoritesLoginDialogBody;

  /// Text de la interfície: favoritesNotNow.
  ///
  /// In ca, this message translates to:
  /// **'Ara no'**
  String get favoritesNotNow;

  /// Text de la interfície: favoritesLoginAction.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get favoritesLoginAction;

  /// Text de la interfície: favoritesUpdateError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut actualitzar els preferits'**
  String get favoritesUpdateError;

  /// Text de la interfície: favoritesSaved.
  ///
  /// In ca, this message translates to:
  /// **'Desat'**
  String get favoritesSaved;

  /// Text de la interfície: favoritesSave.
  ///
  /// In ca, this message translates to:
  /// **'Desar'**
  String get favoritesSave;

  /// Text de la interfície: favoritesRemoveTooltip.
  ///
  /// In ca, this message translates to:
  /// **'Treure de preferits'**
  String get favoritesRemoveTooltip;

  /// Text de la interfície: favoritesAddTooltip.
  ///
  /// In ca, this message translates to:
  /// **'Afegir a preferits'**
  String get favoritesAddTooltip;

  /// Text de la interfície: favoritesAdded.
  ///
  /// In ca, this message translates to:
  /// **'Afegit a preferits'**
  String get favoritesAdded;

  /// Text de la interfície: alertsUpdateError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut actualitzar les alertes'**
  String get alertsUpdateError;

  /// Text de la interfície: alertsMute.
  ///
  /// In ca, this message translates to:
  /// **'Silenciar alertes'**
  String get alertsMute;

  /// Text de la interfície: alertsEnable.
  ///
  /// In ca, this message translates to:
  /// **'Activar alertes'**
  String get alertsEnable;

  /// Text de la interfície: alertsEnabledFor.
  ///
  /// In ca, this message translates to:
  /// **'Alertes activades per a \"{title}\"'**
  String alertsEnabledFor(String title);

  /// Text de la interfície: alertsMutedFor.
  ///
  /// In ca, this message translates to:
  /// **'Alertes silenciades per a \"{title}\"'**
  String alertsMutedFor(String title);

  /// Text de la interfície: publicViewProfile.
  ///
  /// In ca, this message translates to:
  /// **'Veure el perfil de {username}'**
  String publicViewProfile(String username);

  /// Text de la interfície: recommendationsLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les recomanacions. Torna-ho a provar.'**
  String get recommendationsLoadError;

  /// Text de la interfície: recommendationsLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure les teves recomanacions.'**
  String get recommendationsLoginNotice;

  /// Text de la interfície: recommendationsTitle.
  ///
  /// In ca, this message translates to:
  /// **'Per a tu'**
  String get recommendationsTitle;

  /// Text de la interfície: recommendationsLoading.
  ///
  /// In ca, this message translates to:
  /// **'Carregant recomanacions…'**
  String get recommendationsLoading;

  /// Text de la interfície: recommendationsRefresh.
  ///
  /// In ca, this message translates to:
  /// **'Actualitzar'**
  String get recommendationsRefresh;

  /// Text de la interfície: recommendationsLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure recomanacions per a tu'**
  String get recommendationsLoginTitle;

  /// Text de la interfície: recommendationsLoginBody.
  ///
  /// In ca, this message translates to:
  /// **'Les fem a partir dels teus preferits, les teves preferències i la teva ubicació.'**
  String get recommendationsLoginBody;

  /// Text de la interfície: recommendationsSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get recommendationsSignIn;

  /// Text de la interfície: recommendationsRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get recommendationsRetry;

  /// Text de la interfície: recommendationsEmptyRadius.
  ///
  /// In ca, this message translates to:
  /// **'No hi ha recomanacions dins del teu radi d\'activitat'**
  String get recommendationsEmptyRadius;

  /// Text de la interfície: recommendationsEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tenim recomanacions per a tu'**
  String get recommendationsEmpty;

  /// Text de la interfície: recommendationsExpandRadius.
  ///
  /// In ca, this message translates to:
  /// **'Pots ampliar el radi a Perfil → Preferències.'**
  String get recommendationsExpandRadius;

  /// Text de la interfície: recommendationsChoosePreferences.
  ///
  /// In ca, this message translates to:
  /// **'Marca alguns esdeveniments com a preferits o tria les teves categories a Perfil → Preferències.'**
  String get recommendationsChoosePreferences;

  /// Text de la interfície: recommendationsCount.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{{count} recomanació} other{{count} recomanacions}}'**
  String recommendationsCount(int count);

  /// Text de la interfície: homeForYou.
  ///
  /// In ca, this message translates to:
  /// **'PER A TU'**
  String get homeForYou;

  /// Text de la interfície: homeRecommendations.
  ///
  /// In ca, this message translates to:
  /// **'Recomanacions'**
  String get homeRecommendations;

  /// Text de la interfície: homeSeeAll.
  ///
  /// In ca, this message translates to:
  /// **'Veure tot'**
  String get homeSeeAll;

  /// Text de la interfície: homeSeeAllRecommendations.
  ///
  /// In ca, this message translates to:
  /// **'Veure totes les recomanacions'**
  String get homeSeeAllRecommendations;

  /// Text de la interfície: chatSuggestionToday.
  ///
  /// In ca, this message translates to:
  /// **'Què puc fer avui a Barcelona?'**
  String get chatSuggestionToday;

  /// Text de la interfície: chatSuggestionFamily.
  ///
  /// In ca, this message translates to:
  /// **'Plans amb nens aquest cap de setmana'**
  String get chatSuggestionFamily;

  /// Text de la interfície: chatSuggestionConcerts.
  ///
  /// In ca, this message translates to:
  /// **'Concerts gratuïts aquesta setmana'**
  String get chatSuggestionConcerts;

  /// Text de la interfície: chatNewSaved.
  ///
  /// In ca, this message translates to:
  /// **'Conversa nova. L\'anterior és a l\'historial.'**
  String get chatNewSaved;

  /// Text de la interfície: chatNewNotSaved.
  ///
  /// In ca, this message translates to:
  /// **'Conversa nova. L\'anterior no s\'ha pogut desar a l\'historial.'**
  String get chatNewNotSaved;

  /// Text de la interfície: chatTitle.
  ///
  /// In ca, this message translates to:
  /// **'Assistent Caliu'**
  String get chatTitle;

  /// Text de la interfície: chatHistory.
  ///
  /// In ca, this message translates to:
  /// **'Historial de converses'**
  String get chatHistory;

  /// Text de la interfície: chatNewConversation.
  ///
  /// In ca, this message translates to:
  /// **'Nova conversa'**
  String get chatNewConversation;

  /// Text de la interfície: chatWelcome.
  ///
  /// In ca, this message translates to:
  /// **'Hola! Sóc l\'assistent de Caliu'**
  String get chatWelcome;

  /// Text de la interfície: chatIntro.
  ///
  /// In ca, this message translates to:
  /// **'Pregunta\'m què fer, on i quan, i et proposaré plans culturals.'**
  String get chatIntro;

  /// Text de la interfície: chatLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per parlar amb l\'assistent'**
  String get chatLoginTitle;

  /// Text de la interfície: chatSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get chatSignIn;

  /// Text de la interfície: chatClose.
  ///
  /// In ca, this message translates to:
  /// **'Tancar'**
  String get chatClose;

  /// Text de la interfície: chatInputHint.
  ///
  /// In ca, this message translates to:
  /// **'Pregunta què fer, on i quan…'**
  String get chatInputHint;

  /// Text de la interfície: chatSend.
  ///
  /// In ca, this message translates to:
  /// **'Enviar'**
  String get chatSend;

  /// Text de la interfície: chatCharacterCount.
  ///
  /// In ca, this message translates to:
  /// **'{current}/{maximum}'**
  String chatCharacterCount(int current, int maximum);

  /// Text de la interfície: chatHistoryUnexpectedError.
  ///
  /// In ca, this message translates to:
  /// **'S\'ha produït un error inesperat. Torna-ho a provar.'**
  String get chatHistoryUnexpectedError;

  /// Text de la interfície: chatHistoryTitle.
  ///
  /// In ca, this message translates to:
  /// **'Historial de converses'**
  String get chatHistoryTitle;

  /// Text de la interfície: chatHistoryLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'historial'**
  String get chatHistoryLoadError;

  /// Text de la interfície: chatHistoryRetry.
  ///
  /// In ca, this message translates to:
  /// **'Torna-ho a provar'**
  String get chatHistoryRetry;

  /// Text de la interfície: chatHistoryEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tens cap conversa'**
  String get chatHistoryEmpty;

  /// Text de la interfície: chatHistoryEmptyBody.
  ///
  /// In ca, this message translates to:
  /// **'Quan facis una pregunta a l\'assistent, la conversa apareixerà aquí perquè la puguis tornar a obrir.'**
  String get chatHistoryEmptyBody;

  /// Text de la interfície: chatHistoryCurrent.
  ///
  /// In ca, this message translates to:
  /// **'Conversa actual'**
  String get chatHistoryCurrent;

  /// Text de la interfície: chatDatePassed.
  ///
  /// In ca, this message translates to:
  /// **'Data ja passada'**
  String get chatDatePassed;

  /// Text de la interfície: chatWeekend.
  ///
  /// In ca, this message translates to:
  /// **'Cap de setmana'**
  String get chatWeekend;

  /// Text de la interfície: chatDateRange.
  ///
  /// In ca, this message translates to:
  /// **'Del {start} al {end}'**
  String chatDateRange(String start, String end);

  /// Text de la interfície: chatFree.
  ///
  /// In ca, this message translates to:
  /// **'Gratuït'**
  String get chatFree;

  /// Text de la interfície: chatPriceUpTo.
  ///
  /// In ca, this message translates to:
  /// **'Fins a {amount} €'**
  String chatPriceUpTo(String amount);

  /// Text de la interfície: chatMorning.
  ///
  /// In ca, this message translates to:
  /// **'Matí'**
  String get chatMorning;

  /// Text de la interfície: chatMidday.
  ///
  /// In ca, this message translates to:
  /// **'Migdia'**
  String get chatMidday;

  /// Text de la interfície: chatAfternoon.
  ///
  /// In ca, this message translates to:
  /// **'Tarda'**
  String get chatAfternoon;

  /// Text de la interfície: chatEvening.
  ///
  /// In ca, this message translates to:
  /// **'Vespre'**
  String get chatEvening;

  /// Text de la interfície: chatNight.
  ///
  /// In ca, this message translates to:
  /// **'Nit'**
  String get chatNight;

  /// Text de la interfície: chatFamily.
  ///
  /// In ca, this message translates to:
  /// **'Familiar'**
  String get chatFamily;

  /// Text de la interfície: chatChildren.
  ///
  /// In ca, this message translates to:
  /// **'Infantil'**
  String get chatChildren;

  /// Text de la interfície: chatInterpretedFilters.
  ///
  /// In ca, this message translates to:
  /// **'Filtres interpretats: {filters}'**
  String chatInterpretedFilters(String filters);

  /// Text de la interfície: chatUnderstood.
  ///
  /// In ca, this message translates to:
  /// **'He entès:'**
  String get chatUnderstood;

  /// Text de la interfície: chatNotSent.
  ///
  /// In ca, this message translates to:
  /// **'No enviat · Tornar a provar'**
  String get chatNotSent;

  /// Text de la interfície: chatIncompleteReply.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent no ha pogut respondre del tot.'**
  String get chatIncompleteReply;

  /// Text de la interfície: chatRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get chatRetry;

  /// Text de la interfície: chatViewEvent.
  ///
  /// In ca, this message translates to:
  /// **'Veure fitxa de {title}'**
  String chatViewEvent(String title);

  /// Text de la interfície: chatTyping.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent està escrivint'**
  String get chatTyping;

  /// Text de la interfície: chatStops.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{{count} parada} other{{count} parades}}'**
  String chatStops(int count);

  /// Text de la interfície: chatMeters.
  ///
  /// In ca, this message translates to:
  /// **'{distance} m'**
  String chatMeters(String distance);

  /// Text de la interfície: chatWalkingMinutes.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{{count} min a peu} other{{count} min a peu}}'**
  String chatWalkingMinutes(int count);

  /// Text de la interfície: chatItinerary.
  ///
  /// In ca, this message translates to:
  /// **'Itinerari'**
  String get chatItinerary;

  /// Text de la interfície: chatOpenRoute.
  ///
  /// In ca, this message translates to:
  /// **'Veure la ruta a Google Maps'**
  String get chatOpenRoute;

  /// Text de la interfície: chatViewStep.
  ///
  /// In ca, this message translates to:
  /// **'Veure fitxa de {title}'**
  String chatViewStep(String title);

  /// Text de la interfície: chatConversationMissing.
  ///
  /// In ca, this message translates to:
  /// **'Aquesta conversa ja no existeix.'**
  String get chatConversationMissing;

  /// Text de la interfície: chatSessionExpired.
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Torna a iniciar sessió.'**
  String get chatSessionExpired;

  /// Text de la interfície: authProfileFormatError.
  ///
  /// In ca, this message translates to:
  /// **'El perfil rebut no té el format esperat.'**
  String get authProfileFormatError;

  /// Text de la interfície: authCreateAccountError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut crear el compte.'**
  String get authCreateAccountError;

  /// Text de la interfície: authAccountConflict.
  ///
  /// In ca, this message translates to:
  /// **'Aquest correu electrònic o nom d’usuari ja està en ús.'**
  String get authAccountConflict;

  /// Text de la interfície: authNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get authNetworkError;

  /// Text de la interfície: authSignInError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut autenticar.'**
  String get authSignInError;

  /// Text de la interfície: authUnexpectedStatus.
  ///
  /// In ca, this message translates to:
  /// **'El servidor ha retornat una resposta inesperada ({status}).'**
  String authUnexpectedStatus(int status);

  /// Text de la interfície: authInvalidResponse.
  ///
  /// In ca, this message translates to:
  /// **'El servidor ha retornat una resposta d’autenticació no vàlida.'**
  String get authInvalidResponse;

  /// Text de la interfície: authLoadProfileError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut carregar el perfil.'**
  String get authLoadProfileError;

  /// Text de la interfície: authUpdateProfileError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut actualitzar el perfil.'**
  String get authUpdateProfileError;

  /// Text de la interfície: authUsernameConflict.
  ///
  /// In ca, this message translates to:
  /// **'Aquest nom d’usuari ja està en ús.'**
  String get authUsernameConflict;

  /// Text de la interfície: authLoadPreferencesError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar les preferències.'**
  String get authLoadPreferencesError;

  /// Text de la interfície: authSavePreferencesError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut desar les preferències.'**
  String get authSavePreferencesError;

  /// Text de la interfície: authPreferencesFormatError.
  ///
  /// In ca, this message translates to:
  /// **'La resposta de categories o preferències no té el format esperat.'**
  String get authPreferencesFormatError;

  /// Text de la interfície: authLoadCategoriesError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar les categories.'**
  String get authLoadCategoriesError;

  /// Text de la interfície: authReviewInput.
  ///
  /// In ca, this message translates to:
  /// **'Revisa les dades introduïdes.'**
  String get authReviewInput;

  /// Text de la interfície: authSessionInvalid.
  ///
  /// In ca, this message translates to:
  /// **'La sessió o les credencials no són vàlides. Inicia sessió de nou.'**
  String get authSessionInvalid;

  /// Text de la interfície: authTooManyAttempts.
  ///
  /// In ca, this message translates to:
  /// **'S’han fet massa intents. Espera una estona i torna-ho a provar.'**
  String get authTooManyAttempts;

  /// Text de la interfície: authServerError.
  ///
  /// In ca, this message translates to:
  /// **'El servidor ha tingut un problema. Torna-ho a provar més tard.'**
  String get authServerError;

  /// Text de la interfície: authLogoutError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut tancar la sessió.'**
  String get authLogoutError;

  /// Error en eliminar el compte.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut eliminar el compte. Torna-ho a provar.'**
  String get authDeleteAccountError;

  /// Error en eliminar el compte amb una contrasenya incorrecta (403).
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya no és correcta.'**
  String get authDeleteAccountWrongPassword;

  /// Text de la interfície: eventsLocationsFormatError.
  ///
  /// In ca, this message translates to:
  /// **'Resposta inesperada del catàleg de localitats'**
  String get eventsLocationsFormatError;

  /// Text de la interfície: eventsHttpStatus.
  ///
  /// In ca, this message translates to:
  /// **'HTTP {status}'**
  String eventsHttpStatus(int status);

  /// Text de la interfície: eventsUnexpectedResponse.
  ///
  /// In ca, this message translates to:
  /// **'Resposta inesperada'**
  String get eventsUnexpectedResponse;

  /// Text de la interfície: eventsListFormatError.
  ///
  /// In ca, this message translates to:
  /// **'Resposta inesperada de /events'**
  String get eventsListFormatError;

  /// Text de la interfície: eventsDetailFormatError.
  ///
  /// In ca, this message translates to:
  /// **'Resposta inesperada de /events/{id}'**
  String eventsDetailFormatError(String id);

  /// Text de la interfície: eventsCategoriesFormatError.
  ///
  /// In ca, this message translates to:
  /// **'Resposta inesperada de /events/categories'**
  String get eventsCategoriesFormatError;

  /// Text de la interfície: eventsConnectionError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar a {url} ({detail})'**
  String eventsConnectionError(String url, String detail);

  /// Text de la interfície: eventsNotFound.
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniment no trobat'**
  String get eventsNotFound;

  /// Text de la interfície: eventsApiError.
  ///
  /// In ca, this message translates to:
  /// **'API {status}: {detail}'**
  String eventsApiError(int status, String detail);

  /// Text de la interfície: chatRequestTimeout.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent està trigant massa a respondre. Torna-ho a provar.'**
  String get chatRequestTimeout;

  /// Text de la interfície: chatConnectionError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb l\'assistent. Comprova la connexió.'**
  String get chatConnectionError;

  /// Text de la interfície: chatUnexpectedResponse.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent ha retornat una resposta inesperada.'**
  String get chatUnexpectedResponse;

  /// Text de la interfície: chatUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent no està disponible ara mateix. Torna-ho a provar d\'aquí a una estona.'**
  String get chatUnavailable;

  /// Text de la interfície: chatResponseTimeout.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent ha tardat massa a respondre. Torna-ho a provar.'**
  String get chatResponseTimeout;

  /// Text de la interfície: chatEventsUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'Ara mateix no es poden consultar els esdeveniments. Torna-ho a provar d\'aquí a una estona.'**
  String get chatEventsUnavailable;

  /// Text de la interfície: chatSessionMissing.
  ///
  /// In ca, this message translates to:
  /// **'Aquesta conversa ja no existeix. Torna a enviar el missatge per començar-ne una de nova.'**
  String get chatSessionMissing;

  /// Text de la interfície: chatInvalidMessage.
  ///
  /// In ca, this message translates to:
  /// **'El missatge no és vàlid.'**
  String get chatInvalidMessage;

  /// Text de la interfície: chatApiSessionExpired.
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Torna a iniciar sessió.'**
  String get chatApiSessionExpired;

  /// Text de la interfície: chatRouteUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'El servidor no té el servei de xat disponible (ruta no trobada).'**
  String get chatRouteUnavailable;

  /// Text de la interfície: chatRateLimited.
  ///
  /// In ca, this message translates to:
  /// **'Has enviat massa missatges. Espera un minut i torna-ho a provar.'**
  String get chatRateLimited;

  /// Text de la interfície: chatHttpError.
  ///
  /// In ca, this message translates to:
  /// **'Error inesperat de l\'assistent (HTTP {status}).'**
  String chatHttpError(int status);

  /// Text de la interfície: chatMessageTooLong.
  ///
  /// In ca, this message translates to:
  /// **'El missatge és massa llarg (màxim {maximum} caràcters).'**
  String chatMessageTooLong(int maximum);

  /// Text de la interfície: recommendationsTimeout.
  ///
  /// In ca, this message translates to:
  /// **'Les recomanacions estan trigant massa. Torna-ho a provar.'**
  String get recommendationsTimeout;

  /// Text de la interfície: recommendationsConnectionError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les recomanacions. Comprova la connexió.'**
  String get recommendationsConnectionError;

  /// Text de la interfície: recommendationsResponseError.
  ///
  /// In ca, this message translates to:
  /// **'El servidor ha retornat una resposta inesperada.'**
  String get recommendationsResponseError;

  /// Text de la interfície: recommendationsSessionExpired.
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Torna a iniciar sessió.'**
  String get recommendationsSessionExpired;

  /// Text de la interfície: recommendationsUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les recomanacions ara mateix. Torna-ho a provar d\'aquí a una estona.'**
  String get recommendationsUnavailable;

  /// Text de la interfície: favoritesLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els preferits'**
  String get favoritesLoadError;

  /// Text de la interfície: favoritesResponseError.
  ///
  /// In ca, this message translates to:
  /// **'El servidor ha retornat una resposta inesperada'**
  String get favoritesResponseError;

  /// Text de la interfície: favoritesFormatError.
  ///
  /// In ca, this message translates to:
  /// **'La llista de preferits no té el format esperat'**
  String get favoritesFormatError;

  /// Text de la interfície: favoritesAddError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut afegir als preferits'**
  String get favoritesAddError;

  /// Text de la interfície: favoritesEventMissing.
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment ja no existeix'**
  String get favoritesEventMissing;

  /// Text de la interfície: favoritesApiRemoveError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut treure dels preferits'**
  String get favoritesApiRemoveError;

  /// Text de la interfície: favoritesApiAlertsError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut actualitzar les alertes'**
  String get favoritesApiAlertsError;

  /// Text de la interfície: favoritesEventNotSaved.
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment ja no és als teus preferits'**
  String get favoritesEventNotSaved;

  /// Text de la interfície: favoritesNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get favoritesNetworkError;

  /// Text de la interfície: favoritesSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per gestionar els preferits'**
  String get favoritesSessionRequired;

  /// Text de la interfície: favoritesControllerLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els preferits'**
  String get favoritesControllerLoadError;

  /// Text de la interfície: profilePhotoSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per canviar la foto de perfil'**
  String get profilePhotoSessionRequired;

  /// Text de la interfície: profilePhotoNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get profilePhotoNetworkError;

  /// Text de la interfície: profilePhotoLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar la foto de perfil'**
  String get profilePhotoLoadError;

  /// Text de la interfície: profilePhotoInvalid.
  ///
  /// In ca, this message translates to:
  /// **'La imatge no és vàlida. Tria una foto JPG o PNG.'**
  String get profilePhotoInvalid;

  /// Text de la interfície: profilePhotoTooLarge.
  ///
  /// In ca, this message translates to:
  /// **'La imatge és massa gran. La mida màxima és de 2 MB.'**
  String get profilePhotoTooLarge;

  /// Text de la interfície: profilePhotoUploadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut pujar la foto'**
  String get profilePhotoUploadError;

  /// Text de la interfície: profilePhotoResponseError.
  ///
  /// In ca, this message translates to:
  /// **'La resposta del servidor no té el format esperat'**
  String get profilePhotoResponseError;

  /// Text de la interfície: publicSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per veure perfils d\'altres usuaris'**
  String get publicSessionRequired;

  /// Text de la interfície: publicApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar el perfil'**
  String get publicApiLoadError;

  /// Text de la interfície: publicProfileFormatError.
  ///
  /// In ca, this message translates to:
  /// **'El perfil rebut no té el format esperat.'**
  String get publicProfileFormatError;

  /// Text de la interfície: publicFollowSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per seguir altres usuaris'**
  String get publicFollowSessionRequired;

  /// Text de la interfície: publicCannotFollowSelf.
  ///
  /// In ca, this message translates to:
  /// **'No et pots seguir a tu mateix'**
  String get publicCannotFollowSelf;

  /// Text de la interfície: publicApiFollowError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut actualitzar el seguiment'**
  String get publicApiFollowError;

  /// Text de la interfície: followListSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per veure les llistes'**
  String get followListSessionRequired;

  /// Text de la interfície: followListApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les llistes'**
  String get followListApiLoadError;

  /// Text de la interfície: followListFormatError.
  ///
  /// In ca, this message translates to:
  /// **'La llista no té el format esperat.'**
  String get followListFormatError;

  /// Text de la interfície: publicOwnProfileLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar el teu perfil'**
  String get publicOwnProfileLoadError;

  /// Text de la interfície: publicApiUserMissing.
  ///
  /// In ca, this message translates to:
  /// **'Aquest usuari no existeix'**
  String get publicApiUserMissing;

  /// Text de la interfície: publicSignInRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió'**
  String get publicSignInRequired;

  /// Text de la interfície: publicNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get publicNetworkError;

  /// Text de la interfície: publicModelFormatError.
  ///
  /// In ca, this message translates to:
  /// **'El perfil rebut no té el format esperat.'**
  String get publicModelFormatError;

  /// Text de la interfície: achievementsSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per veure els teus assoliments'**
  String get achievementsSessionRequired;

  /// Text de la interfície: achievementsNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get achievementsNetworkError;

  /// Text de la interfície: achievementsApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els assoliments'**
  String get achievementsApiLoadError;

  /// Text de la interfície: achievementsResponseError.
  ///
  /// In ca, this message translates to:
  /// **'La resposta del servidor no té el format esperat'**
  String get achievementsResponseError;

  /// Text de la interfície: achievementsModelFormatError.
  ///
  /// In ca, this message translates to:
  /// **'L\'assoliment rebut no té el format esperat.'**
  String get achievementsModelFormatError;

  /// Text de la interfície: activityNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get activityNetworkError;

  /// Text de la interfície: activityResponseError.
  ///
  /// In ca, this message translates to:
  /// **'La resposta del servidor no té el format esperat'**
  String get activityResponseError;

  /// Text de la interfície: activitySessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per veure la teva activitat'**
  String get activitySessionRequired;

  /// Text de la interfície: activityApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'activitat'**
  String get activityApiLoadError;

  /// Text de la interfície: attendedSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per veure el teu historial'**
  String get attendedSessionRequired;

  /// Text de la interfície: attendedApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'historial'**
  String get attendedApiLoadError;

  /// Text de la interfície: passwordResetRateLimited.
  ///
  /// In ca, this message translates to:
  /// **'Massa intents. Espera uns minuts i torna-ho a provar.'**
  String get passwordResetRateLimited;

  /// Text de la interfície: passwordResetUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'La recuperació de contrasenya no està disponible ara mateix. Torna-ho a provar més tard.'**
  String get passwordResetUnavailable;

  /// Text de la interfície: passwordResetReviewEmail.
  ///
  /// In ca, this message translates to:
  /// **'Revisa el correu electrònic i torna-ho a provar.'**
  String get passwordResetReviewEmail;

  /// Text de la interfície: passwordResetApiSendError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut enviar el correu. Torna-ho a provar.'**
  String get passwordResetApiSendError;

  /// Text de la interfície: passwordResetInvalidCode.
  ///
  /// In ca, this message translates to:
  /// **'El codi no és vàlid o ha caducat. Demana\'n un de nou.'**
  String get passwordResetInvalidCode;

  /// Text de la interfície: passwordResetApiChangeError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut canviar la contrasenya. Torna-ho a provar.'**
  String get passwordResetApiChangeError;

  /// Text de la interfície: passwordResetNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get passwordResetNetworkError;

  /// Text de la interfície: profilePhotoFormatInvalid.
  ///
  /// In ca, this message translates to:
  /// **'Format no permès. Tria una imatge JPG, PNG o WebP.'**
  String get profilePhotoFormatInvalid;

  /// Text de la interfície: profilePhotoOriginalTooLarge.
  ///
  /// In ca, this message translates to:
  /// **'La imatge és massa gran. La mida màxima és de 5 MB.'**
  String get profilePhotoOriginalTooLarge;

  /// Text de la interfície: eventUntitled.
  ///
  /// In ca, this message translates to:
  /// **'Sense títol'**
  String get eventUntitled;

  /// Text de la interfície: eventDetailsLine.
  ///
  /// In ca, this message translates to:
  /// **'{date} · {details}'**
  String eventDetailsLine(String date, String details);

  /// Text de la interfície: chatHistoryDateTime.
  ///
  /// In ca, this message translates to:
  /// **'{date} · {time}'**
  String chatHistoryDateTime(String date, String time);

  /// Text de la interfície: profileSocialTab.
  ///
  /// In ca, this message translates to:
  /// **'Social'**
  String get profileSocialTab;

  /// Text de la interfície: socialSearchHint.
  ///
  /// In ca, this message translates to:
  /// **'Cerca usuaris pel nom'**
  String get socialSearchHint;

  /// Text de la interfície: socialSearchClear.
  ///
  /// In ca, this message translates to:
  /// **'Esborra la cerca'**
  String get socialSearchClear;

  /// Text de la interfície: socialSearchIdleTitle.
  ///
  /// In ca, this message translates to:
  /// **'Troba altres usuaris'**
  String get socialSearchIdleTitle;

  /// Text de la interfície: socialSearchIdleBody.
  ///
  /// In ca, this message translates to:
  /// **'Escriu un nom d\'usuari per veure\'n el perfil i seguir-lo.'**
  String get socialSearchIdleBody;

  /// Text de la interfície: socialSearchTooShort.
  ///
  /// In ca, this message translates to:
  /// **'Escriu almenys 2 caràcters'**
  String get socialSearchTooShort;

  /// Text de la interfície: socialSearchNoResults.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha trobat cap usuari'**
  String get socialSearchNoResults;

  /// Text de la interfície: socialSearchNoResultsBody.
  ///
  /// In ca, this message translates to:
  /// **'Prova amb una altra part del nom d\'usuari.'**
  String get socialSearchNoResultsBody;

  /// Text de la interfície: socialSearchSignInTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per cercar usuaris'**
  String get socialSearchSignInTitle;

  /// Text de la interfície: socialSearchLoadMoreError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar més resultats'**
  String get socialSearchLoadMoreError;

  /// Text de la interfície: socialSearchError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut fer la cerca'**
  String get socialSearchError;

  /// Text de la interfície: socialSearchSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per cercar usuaris'**
  String get socialSearchSessionRequired;

  /// Text de la interfície: socialSearchApiError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut fer la cerca. Torna-ho a provar.'**
  String get socialSearchApiError;

  /// Text de la interfície: socialSearchFormatError.
  ///
  /// In ca, this message translates to:
  /// **'La resposta de la cerca no té el format esperat.'**
  String get socialSearchFormatError;

  /// Text de la interfície: followListYou.
  ///
  /// In ca, this message translates to:
  /// **'Tu'**
  String get followListYou;

  /// Text de la interfície: publicFavoritesTitle.
  ///
  /// In ca, this message translates to:
  /// **'Preferits'**
  String get publicFavoritesTitle;

  /// Text de la interfície: publicFavoritesEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no té cap preferit'**
  String get publicFavoritesEmpty;

  /// Text de la interfície: publicFavoritesError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els preferits'**
  String get publicFavoritesError;

  /// Text de la interfície: publicFavoritesApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els preferits'**
  String get publicFavoritesApiLoadError;

  /// Text de la interfície: publicFavoritesFormatError.
  ///
  /// In ca, this message translates to:
  /// **'Els preferits no tenen el format esperat.'**
  String get publicFavoritesFormatError;

  /// Text de la interfície: goingButtonInactive.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniré'**
  String get goingButtonInactive;

  /// Text de la interfície: goingButtonActive.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniràs'**
  String get goingButtonActive;

  /// Text de la interfície: goingLoginDialogTitle.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniràs?'**
  String get goingLoginDialogTitle;

  /// Text de la interfície: goingLoginDialogBody.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per marcar «Hi aniré» i tenir els teus plans a qualsevol dispositiu.'**
  String get goingLoginDialogBody;

  /// Text de la interfície: goingLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per marcar «Hi aniré».'**
  String get goingLoginNotice;

  /// Text de la interfície: goingUpdateError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut actualitzar «Hi aniré»'**
  String get goingUpdateError;

  /// Text de la interfície: goingSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per marcar «Hi aniré»'**
  String get goingSessionRequired;

  /// Text de la interfície: goingEventMissing.
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniment sense identificador'**
  String get goingEventMissing;

  /// Text de la interfície: profileGoingTab.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniré'**
  String get profileGoingTab;

  /// Text de la interfície: goingListLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure els teus plans.'**
  String get goingListLoginNotice;

  /// Text de la interfície: goingListLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure els teus plans'**
  String get goingListLoginTitle;

  /// Text de la interfície: goingRemoved.
  ///
  /// In ca, this message translates to:
  /// **'Ja no hi aniràs'**
  String get goingRemoved;

  /// Text de la interfície: goingRemoveTooltip.
  ///
  /// In ca, this message translates to:
  /// **'Ja no hi aniré'**
  String get goingRemoveTooltip;

  /// Text de la interfície: goingRestoreError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut tornar a marcar «Hi aniré»'**
  String get goingRestoreError;

  /// Text de la interfície: goingLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els teus plans'**
  String get goingLoadError;

  /// Text de la interfície: goingNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get goingNetworkError;

  /// Text de la interfície: goingEventNotFound.
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment ja no existeix'**
  String get goingEventNotFound;

  /// Text de la interfície: goingEventEnded.
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment ja ha acabat o s\'ha arxivat'**
  String get goingEventEnded;

  /// Text de la interfície: goingEmptyTitle.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tens cap pla'**
  String get goingEmptyTitle;

  /// Text de la interfície: goingEmptyBody.
  ///
  /// In ca, this message translates to:
  /// **'Toca «Hi aniré» a la fitxa d\'un esdeveniment i el trobaràs aquí per tenir els teus plans a mà.'**
  String get goingEmptyBody;

  /// Text de la interfície: registerTermsRequired.
  ///
  /// In ca, this message translates to:
  /// **'Has d’acceptar els termes d’ús i la política de privacitat per crear el compte.'**
  String get registerTermsRequired;

  /// Text de la interfície: registerTermsPrefix.
  ///
  /// In ca, this message translates to:
  /// **'He llegit i accepto els '**
  String get registerTermsPrefix;

  /// Text de la interfície: registerTermsOfUse.
  ///
  /// In ca, this message translates to:
  /// **'termes d’ús'**
  String get registerTermsOfUse;

  /// Text de la interfície: registerTermsAnd.
  ///
  /// In ca, this message translates to:
  /// **' i la '**
  String get registerTermsAnd;

  /// Text de la interfície: registerPrivacyPolicy.
  ///
  /// In ca, this message translates to:
  /// **'política de privacitat'**
  String get registerPrivacyPolicy;

  /// Text de la interfície: registerTermsSuffix.
  ///
  /// In ca, this message translates to:
  /// **'.'**
  String get registerTermsSuffix;

  /// Registre: GET /auth/terms ha fallat o el backend no té termes configurats.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar els termes d’ús.'**
  String get registerTermsUnavailable;

  /// Registre: el backend ha respost TERMS_VERSION_MISMATCH.
  ///
  /// In ca, this message translates to:
  /// **'Els termes d’ús s’han actualitzat. Revisa’ls i torna’ls a acceptar per crear el compte.'**
  String get registerTermsOutdated;

  /// Registre: no s’ha pogut obrir la pàgina dels termes.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut obrir els termes d’ús.'**
  String get registerTermsOpenError;

  /// Registre: torna a demanar GET /auth/terms.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get registerTermsRetry;

  /// Calendari d’interaccions: calendarTitle.
  ///
  /// In ca, this message translates to:
  /// **'Calendari'**
  String get calendarTitle;

  /// Calendari d’interaccions: calendarLogin.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure el teu calendari'**
  String get calendarLogin;

  /// Calendari d’interaccions: calendarLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut carregar el calendari. Torna-ho a provar.'**
  String get calendarLoadError;

  /// Calendari d’interaccions: calendarEmptyMonth.
  ///
  /// In ca, this message translates to:
  /// **'Aquest mes no tens cap esdeveniment preferit ni cap pla «Hi aniré».'**
  String get calendarEmptyMonth;

  /// Calendari d’interaccions: calendarEmptyDay.
  ///
  /// In ca, this message translates to:
  /// **'No tens esdeveniments per a aquest dia.'**
  String get calendarEmptyDay;

  /// Calendari d’interaccions: calendarEventSource.
  ///
  /// In ca, this message translates to:
  /// **'Preferits i «Hi aniré»'**
  String get calendarEventSource;

  /// Calendari d’interaccions: calendarEventCount.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, =0{Cap esdeveniment} =1{1 esdeveniment} other{{count} esdeveniments}}'**
  String calendarEventCount(int count);

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Fer check-in'**
  String get checkInButton;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Verificant assistència…'**
  String get checkInLoading;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Assistència confirmada!'**
  String get checkInConfirmed;

  /// Avís de medalles desbloquejades després del check-in (#250).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{Has aconseguit una medalla!} other{Has aconseguit {count} medalles!}}'**
  String achievementUnlockedTitle(int count);

  /// Avís de medalles desbloquejades després del check-in (#250).
  ///
  /// In ca, this message translates to:
  /// **'Veure assoliments'**
  String get achievementUnlockedView;

  /// Avís de medalles desbloquejades després del check-in (#250).
  ///
  /// In ca, this message translates to:
  /// **'Tancar'**
  String get achievementUnlockedClose;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'La teva assistència ja estava confirmada.'**
  String get checkInAlreadyConfirmed;

  /// Check-in de l’esdeveniment (#246 / #247). Xifres de les constants de l’app (#414).
  ///
  /// In ca, this message translates to:
  /// **'Ets massa lluny. Apropa’t a menys de {meters} m de l’esdeveniment i torna-ho a provar.'**
  String checkInTooFar(int meters);

  /// Check-in de l’esdeveniment (#246 / #247). Xifres de les constants de l’app (#414).
  ///
  /// In ca, this message translates to:
  /// **'El check-in només està disponible durant l’esdeveniment, amb {minutes} minuts de marge abans i després.'**
  String checkInOutsideTimeWindow(int minutes);

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'La ubicació no és prou precisa. Busca un lloc amb millor senyal GPS i torna-ho a provar.'**
  String get checkInLowAccuracy;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment no té ubicació i no s’hi pot fer check-in.'**
  String get checkInNoLocation;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Les dades del check-in no són vàlides. Torna-ho a provar.'**
  String get checkInInvalidRequest;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per confirmar la teva assistència.'**
  String get checkInSessionRequired;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha trobat l’esdeveniment. Torna a obrir-ne la fitxa.'**
  String get checkInNotFound;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut connectar per confirmar l’assistència. Torna-ho a provar.'**
  String get checkInNetworkError;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut interpretar la resposta del check-in. Torna-ho a provar.'**
  String get checkInResponseError;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut confirmar l’assistència. Torna-ho a provar.'**
  String get checkInError;

  /// Check-in de l’esdeveniment (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Cal la ubicació del dispositiu per fer check-in. Permet l’accés a la ubicació als ajustos del dispositiu i torna-ho a provar. Només s’enviarà al servidor quan confirmis l’assistència.'**
  String get checkInLocationRequired;

  /// Xat de l’esdeveniment (H.U #63–#65): errors del repositori (#259).
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per entrar al xat de l’esdeveniment.'**
  String get eventChatSessionRequired;

  /// Xat de l’esdeveniment (H.U #63–#65): errors del repositori (#259).
  ///
  /// In ca, this message translates to:
  /// **'Només qui ha marcat «Hi aniré» o hi ha fet check-in pot entrar al xat.'**
  String get eventChatNotMember;

  /// Xat de l’esdeveniment (H.U #63–#65): errors del repositori (#259).
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment o missatge ja no existeix.'**
  String get eventChatNotFound;

  /// Xat de l’esdeveniment (H.U #63–#65): errors del repositori (#259).
  ///
  /// In ca, this message translates to:
  /// **'El missatge ha de tenir entre 1 i 1.000 caràcters.'**
  String get eventChatInvalidText;

  /// Xat de l’esdeveniment (H.U #63–#65): errors del repositori (#259).
  ///
  /// In ca, this message translates to:
  /// **'Has enviat massa missatges seguits. Espera un moment i torna-ho a provar.'**
  String get eventChatRateLimited;

  /// Xat de l’esdeveniment (H.U #63–#65): errors del repositori (#259).
  ///
  /// In ca, this message translates to:
  /// **'Només pots esborrar els teus missatges.'**
  String get eventChatNotOwner;

  /// Xat de l’esdeveniment (H.U #63–#65): errors del repositori (#259).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut connectar amb el xat. Comprova la connexió i torna-ho a provar.'**
  String get eventChatNetworkError;

  /// Xat de l’esdeveniment (H.U #63–#65): errors del repositori (#259).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut llegir la resposta del xat. Torna-ho a provar.'**
  String get eventChatResponseError;

  /// Xat de l’esdeveniment (H.U #63–#65): errors del repositori (#259).
  ///
  /// In ca, this message translates to:
  /// **'Hi ha hagut un error al xat. Torna-ho a provar.'**
  String get eventChatError;

  /// Xat de l’esdeveniment: pantalla de la sala (#255).
  ///
  /// In ca, this message translates to:
  /// **'Xat de l’esdeveniment'**
  String get eventChatTitle;

  /// Xat de l’esdeveniment: pantalla de la sala (#255).
  ///
  /// In ca, this message translates to:
  /// **'Participants: {count}'**
  String eventChatMembers(int count);

  /// Xat de l’esdeveniment: pantalla de la sala (#255).
  ///
  /// In ca, this message translates to:
  /// **'Encara no hi ha missatges'**
  String get eventChatEmptyTitle;

  /// Xat de l’esdeveniment: pantalla de la sala (#255).
  ///
  /// In ca, this message translates to:
  /// **'Saluda i coordina’t amb la resta d’assistents abans de l’acte.'**
  String get eventChatEmptyBody;

  /// Xat de l’esdeveniment: botó «Xat» de la fitxa (#254).
  ///
  /// In ca, this message translates to:
  /// **'Xat'**
  String get eventChatButton;

  /// Xat de l’esdeveniment: botó «Xat» de la fitxa (#254).
  ///
  /// In ca, this message translates to:
  /// **'Vols entrar al xat?'**
  String get eventChatLoginTitle;

  /// Xat de l’esdeveniment: botó «Xat» de la fitxa (#254).
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per parlar amb la resta d’assistents de l’esdeveniment.'**
  String get eventChatLoginBody;

  /// Xat de l’esdeveniment: botó «Xat» de la fitxa (#254).
  ///
  /// In ca, this message translates to:
  /// **'Xat només per a assistents'**
  String get eventChatMembersOnlyTitle;

  /// Xat de l’esdeveniment: botó «Xat» de la fitxa (#254).
  ///
  /// In ca, this message translates to:
  /// **'Marca «Hi aniré» per entrar al xat i coordinar-te amb la resta d’assistents.'**
  String get eventChatMembersOnlyBody;

  /// Xat de l’esdeveniment: botó «Xat» de la fitxa (#254).
  ///
  /// In ca, this message translates to:
  /// **'D’acord'**
  String get eventChatOk;

  /// Xat de l’esdeveniment: llista de missatges (#261).
  ///
  /// In ca, this message translates to:
  /// **'Usuari eliminat'**
  String get eventChatDeletedUser;

  /// Xat de l’esdeveniment: llista de missatges (#261).
  ///
  /// In ca, this message translates to:
  /// **'Avui'**
  String get eventChatToday;

  /// Xat de l’esdeveniment: llista de missatges (#261).
  ///
  /// In ca, this message translates to:
  /// **'Ahir'**
  String get eventChatYesterday;

  /// Xat de l’esdeveniment: llista de missatges (#261).
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get eventChatRetry;

  /// Xat de l’esdeveniment: llista de missatges (#261).
  ///
  /// In ca, this message translates to:
  /// **'Enviat a les {time}'**
  String eventChatSentAt(String time);

  /// Xat de l’esdeveniment: enviament de missatges (#260).
  ///
  /// In ca, this message translates to:
  /// **'Escriu un missatge…'**
  String get eventChatInputHint;

  /// Xat de l’esdeveniment: enviament de missatges (#260).
  ///
  /// In ca, this message translates to:
  /// **'Enviar'**
  String get eventChatSend;

  /// Xat de l’esdeveniment: enviament de missatges (#260).
  ///
  /// In ca, this message translates to:
  /// **'Enviant…'**
  String get eventChatSending;

  /// Xat de l’esdeveniment: enviament de missatges (#260).
  ///
  /// In ca, this message translates to:
  /// **'No enviat · Tornar a provar'**
  String get eventChatNotSent;

  /// Xat de l’esdeveniment: GIFs de KLIPY.
  ///
  /// In ca, this message translates to:
  /// **'Enviar un GIF'**
  String get eventChatGifButton;

  /// Xat de l’esdeveniment: GIFs de KLIPY.
  ///
  /// In ca, this message translates to:
  /// **'Cerca a KLIPY'**
  String get eventChatGifSearchHint;

  /// Xat de l’esdeveniment: GIFs de KLIPY.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar els GIFs.'**
  String get eventChatGifError;

  /// Xat de l’esdeveniment: GIFs de KLIPY.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha trobat cap GIF.'**
  String get eventChatGifEmpty;

  /// Xat de l’esdeveniment: GIFs de KLIPY.
  ///
  /// In ca, this message translates to:
  /// **'Amb la tecnologia de KLIPY'**
  String get eventChatGifAttribution;

  /// Xat de l’esdeveniment: GIFs de KLIPY.
  ///
  /// In ca, this message translates to:
  /// **'GIF'**
  String get eventChatGifLabel;

  /// Xat de l’esdeveniment: GIFs de KLIPY.
  ///
  /// In ca, this message translates to:
  /// **'GIF no disponible'**
  String get eventChatGifUnavailable;

  /// Xat de l’esdeveniment: enviament de missatges (#260).
  ///
  /// In ca, this message translates to:
  /// **'{current}/{maximum}'**
  String eventChatCharacterCount(int current, int maximum);

  /// Xat de l’esdeveniment: reconnexió (#265).
  ///
  /// In ca, this message translates to:
  /// **'S’ha perdut la connexió. Reconnectant…'**
  String get eventChatReconnecting;

  /// Xat de l’esdeveniment: reconnexió (#265).
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Torna a iniciar sessió per continuar xatejant.'**
  String get eventChatSessionExpired;

  /// Xat de l’esdeveniment: missatge esborrat (#269).
  ///
  /// In ca, this message translates to:
  /// **'Missatge retirat per l’autor'**
  String get eventChatMessageRemoved;

  /// Xat de l’esdeveniment: esborrar un missatge propi (#268).
  ///
  /// In ca, this message translates to:
  /// **'Esborrar el missatge'**
  String get eventChatDeleteAction;

  /// Xat de l’esdeveniment: esborrar un missatge propi (#268).
  ///
  /// In ca, this message translates to:
  /// **'Vols esborrar el missatge?'**
  String get eventChatDeleteTitle;

  /// Xat de l’esdeveniment: esborrar un missatge propi (#268).
  ///
  /// In ca, this message translates to:
  /// **'Tothom veurà «Missatge retirat per l’autor» al seu lloc. No es pot desfer.'**
  String get eventChatDeleteBody;

  /// Xat de l’esdeveniment: esborrar un missatge propi (#268).
  ///
  /// In ca, this message translates to:
  /// **'Esborrar'**
  String get eventChatDeleteConfirm;

  /// Xat de l’esdeveniment: esborrar un missatge propi (#268).
  ///
  /// In ca, this message translates to:
  /// **'Cancel·lar'**
  String get eventChatCancel;

  /// Xat de l’esdeveniment: esborrar un missatge propi (#268).
  ///
  /// In ca, this message translates to:
  /// **'opcions del missatge'**
  String get eventChatMessageOptions;

  /// Diàleg d'avisos de moderació pendents en obrir l'app (#327): títol.
  ///
  /// In ca, this message translates to:
  /// **'Avís de l\'equip de Caliu'**
  String get pendingWarningTitle;

  /// Diàleg d'avisos (#327): posició quan n'hi ha més d'un.
  ///
  /// In ca, this message translates to:
  /// **'{position} de {total}'**
  String pendingWarningCounter(int position, int total);

  /// Diàleg d'avisos (#327): data de l'avís.
  ///
  /// In ca, this message translates to:
  /// **'Enviat el {date}'**
  String pendingWarningSentOn(String date);

  /// Diàleg d'avisos (#327): botó que el marca com a llegit.
  ///
  /// In ca, this message translates to:
  /// **'Entesos'**
  String get pendingWarningAccept;

  /// Etiqueta del camp d'identitat del login.
  ///
  /// In ca, this message translates to:
  /// **'Nom d’usuari o correu'**
  String get loginIdentifier;

  /// Validació del camp buit al login.
  ///
  /// In ca, this message translates to:
  /// **'El nom d’usuari o correu és obligatori.'**
  String get authIdentifierRequired;

  /// Error del login per als estats HTTP 400 i 401.
  ///
  /// In ca, this message translates to:
  /// **'Credencials incorrectes'**
  String get authIncorrectCredentials;

  /// Panell d'administració (H.U #237): títol i botó del perfil per obrir-lo.
  ///
  /// In ca, this message translates to:
  /// **'Panell d\'administració'**
  String get adminPanelTitle;

  /// Panell d'administració: secció de resum del sistema.
  ///
  /// In ca, this message translates to:
  /// **'Resum'**
  String get adminSectionSummary;

  /// Panell d'administració: secció d'usuaris.
  ///
  /// In ca, this message translates to:
  /// **'Usuaris'**
  String get adminSectionUsers;

  /// Panell d'administració: secció de l'historial de moderació.
  ///
  /// In ca, this message translates to:
  /// **'Historial'**
  String get adminSectionHistory;

  /// Panell d'administració sense sessió: títol.
  ///
  /// In ca, this message translates to:
  /// **'Accés d\'administració'**
  String get adminSignInTitle;

  /// Panell d'administració sense sessió: explicació.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió amb un compte d\'administrador per gestionar Caliu.'**
  String get adminSignInMessage;

  /// Panell d'administració sense sessió: botó per iniciar-la.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get adminSignInAction;

  /// Panell d'administració amb un compte sense rol d'administrador: títol.
  ///
  /// In ca, this message translates to:
  /// **'Accés restringit'**
  String get adminForbiddenTitle;

  /// Panell d'administració amb un compte sense rol d'administrador: explicació.
  ///
  /// In ca, this message translates to:
  /// **'Aquest compte no té permisos d\'administrador.'**
  String get adminForbiddenMessage;

  /// Panell d'administració: tancar la sessió i entrar amb un altre compte.
  ///
  /// In ca, this message translates to:
  /// **'Canvia de compte'**
  String get adminSwitchAccount;

  /// Panell d'administració: tornar a la pantalla anterior.
  ///
  /// In ca, this message translates to:
  /// **'Torna'**
  String get adminBack;

  /// Panell d'administració web: tancar la sessió.
  ///
  /// In ca, this message translates to:
  /// **'Tanca la sessió'**
  String get adminSignOut;

  /// Panell d'administració: error en comprovar l'accés.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut comprovar l\'accés. Torna-ho a provar.'**
  String get adminAccessCheckError;

  /// Panell d'administració: tornar a provar una càrrega fallida.
  ///
  /// In ca, this message translates to:
  /// **'Torna-ho a provar'**
  String get adminRetry;

  /// Panell d'administració: compte amb què s'ha entrat.
  ///
  /// In ca, this message translates to:
  /// **'Sessió de {username}'**
  String adminSignedInAs(String username);

  /// Panell d'administració, usuaris: pista del camp de cerca.
  ///
  /// In ca, this message translates to:
  /// **'Cerca per nom d\'usuari o correu'**
  String get adminUsersSearchHint;

  /// Panell d'administració, usuaris: filtre sense estat.
  ///
  /// In ca, this message translates to:
  /// **'Tots'**
  String get adminUsersFilterAll;

  /// Panell d'administració, usuaris: filtre de comptes actius.
  ///
  /// In ca, this message translates to:
  /// **'Actius'**
  String get adminUsersFilterActive;

  /// Panell d'administració, usuaris: filtre de comptes bloquejats.
  ///
  /// In ca, this message translates to:
  /// **'Bloquejats'**
  String get adminUsersFilterBlocked;

  /// Panell d'administració, usuaris: nombre de resultats.
  ///
  /// In ca, this message translates to:
  /// **'Resultats: {count}'**
  String adminUsersTotal(int count);

  /// Panell d'administració, usuaris: cap resultat.
  ///
  /// In ca, this message translates to:
  /// **'Cap usuari coincideix amb la cerca.'**
  String get adminUsersEmpty;

  /// Panell d'administració, usuaris: error de càrrega.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els usuaris.'**
  String get adminUsersLoadError;

  /// Panell d'administració: carregar la pàgina següent d'un llistat.
  ///
  /// In ca, this message translates to:
  /// **'Carrega\'n més'**
  String get adminLoadMore;

  /// Panell d'administració: estat d'un compte actiu.
  ///
  /// In ca, this message translates to:
  /// **'Actiu'**
  String get adminUserStatusActive;

  /// Panell d'administració: estat d'un compte bloquejat.
  ///
  /// In ca, this message translates to:
  /// **'Bloquejat'**
  String get adminUserStatusBlocked;

  /// Panell d'administració: etiqueta d'un compte d'administrador.
  ///
  /// In ca, this message translates to:
  /// **'Administrador'**
  String get adminUserRoleAdmin;

  /// Panell d'administració: compte sense nom d'usuari.
  ///
  /// In ca, this message translates to:
  /// **'Sense nom d\'usuari'**
  String get adminUserUnnamed;

  /// Panell d'administració: motiu del bloqueig d'un compte.
  ///
  /// In ca, this message translates to:
  /// **'Motiu: {reason}'**
  String adminUserBlockedReason(String reason);

  /// Panell d'administració: menú d'accions d'un usuari.
  ///
  /// In ca, this message translates to:
  /// **'Accions'**
  String get adminUserActions;

  /// Panell d'administració: enviar un avís a un usuari.
  ///
  /// In ca, this message translates to:
  /// **'Envia un avís'**
  String get adminActionWarn;

  /// Panell d'administració: bloquejar un usuari.
  ///
  /// In ca, this message translates to:
  /// **'Bloqueja'**
  String get adminActionBlock;

  /// Panell d'administració: desbloquejar un usuari.
  ///
  /// In ca, this message translates to:
  /// **'Desbloqueja'**
  String get adminActionUnblock;

  /// Confirmació de bloqueig: títol amb el nom de l'usuari.
  ///
  /// In ca, this message translates to:
  /// **'Vols bloquejar {user}?'**
  String adminBlockTitle(String user);

  /// Confirmació de bloqueig: conseqüències.
  ///
  /// In ca, this message translates to:
  /// **'No podrà iniciar sessió i es tancaran totes les seves sessions. El podràs desbloquejar més endavant.'**
  String get adminBlockMessage;

  /// Desbloqueig: títol amb el nom de l'usuari.
  ///
  /// In ca, this message translates to:
  /// **'Vols desbloquejar {user}?'**
  String adminUnblockTitle(String user);

  /// Desbloqueig: explicació.
  ///
  /// In ca, this message translates to:
  /// **'Podrà tornar a iniciar sessió.'**
  String get adminUnblockMessage;

  /// Enviar un avís: títol amb el nom de l'usuari.
  ///
  /// In ca, this message translates to:
  /// **'Avís per a {user}'**
  String adminWarnTitle(String user);

  /// Enviar un avís: explicació.
  ///
  /// In ca, this message translates to:
  /// **'L\'usuari el veurà la propera vegada que obri l\'app.'**
  String get adminWarnMessage;

  /// Bloqueig o desbloqueig: camp del motiu (obligatori).
  ///
  /// In ca, this message translates to:
  /// **'Motiu'**
  String get adminReasonLabel;

  /// Enviar un avís: camp del text.
  ///
  /// In ca, this message translates to:
  /// **'Text de l\'avís'**
  String get adminWarningTextLabel;

  /// Panell d'administració: camp obligatori buit.
  ///
  /// In ca, this message translates to:
  /// **'Aquest camp és obligatori.'**
  String get adminFieldRequired;

  /// Panell d'administració: cancel·lar una acció.
  ///
  /// In ca, this message translates to:
  /// **'Cancel·la'**
  String get adminCancel;

  /// Enviar un avís: botó de confirmació.
  ///
  /// In ca, this message translates to:
  /// **'Envia'**
  String get adminSend;

  /// Bloqueig fet.
  ///
  /// In ca, this message translates to:
  /// **'S\'ha bloquejat {user}.'**
  String adminBlockedDone(String user);

  /// Desbloqueig fet.
  ///
  /// In ca, this message translates to:
  /// **'S\'ha desbloquejat {user}.'**
  String adminUnblockedDone(String user);

  /// Avís enviat.
  ///
  /// In ca, this message translates to:
  /// **'S\'ha enviat l\'avís a {user}.'**
  String adminWarningSent(String user);

  /// Panell d'administració: error genèric d'una acció.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut completar l\'acció. Torna-ho a provar.'**
  String get adminActionError;

  /// Bloqueig: el compte ja estava bloquejat (409).
  ///
  /// In ca, this message translates to:
  /// **'Aquest usuari ja estava bloquejat.'**
  String get adminAlreadyBlocked;

  /// Desbloqueig: el compte no estava bloquejat (409).
  ///
  /// In ca, this message translates to:
  /// **'Aquest usuari ja no estava bloquejat.'**
  String get adminNotBlocked;

  /// Bloqueig: no es pot bloquejar un administrador (409).
  ///
  /// In ca, this message translates to:
  /// **'No es pot bloquejar un administrador.'**
  String get adminCannotBlockAdmin;

  /// Panell d'administració: l'usuari ja no existeix (404).
  ///
  /// In ca, this message translates to:
  /// **'Aquest usuari ja no existeix.'**
  String get adminUserNotFound;

  /// Historial de moderació: filtre sense tipus.
  ///
  /// In ca, this message translates to:
  /// **'Totes'**
  String get adminHistoryFilterAll;

  /// Historial de moderació: filtre de bloquejos.
  ///
  /// In ca, this message translates to:
  /// **'Bloquejos'**
  String get adminHistoryFilterBlock;

  /// Historial de moderació: filtre de desbloquejos.
  ///
  /// In ca, this message translates to:
  /// **'Desbloquejos'**
  String get adminHistoryFilterUnblock;

  /// Historial de moderació: filtre d'avisos.
  ///
  /// In ca, this message translates to:
  /// **'Avisos'**
  String get adminHistoryFilterWarning;

  /// Historial de moderació: un administrador ha bloquejat un usuari.
  ///
  /// In ca, this message translates to:
  /// **'{admin} ha bloquejat {user}'**
  String adminHistoryBlock(String admin, String user);

  /// Historial de moderació: un administrador ha desbloquejat un usuari.
  ///
  /// In ca, this message translates to:
  /// **'{admin} ha desbloquejat {user}'**
  String adminHistoryUnblock(String admin, String user);

  /// Historial de moderació: un administrador ha enviat un avís.
  ///
  /// In ca, this message translates to:
  /// **'{admin} ha enviat un avís a {user}'**
  String adminHistoryWarning(String admin, String user);

  /// Historial de moderació: compte que ja no existeix.
  ///
  /// In ca, this message translates to:
  /// **'un compte eliminat'**
  String get adminHistoryDeletedUser;

  /// Historial de moderació: data i hora d'una acció.
  ///
  /// In ca, this message translates to:
  /// **'{date} a les {time}'**
  String adminHistoryDate(String date, String time);

  /// Historial de moderació: cap acció.
  ///
  /// In ca, this message translates to:
  /// **'No hi ha cap acció de moderació.'**
  String get adminHistoryEmpty;

  /// Historial de moderació: error de càrrega.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'historial.'**
  String get adminHistoryLoadError;

  /// Llistat d'usuaris: obrir l'historial de moderació d'un usuari.
  ///
  /// In ca, this message translates to:
  /// **'Historial de moderació'**
  String get adminActionHistory;

  /// Fitxa d'un usuari: títol amb el seu nom.
  ///
  /// In ca, this message translates to:
  /// **'Historial de {user}'**
  String adminUserHistoryTitle(String user);

  /// Resum del panell: títol.
  ///
  /// In ca, this message translates to:
  /// **'Estat del sistema'**
  String get adminSummaryTitle;

  /// Resum del panell: tornar a carregar les dades.
  ///
  /// In ca, this message translates to:
  /// **'Actualitza'**
  String get adminSummaryRefresh;

  /// Resum del panell: error de càrrega.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les dades del sistema.'**
  String get adminSummaryLoadError;

  /// Resum del panell: hora de les dades.
  ///
  /// In ca, this message translates to:
  /// **'Dades de les {time}'**
  String adminSummaryGeneratedAt(String time);

  /// Resum del panell: nombre total d'usuaris.
  ///
  /// In ca, this message translates to:
  /// **'Usuaris registrats'**
  String get adminStatUsers;

  /// Resum del panell: administradors i comptes bloquejats.
  ///
  /// In ca, this message translates to:
  /// **'{admins} administradors · {blocked} bloquejats'**
  String adminStatUsersDetail(String admins, String blocked);

  /// Resum del panell: esdeveniments al catàleg (no arxivats).
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniments al catàleg'**
  String get adminStatEvents;

  /// Resum del panell: esdeveniments arxivats.
  ///
  /// In ca, this message translates to:
  /// **'{archived} arxivats'**
  String adminStatEventsDetail(String archived);

  /// Resum del panell: última sincronització de l'Agenda Cultural.
  ///
  /// In ca, this message translates to:
  /// **'Última sincronització de l\'Agenda Cultural'**
  String get adminSyncTitle;

  /// Resum del panell: la sincronització no s'ha executat mai.
  ///
  /// In ca, this message translates to:
  /// **'Encara no s\'ha fet cap sincronització.'**
  String get adminSyncNever;

  /// Resultat de la sincronització: correcta.
  ///
  /// In ca, this message translates to:
  /// **'Correcta'**
  String get adminSyncSuccess;

  /// Resultat de la sincronització: ha fallat i es tornarà a provar.
  ///
  /// In ca, this message translates to:
  /// **'Pendent de reintent'**
  String get adminSyncRetryScheduled;

  /// Resultat de la sincronització: ha fallat.
  ///
  /// In ca, this message translates to:
  /// **'Ha fallat'**
  String get adminSyncFailed;

  /// Resultat de la sincronització: estat desconegut.
  ///
  /// In ca, this message translates to:
  /// **'Estat desconegut'**
  String get adminSyncUnknown;

  /// Sincronització: quan es tornarà a provar.
  ///
  /// In ca, this message translates to:
  /// **'Proper intent: {date}'**
  String adminSyncNextRetry(String date);

  /// Sincronització: comptadors de l'última execució.
  ///
  /// In ca, this message translates to:
  /// **'{read} llegits · {inserted} nous · {updated} actualitzats · {errors} errors'**
  String adminSyncCounts(
    String read,
    String inserted,
    String updated,
    String errors,
  );

  /// Placeholder del cercador de la capçalera d'Inici
  ///
  /// In ca, this message translates to:
  /// **'Cerca esdeveniments, llocs'**
  String get homeSearchHint;

  /// Tooltip del botó de perfil de la capçalera d'Inici
  ///
  /// In ca, this message translates to:
  /// **'Obrir el perfil'**
  String get homeOpenProfile;

  /// Tooltip per esborrar el cercador de la capçalera d'Inici
  ///
  /// In ca, this message translates to:
  /// **'Esborrar la cerca'**
  String get homeClearSearch;

  /// Etiqueta dels esdeveniments que ja han acabat (preferits, activitat, historial i fitxa).
  ///
  /// In ca, this message translates to:
  /// **'Finalitzat'**
  String get eventFinished;

  /// Avís de la fitxa d'un esdeveniment que ja ha acabat.
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment ja ha acabat.'**
  String get eventFinishedNotice;

  /// Accés amb Google (H.U #233, #316/#317): títol de la pantalla del primer accés.
  ///
  /// In ca, this message translates to:
  /// **'Tria el teu nom d\'usuari'**
  String get googleUsernameTitle;

  /// Accés amb Google (H.U #233, #316/#317): text de la pantalla del primer accés.
  ///
  /// In ca, this message translates to:
  /// **'És el primer cop que entres amb Google. Tria el nom amb què et veuran els altres usuaris i accepta els termes.'**
  String get googleUsernameIntro;

  /// Accés amb Google (H.U #233, #316/#317): botó que crea el compte.
  ///
  /// In ca, this message translates to:
  /// **'Crea el compte'**
  String get googleUsernameSubmit;

  /// Accés amb Google (H.U #233, #316/#317): títol del diàleg per vincular un compte existent.
  ///
  /// In ca, this message translates to:
  /// **'Ja tens un compte amb aquest correu'**
  String get googleLinkTitle;

  /// Accés amb Google (H.U #233, #316/#317): text del diàleg per vincular.
  ///
  /// In ca, this message translates to:
  /// **'Escriu la contrasenya del teu compte de Caliu per vincular-hi Google. Després podràs entrar de les dues maneres.'**
  String get googleLinkBody;

  /// Accés amb Google (H.U #233, #316/#317): botó del diàleg per vincular.
  ///
  /// In ca, this message translates to:
  /// **'Vincula'**
  String get googleLinkSubmit;

  /// Accés amb Google (H.U #233, #316/#317): error de Google en triar el compte.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut iniciar sessió amb Google. Torna-ho a provar.'**
  String get googleSignInFailed;

  /// Accés amb Google (H.U #233, #316/#317): el backend no accepta el token (401).
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut confirmar el compte de Google. Torna-ho a provar.'**
  String get googleTokenRejected;

  /// Accés amb Google (H.U #233, #316/#317): el backend no té Google configurat (503).
  ///
  /// In ca, this message translates to:
  /// **'L\'accés amb Google no està disponible ara mateix.'**
  String get googleUnavailable;

  /// Accés amb Google (H.U #233, #316/#317): contrasenya incorrecta en vincular (403).
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya no és correcta.'**
  String get googleLinkWrongPassword;

  /// Accés amb Google (H.U #233, #316/#317): primer accés: cal triar el nom d'usuari (409).
  ///
  /// In ca, this message translates to:
  /// **'Tria un nom d\'usuari per crear el compte.'**
  String get googleRegistrationRequired;

  /// Inici de sessió (amb contrasenya o amb Google) d'un compte bloquejat per un administrador (H.U #235, tasca #325).
  ///
  /// In ca, this message translates to:
  /// **'El teu compte està bloquejat. Si creus que és un error, posa\'t en contacte amb l\'equip de Caliu.'**
  String get authAccountBlocked;

  /// Botó d'entrar amb Google a la pantalla de login (H.U #233, tasca #315).
  ///
  /// In ca, this message translates to:
  /// **'Continua amb Google'**
  String get googleContinue;

  /// Separador entre el login amb contrasenya i el de Google (tasca #315).
  ///
  /// In ca, this message translates to:
  /// **'o'**
  String get loginOr;

  /// Text de la interfície: mobilityTitle.
  ///
  /// In ca, this message translates to:
  /// **'COM ARRIBAR-HI'**
  String get mobilityTitle;

  /// Text de la interfície: mobilityShow.
  ///
  /// In ca, this message translates to:
  /// **'Veure mobilitat'**
  String get mobilityShow;

  /// Text de la interfície: mobilityScreenTitle.
  ///
  /// In ca, this message translates to:
  /// **'Mobilitat sostenible'**
  String get mobilityScreenTitle;

  /// Text de la interfície: mobilityRoute.
  ///
  /// In ca, this message translates to:
  /// **'Ruta'**
  String get mobilityRoute;

  /// Text de la interfície: mobilitySource.
  ///
  /// In ca, this message translates to:
  /// **'Dades de mobilitat de WayGo'**
  String get mobilitySource;

  /// Fitxa: explica que la mobilitat només és disponible a Barcelona.
  ///
  /// In ca, this message translates to:
  /// **'Les opcions de mobilitat sostenible (Bicing, AMBici i punts de recàrrega) de moment només estan disponibles per als esdeveniments de Barcelona.'**
  String get mobilityOutOfArea;

  /// Text de la interfície: mobilityBikeStation.
  ///
  /// In ca, this message translates to:
  /// **'Estació de bici'**
  String get mobilityBikeStation;

  /// Text de la interfície: mobilityChargingPoint.
  ///
  /// In ca, this message translates to:
  /// **'Punt de recàrrega'**
  String get mobilityChargingPoint;

  /// Text de la interfície: mobilityBikeStationsWithin.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 estació de bici a menys de {meters} m} other{{count} estacions de bici a menys de {meters} m}}'**
  String mobilityBikeStationsWithin(int count, int meters);

  /// Text de la interfície: mobilityFreeSlots.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, =0{Cap ancoratge lliure} one{1 ancoratge lliure} other{{count} ancoratges lliures}}'**
  String mobilityFreeSlots(int count);

  /// Text de la interfície: mobilityChargingPointsWithin.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 punt de recàrrega a menys de {meters} m} other{{count} punts de recàrrega a menys de {meters} m}}'**
  String mobilityChargingPointsWithin(int count, int meters);

  /// Text de la interfície: mobilityNearbyPoints.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 punt de mobilitat sostenible a la zona} other{{count} punts de mobilitat sostenible a la zona}}'**
  String mobilityNearbyPoints(int count);

  /// Text de la interfície: mobilityDistance.
  ///
  /// In ca, this message translates to:
  /// **'a {meters} m'**
  String mobilityDistance(int meters);

  /// Text de la interfície: mobilityBikeDetails.
  ///
  /// In ca, this message translates to:
  /// **'{electric} elèctriques · {mechanical} mecàniques · {slots} ancoratges'**
  String mobilityBikeDetails(int electric, int mechanical, int slots);

  /// Text de la interfície: mobilityChargerDetails.
  ///
  /// In ca, this message translates to:
  /// **'{available} de {total} connectors lliures'**
  String mobilityChargerDetails(int available, int total);

  /// Accés amb Google (H.U #233, tasca #317): avís quan l'usuari cancel·la el flux.
  ///
  /// In ca, this message translates to:
  /// **'Has cancel·lat l\'accés amb Google. Pots tornar-ho a provar quan vulguis.'**
  String get googleSignInCancelled;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Selecciona'**
  String get favoritesSelect;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, =0{Cap seleccionat} one{1 seleccionat} other{{count} seleccionats}}'**
  String favoritesSelectedCount(int count);

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Selecciona-ho tot'**
  String get favoritesSelectAll;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Cancel·la la selecció'**
  String get favoritesCancelSelection;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Comparteix'**
  String get favoritesShareSelected;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Pots compartir fins a {max} esdeveniments en un enllaç.'**
  String favoritesSelectionLimit(int max);

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Creant l’enllaç…'**
  String get shareLinkCreating;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{Mira aquest esdeveniment a Caliu: {url}} other{Mira aquests {count} esdeveniments a Caliu: {url}}}'**
  String shareLinkText(int count, String url);

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 esdeveniment ja no existeix i no s’ha inclòs a l’enllaç.} other{{count} esdeveniments ja no existeixen i no s’han inclòs a l’enllaç.}}'**
  String shareLinkDropped(int count);

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Comparteix els teus plans'**
  String get shareLinkLoginTitle;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per crear un enllaç amb els esdeveniments que triïs.'**
  String get shareLinkLoginBody;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Torna a iniciar sessió per compartir.'**
  String get shareLinkSessionExpired;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut crear l’enllaç amb aquesta selecció. Revisa-la i torna-ho a provar.'**
  String get shareLinkInvalidEvents;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Els esdeveniments triats ja no existeixen.'**
  String get shareLinkEventsNotFound;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Has creat massa enllaços en poc temps. Espera un minut i torna-ho a provar.'**
  String get shareLinkRateLimited;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Ara mateix no es pot crear l’enllaç. Torna-ho a provar.'**
  String get shareLinkUnavailable;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut connectar per crear l’enllaç. Revisa la connexió i torna-ho a provar.'**
  String get shareLinkNetworkError;

  /// Selecció múltiple i enllaç compartit (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut crear l’enllaç. Torna-ho a provar.'**
  String get shareLinkError;

  /// Pla compartit obert des d’un enllaç (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Pla compartit'**
  String get sharedPlanTitle;

  /// Pla compartit obert des d’un enllaç (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 esdeveniment} other{{count} esdeveniments}}'**
  String sharedPlanCount(int count);

  /// Pla compartit obert des d’un enllaç (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 esdeveniment ja no existeix.} other{{count} esdeveniments ja no existeixen.}}'**
  String sharedPlanMissing(int count);

  /// Pla compartit obert des d’un enllaç (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Aquest enllaç no existeix'**
  String get sharedPlanNotFound;

  /// Pla compartit obert des d’un enllaç (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Comprova que l’enllaç estigui sencer o demana’n un de nou.'**
  String get sharedPlanNotFoundBody;

  /// Pla compartit obert des d’un enllaç (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Aquest pla ja no està disponible'**
  String get sharedPlanEmpty;

  /// Pla compartit obert des d’un enllaç (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut carregar el pla. Comprova la connexió i torna-ho a provar.'**
  String get sharedPlanError;

  /// Nom de la medalla «first-event» del catàleg d’assoliments.
  ///
  /// In ca, this message translates to:
  /// **'Primeres passes'**
  String get achievementFirstEventTitle;

  /// Regla de la medalla «first-event». target: nombre que cal assolir.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Assisteix al teu primer acte cultural.} other{Assisteix a {target} actes culturals.}}'**
  String achievementFirstEventDescription(int target);

  /// Nom de la medalla «explorer» del catàleg d’assoliments.
  ///
  /// In ca, this message translates to:
  /// **'Explorador cultural'**
  String get achievementExplorerTitle;

  /// Regla de la medalla «explorer». target: nombre que cal assolir.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Assisteix a {target} acte cultural.} other{Assisteix a {target} actes culturals.}}'**
  String achievementExplorerDescription(int target);

  /// Nom de la medalla «museums» del catàleg d’assoliments.
  ///
  /// In ca, this message translates to:
  /// **'Amant dels museus'**
  String get achievementMuseumsTitle;

  /// Regla de la medalla «museums». target: nombre que cal assolir.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Assisteix a {target} exposició.} other{Assisteix a {target} exposicions.}}'**
  String achievementMuseumsDescription(int target);

  /// Nom de la medalla «fairs» del catàleg d’assoliments.
  ///
  /// In ca, this message translates to:
  /// **'Fira rere fira'**
  String get achievementFairsTitle;

  /// Regla de la medalla «fairs». target: nombre que cal assolir.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Assisteix a {target} fira.} other{Assisteix a {target} fires.}}'**
  String achievementFairsDescription(int target);

  /// Nom de la medalla «collector» del catàleg d’assoliments.
  ///
  /// In ca, this message translates to:
  /// **'Col·leccionista'**
  String get achievementCollectorTitle;

  /// Regla de la medalla «collector». target: nombre que cal assolir.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Desa {target} esdeveniment a Preferits.} other{Desa {target} esdeveniments a Preferits.}}'**
  String achievementCollectorDescription(int target);

  /// Nom de la medalla «social» del catàleg d’assoliments.
  ///
  /// In ca, this message translates to:
  /// **'Ànima social'**
  String get achievementSocialTitle;

  /// Regla de la medalla «social». target: nombre que cal assolir.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Segueix {target} persona de la comunitat.} other{Segueix {target} persones de la comunitat.}}'**
  String achievementSocialDescription(int target);

  /// Categoria o etiqueta d’esdeveniment «Música» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Música'**
  String get eventLabelMusic;

  /// Categoria o etiqueta d’esdeveniment «Teatre» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Teatre'**
  String get eventLabelTheater;

  /// Categoria o etiqueta d’esdeveniment «Gastronomia» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Gastronomia'**
  String get eventLabelGastronomy;

  /// Categoria o etiqueta d’esdeveniment «Arts» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Arts'**
  String get eventLabelArts;

  /// Categoria o etiqueta d’esdeveniment «Esports» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Esports'**
  String get eventLabelSports;

  /// Categoria o etiqueta d’esdeveniment «Menjar i beguda» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Menjar i beguda'**
  String get eventLabelFoodAndDrink;

  /// Categoria o etiqueta d’esdeveniment «Nit» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Nit'**
  String get eventLabelNightlife;

  /// Categoria o etiqueta d’esdeveniment «Tallers» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Tallers'**
  String get eventLabelWorkshops;

  /// Categoria o etiqueta d’esdeveniment «Comèdia» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Comèdia'**
  String get eventLabelComedy;

  /// Categoria o etiqueta d’esdeveniment «A l’aire lliure» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'A l’aire lliure'**
  String get eventLabelOutdoors;

  /// Categoria o etiqueta d’esdeveniment «Infantil» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Infantil'**
  String get eventLabelKids;

  /// Categoria o etiqueta d’esdeveniment «Concerts» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Concerts'**
  String get eventLabelConcerts;

  /// Categoria o etiqueta d’esdeveniment «Exposicions» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Exposicions'**
  String get eventLabelExhibitions;

  /// Categoria o etiqueta d’esdeveniment «Nadal» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Nadal'**
  String get eventLabelChristmas;

  /// Categoria o etiqueta d’esdeveniment «Commemoracions» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Commemoracions'**
  String get eventLabelCommemorations;

  /// Categoria o etiqueta d’esdeveniment «Rutes i visites» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Rutes i visites'**
  String get eventLabelToursAndVisits;

  /// Categoria o etiqueta d’esdeveniment «Dansa» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Dansa'**
  String get eventLabelDance;

  /// Categoria o etiqueta d’esdeveniment «Festivals i mostres» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Festivals i mostres'**
  String get eventLabelFestivals;

  /// Categoria o etiqueta d’esdeveniment «Conferències» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Conferències'**
  String get eventLabelTalks;

  /// Categoria o etiqueta d’esdeveniment «Fires i mercats» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Fires i mercats'**
  String get eventLabelFairsAndMarkets;

  /// Categoria o etiqueta d’esdeveniment «Circ» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Circ'**
  String get eventLabelCircus;

  /// Categoria o etiqueta d’esdeveniment «Any Gaudí» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Any Gaudí'**
  String get eventLabelGaudiYear;

  /// Categoria o etiqueta d’esdeveniment «Festes» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Festes'**
  String get eventLabelFestivities;

  /// Categoria o etiqueta d’esdeveniment «Cicles» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Cicles'**
  String get eventLabelSeries;

  /// Categoria o etiqueta d’esdeveniment «Òpera» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Òpera'**
  String get eventLabelOpera;

  /// Categoria o etiqueta d’esdeveniment «Cursos» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Cursos'**
  String get eventLabelCourses;

  /// Categoria o etiqueta d’esdeveniment «Cultura digital» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Cultura digital'**
  String get eventLabelDigitalCulture;

  /// Categoria o etiqueta d’esdeveniment «Màgia» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Màgia'**
  String get eventLabelMagic;

  /// Categoria o etiqueta d’esdeveniment «Gegants» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Gegants'**
  String get eventLabelGiants;

  /// Categoria o etiqueta d’esdeveniment «Sardanes» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Sardanes'**
  String get eventLabelSardanas;

  /// Categoria o etiqueta d’esdeveniment «Activitats virtuals» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Activitats virtuals'**
  String get eventLabelVirtualActivities;

  /// Categoria o etiqueta d’esdeveniment «Música clàssica» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Música clàssica'**
  String get eventLabelClassicalMusic;

  /// Categoria o etiqueta d’esdeveniment «Jazz» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Jazz'**
  String get eventLabelJazz;

  /// Categoria o etiqueta d’esdeveniment «Cinema» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Cinema'**
  String get eventLabelCinema;

  /// Categoria o etiqueta d’esdeveniment «Festes populars» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Festes populars'**
  String get eventLabelPopularFestivals;

  /// Categoria o etiqueta d’esdeveniment «Família» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Família'**
  String get eventLabelFamily;

  /// Categoria o etiqueta d’esdeveniment «Cultura popular» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Cultura popular'**
  String get eventLabelFolkCulture;

  /// Categoria o etiqueta d’esdeveniment «Literatura» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Literatura'**
  String get eventLabelLiterature;

  /// Categoria o etiqueta d’esdeveniment «Fires» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Fires'**
  String get eventLabelFairs;

  /// Categoria o etiqueta d’esdeveniment «Espectacles» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Espectacles'**
  String get eventLabelShows;

  /// Categoria o etiqueta d’esdeveniment «Divulgació» (el backend l’envia en català).
  ///
  /// In ca, this message translates to:
  /// **'Divulgació'**
  String get eventLabelOutreach;

  /// Títol de la pantalla de guies d’ús de l’Ajuda (#413, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Guies d’ús'**
  String get helpGuidesTitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Trobar esdeveniments'**
  String get helpGuideSearchTitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Cerca, filtres i mapa'**
  String get helpGuideSearchSubtitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Cerca per paraules'**
  String get helpGuideSearchStep1Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'A l’Inici, escriu al camp «Cerca esdeveniments, llocs» el nom d’un acte, d’un lloc o d’un artista.'**
  String get helpGuideSearchStep1Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Obre els filtres'**
  String get helpGuideSearchStep2Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca «Filtrar» per triar categories, preu, data i hora, comarca o municipi i un radi de distància.'**
  String get helpGuideSearchStep2Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Aplica els filtres'**
  String get helpGuideSearchStep3Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca «Aplicar filtres» per veure els resultats. Amb «Restablir tot» els treus tots alhora.'**
  String get helpGuideSearchStep3Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Explora el mapa'**
  String get helpGuideSearchStep4Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'A la pestanya «Mapa», toca un grup de marcadors per apropar-t’hi i «Centrar a la meva ubicació» per tornar on ets.'**
  String get helpGuideSearchStep4Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Obre la fitxa'**
  String get helpGuideSearchStep5Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca un marcador o un resultat per veure’n la previsualització i, després, la fitxa completa de l’esdeveniment.'**
  String get helpGuideSearchStep5Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Preferits i enllaços compartits'**
  String get helpGuideFavoritesTitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Desa esdeveniments i comparteix-los amb un enllaç'**
  String get helpGuideFavoritesSubtitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Desa un esdeveniment'**
  String get helpGuideFavoritesStep1Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca el cor d’una targeta o de la fitxa. Si el tornes a tocar, el treus dels preferits.'**
  String get helpGuideFavoritesStep1Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Consulta els preferits'**
  String get helpGuideFavoritesStep2Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Ves a Perfil, pestanya «Guardats». Llisca un esdeveniment cap al costat per treure’l.'**
  String get helpGuideFavoritesStep2Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Tria’n uns quants'**
  String get helpGuideFavoritesStep3Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'A «Guardats», toca «Selecciona» o mantén premut un esdeveniment, i marca’n fins a {max}.'**
  String helpGuideFavoritesStep3Body(int max);

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Comparteix l’enllaç'**
  String get helpGuideFavoritesStep4Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca «Comparteix» per crear un enllaç i envia’l per l’app que vulguis.'**
  String get helpGuideFavoritesStep4Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Obre un pla compartit'**
  String get helpGuideFavoritesStep5Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Qui obri l’enllaç veurà el «Pla compartit» amb els esdeveniments que has triat.'**
  String get helpGuideFavoritesStep5Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'«Hi aniré» i check-in'**
  String get helpGuideGoingTitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Planifica els teus plans i confirma que hi has anat'**
  String get helpGuideGoingSubtitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Marca «Hi aniré»'**
  String get helpGuideGoingStep1Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'A la fitxa de l’esdeveniment, toca «Hi aniré». El botó passa a dir «Hi aniràs».'**
  String get helpGuideGoingStep1Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Revisa els teus plans'**
  String get helpGuideGoingStep2Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Els trobaràs a Perfil, pestanya «Hi aniré», i al «Calendari» de la pestanya «Compte».'**
  String get helpGuideGoingStep2Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Fes check-in'**
  String get helpGuideGoingStep3Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Quan hi siguis, toca «Fer check-in» a la fitxa. Has d’estar a menys de {meters} m, des de {minutes} minuts abans de l’inici fins a {minutes} minuts després de la fi.'**
  String helpGuideGoingStep3Body(int meters, int minutes);

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Consulta l’historial'**
  String get helpGuideGoingStep4Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Els esdeveniments on has fet check-in queden a Perfil, pestanya «Historial», quan s’acaben.'**
  String get helpGuideGoingStep4Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Xat de l’esdeveniment'**
  String get helpGuideEventChatTitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Parla amb la resta d’assistents'**
  String get helpGuideEventChatSubtitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Qui hi pot entrar'**
  String get helpGuideEventChatStep1Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Qui ha marcat «Hi aniré» o hi ha fet check-in. S’obre amb el botó «Xat» de la fitxa.'**
  String get helpGuideEventChatStep1Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Missatges'**
  String get helpGuideEventChatStep2Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Escriu a «Escriu un missatge…» i toca «Enviar». Si un missatge no surt, toca «No enviat · Tornar a provar».'**
  String get helpGuideEventChatStep2Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Esborrar un missatge'**
  String get helpGuideEventChatStep3Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Mantén premut un missatge teu i tria «Esborrar el missatge». La resta veurà «Missatge retirat per l’autor».'**
  String get helpGuideEventChatStep3Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Avisos de missatges'**
  String get helpGuideEventChatStep4Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Amb «Missatges del xat» activat a les notificacions del Perfil, t’avisem dels missatges nous. Si toques l’avís, s’obre el xat.'**
  String get helpGuideEventChatStep4Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Assistent de plans'**
  String get helpGuideAssistantTitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Demana plans al xatbot de Caliu'**
  String get helpGuideAssistantSubtitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Preguntes'**
  String get helpGuideAssistantStep1Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'A la pestanya «Xat», pregunta què fer, on i quan amb les teves paraules, per exemple «Concerts gratuïts aquesta setmana».'**
  String get helpGuideAssistantStep1Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Filtres entesos'**
  String get helpGuideAssistantStep2Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Sota la resposta, «He entès:» mostra la data, el preu o el públic que l’assistent ha tret de la pregunta.'**
  String get helpGuideAssistantStep2Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Itineraris'**
  String get helpGuideAssistantStep3Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Si demanes un pla amb diverses parades, l’assistent proposa un «Itinerari». Toca «Veure la ruta a Google Maps» per seguir-lo.'**
  String get helpGuideAssistantStep3Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Converses'**
  String get helpGuideAssistantStep4Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Amb «Nova conversa» en comences una altra. Les anteriors són a l’«Historial de converses».'**
  String get helpGuideAssistantStep4Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Assoliments'**
  String get helpGuideAchievementsTitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Medalles per anar a esdeveniments'**
  String get helpGuideAchievementsSubtitle;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Medalles'**
  String get helpGuideAchievementsStep1Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Les trobaràs a «Assoliments», a la pestanya «Compte» del Perfil: de color les aconseguides i en gris les que encara no.'**
  String get helpGuideAchievementsStep1Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Progrés'**
  String get helpGuideAchievementsStep2Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca una medalla per veure què demana i quant et falta per aconseguir-la.'**
  String get helpGuideAchievementsStep2Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Com es guanyen'**
  String get helpGuideAchievementsStep3Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Només compten les assistències confirmades: cada «Fer check-in» suma al progrés de les medalles.'**
  String get helpGuideAchievementsStep3Body;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Medalla nova'**
  String get helpGuideAchievementsStep4Title;

  /// Guies d’ús de l’Ajuda (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Quan un check-in en desbloqueja una, surt un avís amb «Veure assoliments».'**
  String get helpGuideAchievementsStep4Body;

  /// Títol de l'Ajuda i de l'entrada del perfil.
  ///
  /// In ca, this message translates to:
  /// **'Ajuda'**
  String get helpTitle;

  /// Subtítol de l'entrada «Ajuda» del perfil.
  ///
  /// In ca, this message translates to:
  /// **'Guies i preguntes'**
  String get helpEntrySubtitle;

  /// Títol de la secció de preguntes freqüents.
  ///
  /// In ca, this message translates to:
  /// **'Preguntes freqüents'**
  String get helpFaqsTitle;

  /// Text d'ajuda del cercador de preguntes freqüents.
  ///
  /// In ca, this message translates to:
  /// **'Busca preguntes'**
  String get helpFaqSearchHint;

  /// Preguntes freqüents: cap resultat.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha trobat cap pregunta'**
  String get helpFaqEmpty;

  /// Categoria de preguntes: totes.
  ///
  /// In ca, this message translates to:
  /// **'Totes'**
  String get helpFaqCategoryAll;

  /// Categoria de preguntes.
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniments'**
  String get helpFaqCategoryEvents;

  /// Categoria de preguntes.
  ///
  /// In ca, this message translates to:
  /// **'Agenda i assistència'**
  String get helpFaqCategoryAgenda;

  /// Categoria de preguntes.
  ///
  /// In ca, this message translates to:
  /// **'Comunitat'**
  String get helpFaqCategoryCommunity;

  /// Categoria de preguntes.
  ///
  /// In ca, this message translates to:
  /// **'Check-in i assoliments'**
  String get helpFaqCategoryAchievements;

  /// Categoria de preguntes.
  ///
  /// In ca, this message translates to:
  /// **'Compte i privacitat'**
  String get helpFaqCategoryAccount;

  /// Categoria de preguntes.
  ///
  /// In ca, this message translates to:
  /// **'Problemes tècnics'**
  String get helpFaqCategoryTechnical;

  /// Ajuda: helpFaqFindQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com trobo plans que m\'interessin?'**
  String get helpFaqFindQuestion;

  /// Ajuda: helpFaqFindAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A Inici pots buscar per paraula i filtrar per data, lloc o categoria, i a «Per a tu» tens recomanacions segons els teus gustos. A Mapa veus els esdeveniments que tens a prop.'**
  String get helpFaqFindAnswer;

  /// Ajuda: helpFaqMobilityQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Per què no em surt «Com arribar-hi»?'**
  String get helpFaqMobilityQuestion;

  /// Ajuda: helpFaqMobilityAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Les opcions de mobilitat sostenible (Bicing, AMBici i punts de recàrrega) les dona el servei WayGo i de moment només estan disponibles per als esdeveniments de {area}. També cal que l\'esdeveniment tingui la ubicació exacta.'**
  String helpFaqMobilityAnswer(String area);

  /// Ajuda: helpFaqFinishedQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Què vol dir «Finalitzat»?'**
  String get helpFaqFinishedQuestion;

  /// Ajuda: helpFaqFinishedAnswer.
  ///
  /// In ca, this message translates to:
  /// **'L\'esdeveniment ja s\'ha acabat. El pots continuar consultant, però ja no hi pots fer check-in.'**
  String get helpFaqFinishedAnswer;

  /// Ajuda: helpFaqDataQuestion.
  ///
  /// In ca, this message translates to:
  /// **'D\'on surten els esdeveniments?'**
  String get helpFaqDataQuestion;

  /// Ajuda: helpFaqDataAnswer.
  ///
  /// In ca, this message translates to:
  /// **'De l\'Agenda Cultural de les dades obertes de la Generalitat de Catalunya. Caliu l\'actualitza cada dia; si una dada no és correcta, consulta la web oficial de l\'esdeveniment.'**
  String get helpFaqDataAnswer;

  /// Ajuda: helpFaqSaveQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com guardo un esdeveniment?'**
  String get helpFaqSaveQuestion;

  /// Ajuda: helpFaqSaveAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A la fitxa de l\'esdeveniment, toca «Desar». El trobaràs a Perfil › Guardats.'**
  String get helpFaqSaveAnswer;

  /// Ajuda: helpFaqGoingQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Què vol dir «Hi aniré»?'**
  String get helpFaqGoingQuestion;

  /// Ajuda: helpFaqGoingAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Que penses anar-hi. L\'esdeveniment surt a Perfil › Hi aniré, pots entrar al seu xat i reps els recordatoris abans que comenci.'**
  String get helpFaqGoingAnswer;

  /// Ajuda: helpFaqRemindersQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Quan rebré els recordatoris?'**
  String get helpFaqRemindersQuestion;

  /// Ajuda: helpFaqRemindersAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Si has marcat «Hi aniré», reps un avís el dia abans a les {dayBeforeHour}:00 i un altre {minutes} minuts abans de començar. Si l\'esdeveniment no té hora, el segon avís arriba a les {allDayHour}:00 del mateix dia.'**
  String helpFaqRemindersAnswer(int dayBeforeHour, int minutes, int allDayHour);

  /// Ajuda: helpFaqCalendarQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com afegeixo un esdeveniment al calendari?'**
  String get helpFaqCalendarQuestion;

  /// Ajuda: helpFaqCalendarAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A la fitxa, toca «Afegir al calendari» per portar-lo al calendari del mòbil. A Perfil › Compte › Calendari tens també el calendari de Caliu amb els teus plans.'**
  String get helpFaqCalendarAnswer;

  /// Ajuda: helpFaqShareQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com comparteixo plans amb algú?'**
  String get helpFaqShareQuestion;

  /// Ajuda: helpFaqShareAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Un esdeveniment sol: botó de compartir de la fitxa. Diversos: a Perfil › Guardats, toca «Selecciona», marca\'ls i toca «Comparteix». Qui obri l\'enllaç els veurà encara que no tingui Caliu.'**
  String get helpFaqShareAnswer;

  /// Ajuda: helpFaqChatQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Qui pot escriure al xat d\'un esdeveniment?'**
  String get helpFaqChatQuestion;

  /// Ajuda: helpFaqChatAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Les persones que hi han marcat «Hi aniré» o que hi han fet check-in. Pots eliminar els teus missatges mantenint-los premuts.'**
  String get helpFaqChatAnswer;

  /// Ajuda: helpFaqFollowQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com segueixo altres persones?'**
  String get helpFaqFollowQuestion;

  /// Ajuda: helpFaqFollowAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A Perfil › Social, busca el seu nom d\'usuari, obre el perfil i toca «Seguir».'**
  String get helpFaqFollowAnswer;

  /// Ajuda: helpFaqAssistantQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Què és l\'assistent de la pestanya Xat?'**
  String get helpFaqAssistantQuestion;

  /// Ajuda: helpFaqAssistantAnswer.
  ///
  /// In ca, this message translates to:
  /// **'És un assistent amb intel·ligència artificial que et proposa esdeveniments de Caliu. Demana-li el que vulguis, per exemple «un pla per dissabte a la tarda a prop de Girona».'**
  String get helpFaqAssistantAnswer;

  /// Ajuda: helpFaqCheckInQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Per què no puc fer check-in?'**
  String get helpFaqCheckInQuestion;

  /// Ajuda: helpFaqCheckInAnswer.
  ///
  /// In ca, this message translates to:
  /// **'El check-in comprova que ets a l\'esdeveniment. Has de ser a menys de {meters} m del lloc, des de {minutes} minuts abans que comenci fins a {minutes} minuts després que acabi, i amb la ubicació activada i prou precisa. Si ets a dins d\'un edifici, prova-ho a prop d\'una finestra o a l\'entrada.'**
  String helpFaqCheckInAnswer(int meters, int minutes);

  /// Ajuda: helpFaqAchievementsQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com aconsegueixo assoliments?'**
  String get helpFaqAchievementsQuestion;

  /// Ajuda: helpFaqAchievementsAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Fent check-in als esdeveniments, guardant-ne als preferits i seguint altres persones. A Perfil › Compte › Assoliments veus el progrés de cadascun.'**
  String get helpFaqAchievementsAnswer;

  /// Ajuda: helpFaqLanguageQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com canvio l\'idioma?'**
  String get helpFaqLanguageQuestion;

  /// Ajuda: helpFaqLanguageAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A Perfil › Compte › Idioma. Pots triar català, castellà, anglès o l\'idioma del dispositiu.'**
  String get helpFaqLanguageAnswer;

  /// Ajuda: helpFaqPasswordQuestion.
  ///
  /// In ca, this message translates to:
  /// **'He oblidat la contrasenya'**
  String get helpFaqPasswordQuestion;

  /// Ajuda: helpFaqPasswordAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A la pantalla d\'inici de sessió, toca «He oblidat la contrasenya». Rebràs un correu amb un codi que has d\'enganxar a l\'app abans de 30 minuts per posar-ne una de nova. No el comparteixis amb ningú.'**
  String get helpFaqPasswordAnswer;

  /// Ajuda: helpFaqNotificationsQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com trio quines notificacions rebo?'**
  String get helpFaqNotificationsQuestion;

  /// Ajuda: helpFaqNotificationsAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Amb la sessió iniciada, a Perfil › Compte › Notificacions pots activar o desactivar cada tipus d\'avís.'**
  String get helpFaqNotificationsAnswer;

  /// Ajuda: helpFaqDeleteQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com elimino el meu compte?'**
  String get helpFaqDeleteQuestion;

  /// Ajuda: helpFaqDeleteAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A Perfil › Compte, al final de la targeta del compte, toca «Elimina el compte». S\'esborren el perfil i les teves dades, i no es pot desfer.'**
  String get helpFaqDeleteAnswer;

  /// Ajuda: helpFaqLocationQuestion.
  ///
  /// In ca, this message translates to:
  /// **'L\'app no troba la meva ubicació'**
  String get helpFaqLocationQuestion;

  /// Ajuda: helpFaqLocationAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Comprova que la ubicació del mòbil està activada i que Caliu hi té permís (també a Perfil › Compte › Usar la meva ubicació). Des del navegador, dona permís d\'ubicació a la pàgina a la configuració del navegador i torna-la a carregar.'**
  String get helpFaqLocationAnswer;

  /// Ajuda: helpFaqPushQuestion.
  ///
  /// In ca, this message translates to:
  /// **'No em arriben les notificacions'**
  String get helpFaqPushQuestion;

  /// Ajuda: helpFaqPushAnswer.
  ///
  /// In ca, this message translates to:
  /// **'De moment les notificacions només arriben a l\'app d\'Android, no a la versió web ni a l\'iPhone. Comprova que has acceptat el permís de notificacions i que no les tens desactivades a Perfil › Compte › Notificacions.'**
  String get helpFaqPushAnswer;

  /// Ajuda: helpFaqSlowQuestion.
  ///
  /// In ca, this message translates to:
  /// **'L\'app tarda a carregar'**
  String get helpFaqSlowQuestion;

  /// Ajuda: helpFaqSlowAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Quan fa estona que ningú la fa servir, el servidor de Caliu s\'adorm i la primera càrrega pot trigar fins a un minut. Espera uns segons i torna-ho a provar.'**
  String get helpFaqSlowAnswer;

  /// Ajuda, glossari: helpGlossaryTitle.
  ///
  /// In ca, this message translates to:
  /// **'Glossari'**
  String get helpGlossaryTitle;

  /// Ajuda, glossari: helpGlossarySearchHint.
  ///
  /// In ca, this message translates to:
  /// **'Busca termes'**
  String get helpGlossarySearchHint;

  /// Ajuda, glossari: helpGlossaryEmpty.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha trobat cap terme'**
  String get helpGlossaryEmpty;

  /// Ajuda, glossari: helpTermGoingName.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniré'**
  String get helpTermGoingName;

  /// Ajuda, glossari: helpTermGoingDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Botó per dir que penses anar a un esdeveniment. Activa els recordatoris i et dona accés al seu xat.'**
  String get helpTermGoingDefinition;

  /// Ajuda, glossari: helpTermCheckInName.
  ///
  /// In ca, this message translates to:
  /// **'Check-in'**
  String get helpTermCheckInName;

  /// Ajuda, glossari: helpTermCheckInDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Confirmació que ets a l\'esdeveniment, feta amb la teva ubicació: cal ser a menys de {meters} m del lloc.'**
  String helpTermCheckInDefinition(int meters);

  /// Ajuda, glossari: helpTermAchievementName.
  ///
  /// In ca, this message translates to:
  /// **'Assoliment'**
  String get helpTermAchievementName;

  /// Ajuda, glossari: helpTermAchievementDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Insígnia que guanyes en arribar a un objectiu, com anar a diversos esdeveniments o seguir altres persones.'**
  String get helpTermAchievementDefinition;

  /// Ajuda, glossari: helpTermSavedName.
  ///
  /// In ca, this message translates to:
  /// **'Guardats'**
  String get helpTermSavedName;

  /// Ajuda, glossari: helpTermSavedDefinition.
  ///
  /// In ca, this message translates to:
  /// **'La teva llista d\'esdeveniments desats, a Perfil. Des d\'aquí en pots compartir diversos alhora.'**
  String get helpTermSavedDefinition;

  /// Ajuda, glossari: helpTermSharedLinkName.
  ///
  /// In ca, this message translates to:
  /// **'Enllaç compartit'**
  String get helpTermSharedLinkName;

  /// Ajuda, glossari: helpTermSharedLinkDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Adreça amb un o diversos esdeveniments que pots enviar a qualsevol persona, tingui Caliu o no.'**
  String get helpTermSharedLinkDefinition;

  /// Ajuda, glossari: helpTermEventChatName.
  ///
  /// In ca, this message translates to:
  /// **'Xat de l\'esdeveniment'**
  String get helpTermEventChatName;

  /// Ajuda, glossari: helpTermEventChatDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Conversa entre les persones que hi aniran o que hi han fet check-in.'**
  String get helpTermEventChatDefinition;

  /// Ajuda, glossari: helpTermAssistantName.
  ///
  /// In ca, this message translates to:
  /// **'Assistent de plans'**
  String get helpTermAssistantName;

  /// Ajuda, glossari: helpTermAssistantDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Xat amb intel·ligència artificial, a la pestanya Xat, que et proposa esdeveniments a partir del que li demanes.'**
  String get helpTermAssistantDefinition;

  /// Ajuda, glossari: helpTermForYouName.
  ///
  /// In ca, this message translates to:
  /// **'Per a tu'**
  String get helpTermForYouName;

  /// Ajuda, glossari: helpTermForYouDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Recomanacions d\'esdeveniments segons els teus gustos i la teva activitat.'**
  String get helpTermForYouDefinition;

  /// Ajuda, glossari: helpTermReminderName.
  ///
  /// In ca, this message translates to:
  /// **'Recordatori'**
  String get helpTermReminderName;

  /// Ajuda, glossari: helpTermReminderDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Notificació que reps el dia abans i {minutes} minuts abans d\'un esdeveniment marcat amb «Hi aniré».'**
  String helpTermReminderDefinition(int minutes);

  /// Ajuda, glossari: helpTermCalendarName.
  ///
  /// In ca, this message translates to:
  /// **'Calendari'**
  String get helpTermCalendarName;

  /// Ajuda, glossari: helpTermCalendarDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Vista per dies dels teus plans dins de Caliu, a Perfil › Compte › Calendari.'**
  String get helpTermCalendarDefinition;

  /// Ajuda, glossari: helpTermFollowName.
  ///
  /// In ca, this message translates to:
  /// **'Seguir'**
  String get helpTermFollowName;

  /// Ajuda, glossari: helpTermFollowDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Afegir algú a les persones que segueixes per trobar-lo fàcilment i veure quins esdeveniments teniu en comú.'**
  String get helpTermFollowDefinition;

  /// Ajuda, glossari: helpTermGettingThereName.
  ///
  /// In ca, this message translates to:
  /// **'Com arribar-hi'**
  String get helpTermGettingThereName;

  /// Ajuda, glossari: helpTermGettingThereDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Secció de la fitxa amb les estacions de bici i els punts de recàrrega propers. De moment, només per als esdeveniments de {area}.'**
  String helpTermGettingThereDefinition(String area);

  /// Ajuda, glossari: helpTermFinishedName.
  ///
  /// In ca, this message translates to:
  /// **'Finalitzat'**
  String get helpTermFinishedName;

  /// Ajuda, glossari: helpTermFinishedDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Etiqueta dels esdeveniments que ja s\'han acabat.'**
  String get helpTermFinishedDefinition;

  /// Ajuda, glossari: helpTermAgendaName.
  ///
  /// In ca, this message translates to:
  /// **'Agenda Cultural'**
  String get helpTermAgendaName;

  /// Ajuda, glossari: helpTermAgendaDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Catàleg de dades obertes de la Generalitat de Catalunya d\'on surten els esdeveniments de Caliu. S\'actualitza cada dia.'**
  String get helpTermAgendaDefinition;

  /// Ajuda, glossari: helpTermMapName.
  ///
  /// In ca, this message translates to:
  /// **'Mapa'**
  String get helpTermMapName;

  /// Ajuda, glossari: helpTermMapDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Pestanya amb els esdeveniments situats al voltant de la teva ubicació.'**
  String get helpTermMapDefinition;

  /// Ajuda, glossari: helpTermFiltersName.
  ///
  /// In ca, this message translates to:
  /// **'Filtres'**
  String get helpTermFiltersName;

  /// Ajuda, glossari: helpTermFiltersDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Opcions per acotar la cerca per data, categoria o municipi.'**
  String get helpTermFiltersDefinition;

  /// Ajuda, glossari: helpTermHistoryName.
  ///
  /// In ca, this message translates to:
  /// **'Historial'**
  String get helpTermHistoryName;

  /// Ajuda, glossari: helpTermHistoryDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Pestanya del perfil amb els esdeveniments on has fet check-in.'**
  String get helpTermHistoryDefinition;

  /// Ajuda, tutorial ràpid: helpTutorialTitle.
  ///
  /// In ca, this message translates to:
  /// **'Tutorial ràpid'**
  String get helpTutorialTitle;

  /// Ajuda, tutorial ràpid: helpTutorialStepCounter.
  ///
  /// In ca, this message translates to:
  /// **'Pas {current} de {total}'**
  String helpTutorialStepCounter(int current, int total);

  /// Ajuda, tutorial ràpid: helpTutorialTips.
  ///
  /// In ca, this message translates to:
  /// **'Consells'**
  String get helpTutorialTips;

  /// Ajuda, tutorial ràpid: helpTutorialPrevious.
  ///
  /// In ca, this message translates to:
  /// **'Anterior'**
  String get helpTutorialPrevious;

  /// Ajuda, tutorial ràpid: helpTutorialNext.
  ///
  /// In ca, this message translates to:
  /// **'Següent'**
  String get helpTutorialNext;

  /// Ajuda, tutorial ràpid: helpTutorialFinish.
  ///
  /// In ca, this message translates to:
  /// **'Acaba'**
  String get helpTutorialFinish;

  /// Ajuda, tutorial ràpid: helpTutorialDoneTitle.
  ///
  /// In ca, this message translates to:
  /// **'Tutorial completat'**
  String get helpTutorialDoneTitle;

  /// Ajuda, tutorial ràpid: helpTutorialDoneBody.
  ///
  /// In ca, this message translates to:
  /// **'Ja saps el més important de Caliu. Si tens dubtes, consulta les guies i les preguntes freqüents.'**
  String get helpTutorialDoneBody;

  /// Ajuda, tutorial ràpid: helpTutorialRestart.
  ///
  /// In ca, this message translates to:
  /// **'Torna a veure\'l'**
  String get helpTutorialRestart;

  /// Ajuda, tutorial ràpid: helpTutorialWelcomeTitle.
  ///
  /// In ca, this message translates to:
  /// **'Benvingut a Caliu'**
  String get helpTutorialWelcomeTitle;

  /// Ajuda, tutorial ràpid: helpTutorialWelcomeBody.
  ///
  /// In ca, this message translates to:
  /// **'Caliu t\'ajuda a trobar plans culturals arreu de Catalunya, guardar-los i compartir-los.'**
  String get helpTutorialWelcomeBody;

  /// Ajuda, tutorial ràpid: helpTutorialWelcomeTip1.
  ///
  /// In ca, this message translates to:
  /// **'Pots fer servir l\'app en català, castellà o anglès.'**
  String get helpTutorialWelcomeTip1;

  /// Ajuda, tutorial ràpid: helpTutorialWelcomeTip2.
  ///
  /// In ca, this message translates to:
  /// **'Amb un compte, els teus plans es guarden al núvol.'**
  String get helpTutorialWelcomeTip2;

  /// Ajuda, tutorial ràpid: helpTutorialWelcomeTip3.
  ///
  /// In ca, this message translates to:
  /// **'Pots tornar a aquest tutorial des de Perfil › Ajuda.'**
  String get helpTutorialWelcomeTip3;

  /// Ajuda, tutorial ràpid: helpTutorialDiscoverTitle.
  ///
  /// In ca, this message translates to:
  /// **'Descobreix plans'**
  String get helpTutorialDiscoverTitle;

  /// Ajuda, tutorial ràpid: helpTutorialDiscoverBody.
  ///
  /// In ca, this message translates to:
  /// **'A Inici busques i filtres esdeveniments, i a Mapa veus els que tens a prop.'**
  String get helpTutorialDiscoverBody;

  /// Ajuda, tutorial ràpid: helpTutorialDiscoverTip1.
  ///
  /// In ca, this message translates to:
  /// **'«Per a tu» et recomana plans segons els teus gustos.'**
  String get helpTutorialDiscoverTip1;

  /// Ajuda, tutorial ràpid: helpTutorialDiscoverTip2.
  ///
  /// In ca, this message translates to:
  /// **'Activa la ubicació per veure el que passa al teu voltant.'**
  String get helpTutorialDiscoverTip2;

  /// Ajuda, tutorial ràpid: helpTutorialDiscoverTip3.
  ///
  /// In ca, this message translates to:
  /// **'A la pestanya Xat, l\'assistent et proposa plans.'**
  String get helpTutorialDiscoverTip3;

  /// Ajuda, tutorial ràpid: helpTutorialSaveTitle.
  ///
  /// In ca, this message translates to:
  /// **'Guarda i comparteix'**
  String get helpTutorialSaveTitle;

  /// Ajuda, tutorial ràpid: helpTutorialSaveBody.
  ///
  /// In ca, this message translates to:
  /// **'Desa els esdeveniments que t\'agradin i envia\'ls a qui vulguis amb un sol enllaç.'**
  String get helpTutorialSaveBody;

  /// Ajuda, tutorial ràpid: helpTutorialSaveTip1.
  ///
  /// In ca, this message translates to:
  /// **'Els trobaràs a Perfil › Guardats.'**
  String get helpTutorialSaveTip1;

  /// Ajuda, tutorial ràpid: helpTutorialSaveTip2.
  ///
  /// In ca, this message translates to:
  /// **'Afegeix-los al calendari des de la fitxa.'**
  String get helpTutorialSaveTip2;

  /// Ajuda, tutorial ràpid: helpTutorialSaveTip3.
  ///
  /// In ca, this message translates to:
  /// **'L\'enllaç s\'obre encara que no tinguin Caliu.'**
  String get helpTutorialSaveTip3;

  /// Ajuda, tutorial ràpid: helpTutorialGoingTitle.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniré i check-in'**
  String get helpTutorialGoingTitle;

  /// Ajuda, tutorial ràpid: helpTutorialGoingBody.
  ///
  /// In ca, this message translates to:
  /// **'Marca «Hi aniré» per rebre recordatoris i, quan hi siguis, fes check-in.'**
  String get helpTutorialGoingBody;

  /// Ajuda, tutorial ràpid: helpTutorialGoingTip1.
  ///
  /// In ca, this message translates to:
  /// **'Amb «Hi aniré» entres al xat de l\'esdeveniment.'**
  String get helpTutorialGoingTip1;

  /// Ajuda, tutorial ràpid: helpTutorialGoingTip2.
  ///
  /// In ca, this message translates to:
  /// **'Per fer check-in has de ser a menys de {meters} m.'**
  String helpTutorialGoingTip2(int meters);

  /// Ajuda, tutorial ràpid: helpTutorialGoingTip3.
  ///
  /// In ca, this message translates to:
  /// **'Els check-ins queden al teu historial.'**
  String get helpTutorialGoingTip3;

  /// Ajuda, tutorial ràpid: helpTutorialCommunityTitle.
  ///
  /// In ca, this message translates to:
  /// **'Assoliments i comunitat'**
  String get helpTutorialCommunityTitle;

  /// Ajuda, tutorial ràpid: helpTutorialCommunityBody.
  ///
  /// In ca, this message translates to:
  /// **'Guanya assoliments amb la teva activitat i segueix altres persones per veure què teniu en comú.'**
  String get helpTutorialCommunityBody;

  /// Ajuda, tutorial ràpid: helpTutorialCommunityTip1.
  ///
  /// In ca, this message translates to:
  /// **'Mira el progrés a Perfil › Compte › Assoliments.'**
  String get helpTutorialCommunityTip1;

  /// Ajuda, tutorial ràpid: helpTutorialCommunityTip2.
  ///
  /// In ca, this message translates to:
  /// **'Busca persones a Perfil › Social.'**
  String get helpTutorialCommunityTip2;

  /// Ajuda, tutorial ràpid: helpTutorialCommunityTip3.
  ///
  /// In ca, this message translates to:
  /// **'Tria quines notificacions vols a Perfil › Compte.'**
  String get helpTutorialCommunityTip3;

  /// Ajuda, contacte: helpContactTitle.
  ///
  /// In ca, this message translates to:
  /// **'Contacte i suport'**
  String get helpContactTitle;

  /// Ajuda, contacte: helpContactHeading.
  ///
  /// In ca, this message translates to:
  /// **'Necessites ajuda?'**
  String get helpContactHeading;

  /// Ajuda, contacte: helpContactIntro.
  ///
  /// In ca, this message translates to:
  /// **'Si l\'ajuda no resol el teu dubte, escriu a l\'equip de Caliu.'**
  String get helpContactIntro;

  /// Ajuda, contacte: helpContactEmailLabel.
  ///
  /// In ca, this message translates to:
  /// **'Correu'**
  String get helpContactEmailLabel;

  /// Ajuda, contacte: helpContactCopied.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut obrir el correu. Hem copiat l\'adreça: {email}'**
  String helpContactCopied(String email);

  /// Ajuda, contacte: helpContactResponse.
  ///
  /// In ca, this message translates to:
  /// **'Llegim tots els missatges i et respondrem tan aviat com puguem.'**
  String get helpContactResponse;

  /// Ajuda, contacte: helpContactTipTitle.
  ///
  /// In ca, this message translates to:
  /// **'Consell'**
  String get helpContactTipTitle;

  /// Ajuda, contacte: helpContactTip.
  ///
  /// In ca, this message translates to:
  /// **'Explica què volies fer i què ha passat. Si és d\'un esdeveniment, digues-ne el nom i, si pots, adjunta una captura de pantalla.'**
  String get helpContactTip;

  /// Ajuda, contacte: helpContactMailSubject.
  ///
  /// In ca, this message translates to:
  /// **'Ajuda amb Caliu'**
  String get helpContactMailSubject;

  /// Ajuda, contacte: helpContactMailGreeting.
  ///
  /// In ca, this message translates to:
  /// **'Hola, necessito ajuda amb Caliu:'**
  String get helpContactMailGreeting;

  /// Ajuda, contacte: helpContactMailUser.
  ///
  /// In ca, this message translates to:
  /// **'Usuari: {username}'**
  String helpContactMailUser(String username);

  /// Ajuda, contacte: helpContactMailDevice.
  ///
  /// In ca, this message translates to:
  /// **'Idioma: {language} · Plataforma: {platform}'**
  String helpContactMailDevice(String language, String platform);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ca', 'en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ca':
      return AppLocalizationsCa();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

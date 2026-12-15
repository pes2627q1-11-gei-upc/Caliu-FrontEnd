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

  /// Title of the profile's notification preferences section
  ///
  /// In ca, this message translates to:
  /// **'Notificacions'**
  String get notificationSettingsTitle;

  /// Nearby events notifications switch
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniments propers'**
  String get notificationSettingsNearbyEvents;

  /// Chat messages notifications switch
  ///
  /// In ca, this message translates to:
  /// **'Missatges del xat'**
  String get notificationSettingsChatMessages;

  /// Switch for the reminders before marked events
  ///
  /// In ca, this message translates to:
  /// **'Recordatoris de «Hi aniré»'**
  String get notificationSettingsEventReminders;

  /// Error loading the notification preferences
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar les preferències de notificació. Torna-ho a provar.'**
  String get notificationSettingsLoadError;

  /// Error saving a notification after reverting the optimistic change
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut desar la preferència de notificació. S’ha desfet el canvi. Torna-ho a provar.'**
  String get notificationSettingsSaveError;

  /// Application title
  ///
  /// In ca, this message translates to:
  /// **'Caliu'**
  String get appTitle;

  /// Label of the Home tab in the bottom bar
  ///
  /// In ca, this message translates to:
  /// **'Inici'**
  String get navHome;

  /// Label of the Map tab in the bottom bar
  ///
  /// In ca, this message translates to:
  /// **'Mapa'**
  String get navMap;

  /// Label of the Profile tab in the bottom bar
  ///
  /// In ca, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// Label of the Chat tab in the bottom bar
  ///
  /// In ca, this message translates to:
  /// **'Xat'**
  String get navChat;

  /// Title of the language selector in the profile
  ///
  /// In ca, this message translates to:
  /// **'Idioma'**
  String get languageTitle;

  /// Option to follow the device language
  ///
  /// In ca, this message translates to:
  /// **'Dispositiu'**
  String get languageDevice;

  /// Error saving the language selector choice
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut desar l’idioma. Torna-ho a provar.'**
  String get languageSaveError;

  /// Title of the location switch in the profile (#301)
  ///
  /// In ca, this message translates to:
  /// **'Usar la meva ubicació'**
  String get locationPrefTitle;

  /// Subtitle when location use is enabled
  ///
  /// In ca, this message translates to:
  /// **'El mapa es centra on ets.'**
  String get locationPrefOnSubtitle;

  /// Subtitle when location use is disabled
  ///
  /// In ca, this message translates to:
  /// **'Desactivada: el mapa funciona sense ubicació.'**
  String get locationPrefOffSubtitle;

  /// Notice that the location permission is managed by the operating system
  ///
  /// In ca, this message translates to:
  /// **'Caliu no pot retirar el permís del sistema. Si vols revocar-lo del tot, fes-ho a la configuració del dispositiu.'**
  String get locationPrefOsNote;

  /// Button to open the system settings from the profile
  ///
  /// In ca, this message translates to:
  /// **'Obrir configuració del sistema'**
  String get locationPrefOpenSettings;

  /// Error saving the location switch
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut desar la preferència d’ubicació. Torna-ho a provar.'**
  String get locationSaveError;

  /// Map banner when the user has disabled location in the app
  ///
  /// In ca, this message translates to:
  /// **'Has desactivat la ubicació. Pots tornar-la a activar al Perfil.'**
  String get mapBannerDisabledByUser;

  /// Interface text: profileSessionReadError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut llegir la sessió desada al dispositiu.'**
  String get profileSessionReadError;

  /// Interface text: profileSessionExpired.
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Inicia sessió de nou.'**
  String get profileSessionExpired;

  /// Interface text: profileSessionClearError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut esborrar la sessió desada al dispositiu.'**
  String get profileSessionClearError;

  /// Interface text: profileUpdateError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut actualitzar el perfil. Torna-ho a provar.'**
  String get profileUpdateError;

  /// Interface text: profileUnknownError.
  ///
  /// In ca, this message translates to:
  /// **'Error desconegut'**
  String get profileUnknownError;

  /// Interface text: profileCatalan.
  ///
  /// In ca, this message translates to:
  /// **'Català'**
  String get profileCatalan;

  /// Interface text: profileSpanish.
  ///
  /// In ca, this message translates to:
  /// **'Español'**
  String get profileSpanish;

  /// Interface text: profileEnglish.
  ///
  /// In ca, this message translates to:
  /// **'English'**
  String get profileEnglish;

  /// Interface text: profileOwnTitle.
  ///
  /// In ca, this message translates to:
  /// **'El meu perfil'**
  String get profileOwnTitle;

  /// Interface text: profileLogoutTitle.
  ///
  /// In ca, this message translates to:
  /// **'Tancar sessió?'**
  String get profileLogoutTitle;

  /// Interface text: profileLogoutBody.
  ///
  /// In ca, this message translates to:
  /// **'Hauràs de tornar a iniciar sessió per accedir a les dades del teu perfil.'**
  String get profileLogoutBody;

  /// Interface text: profileCancel.
  ///
  /// In ca, this message translates to:
  /// **'Cancel·la'**
  String get profileCancel;

  /// Interface text: profileLogout.
  ///
  /// In ca, this message translates to:
  /// **'Tanca la sessió'**
  String get profileLogout;

  /// Interface text: profileLogoutUnconfirmedTitle.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut confirmar el tancament'**
  String get profileLogoutUnconfirmedTitle;

  /// Interface text: profileLogoutUnconfirmedBody.
  ///
  /// In ca, this message translates to:
  /// **'El servidor pot mantenir activa aquesta sessió. Pots reintentar o tancar-la només en aquest dispositiu; en aquest cas el token remot podria continuar vàlid fins que caduqui.'**
  String get profileLogoutUnconfirmedBody;

  /// Interface text: profileKeepSession.
  ///
  /// In ca, this message translates to:
  /// **'Mantén la sessió'**
  String get profileKeepSession;

  /// Interface text: profileRetry.
  ///
  /// In ca, this message translates to:
  /// **'Reintenta'**
  String get profileRetry;

  /// Interface text: profileLogoutLocal.
  ///
  /// In ca, this message translates to:
  /// **'Tanca només aquí'**
  String get profileLogoutLocal;

  /// Interface text: profileTitle.
  ///
  /// In ca, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// Interface text: profileAccountTab.
  ///
  /// In ca, this message translates to:
  /// **'Compte'**
  String get profileAccountTab;

  /// Interface text: profileSavedTab.
  ///
  /// In ca, this message translates to:
  /// **'Guardats'**
  String get profileSavedTab;

  /// Interface text: profileActivityTab.
  ///
  /// In ca, this message translates to:
  /// **'Activitat'**
  String get profileActivityTab;

  /// Interface text: profileHistoryTab.
  ///
  /// In ca, this message translates to:
  /// **'Historial'**
  String get profileHistoryTab;

  /// Interface text: profileServerTitle.
  ///
  /// In ca, this message translates to:
  /// **'Estat del servidor'**
  String get profileServerTitle;

  /// Interface text: profileServerInstructions.
  ///
  /// In ca, this message translates to:
  /// **'Comprova que el mòbil arriba a l’API ({url}). Estira cap avall per tornar a provar.'**
  String profileServerInstructions(String url);

  /// Interface text: profileChatbotServerInstructions.
  ///
  /// In ca, this message translates to:
  /// **'Comprova, a través de l’API, que el xatbot respon ({url}). Si el servei estava adormit, pot trigar uns segons.'**
  String profileChatbotServerInstructions(String url);

  /// Interface text: profileCheckAgain.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a comprovar'**
  String get profileCheckAgain;

  /// Interface text: profileUnnamedUser.
  ///
  /// In ca, this message translates to:
  /// **'Sense nom d’usuari'**
  String get profileUnnamedUser;

  /// Interface text: profileEditUsername.
  ///
  /// In ca, this message translates to:
  /// **'Edita el nom d’usuari'**
  String get profileEditUsername;

  /// Interface text: profileFollowers.
  ///
  /// In ca, this message translates to:
  /// **'Seguidors'**
  String get profileFollowers;

  /// Interface text: profileFollowing.
  ///
  /// In ca, this message translates to:
  /// **'Seguits'**
  String get profileFollowing;

  /// Interface text: profileNoPreferences.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tens preferències desades.'**
  String get profileNoPreferences;

  /// Interface text: profilePreferences.
  ///
  /// In ca, this message translates to:
  /// **'Preferències: {categories}'**
  String profilePreferences(String categories);

  /// Interface text: profileEditPreferences.
  ///
  /// In ca, this message translates to:
  /// **'Edita les preferències'**
  String get profileEditPreferences;

  /// Interface text: profileAchievements.
  ///
  /// In ca, this message translates to:
  /// **'Assoliments'**
  String get profileAchievements;

  /// Interface text: profileSigningOut.
  ///
  /// In ca, this message translates to:
  /// **'Tancant sessió…'**
  String get profileSigningOut;

  /// Button to delete the account (H.U #33).
  ///
  /// In ca, this message translates to:
  /// **'Elimina el compte'**
  String get profileDeleteAccount;

  /// Button text while the account is being deleted.
  ///
  /// In ca, this message translates to:
  /// **'Eliminant el compte…'**
  String get profileDeletingAccount;

  /// Title of the first confirmation to delete the account.
  ///
  /// In ca, this message translates to:
  /// **'Vols eliminar el compte?'**
  String get profileDeleteAccountTitle;

  /// Text of the first confirmation to delete the account.
  ///
  /// In ca, this message translates to:
  /// **'S’esborraran el teu perfil, els preferits, els plans i tot l’historial. Aquesta acció no es pot desfer.'**
  String get profileDeleteAccountBody;

  /// Button to go to the second confirmation.
  ///
  /// In ca, this message translates to:
  /// **'Continua'**
  String get profileDeleteAccountContinue;

  /// Title of the second confirmation to delete the account.
  ///
  /// In ca, this message translates to:
  /// **'N’estàs segur?'**
  String get profileDeleteAccountConfirmTitle;

  /// No description provided for @deleteAccountWithGoogle.
  ///
  /// In ca, this message translates to:
  /// **'Confirma la identitat amb la contrasenya o amb el compte de Google vinculat. Prem el botó d’eliminació per esborrar definitivament el compte i les dades.'**
  String get deleteAccountWithGoogle;

  /// Text of the second confirmation to delete the account.
  ///
  /// In ca, this message translates to:
  /// **'És l’última confirmació. Escriu la teva contrasenya per eliminar el compte. Un cop eliminat, no podràs recuperar el compte ni les dades.'**
  String get profileDeleteAccountConfirmBody;

  /// Final button to delete the account.
  ///
  /// In ca, this message translates to:
  /// **'Elimina definitivament'**
  String get profileDeleteAccountConfirm;

  /// Notice after deleting the account.
  ///
  /// In ca, this message translates to:
  /// **'S’ha eliminat el compte'**
  String get profileAccountDeleted;

  /// Interface text: profileAccessAccount.
  ///
  /// In ca, this message translates to:
  /// **'Accedeix al teu compte'**
  String get profileAccessAccount;

  /// Interface text: profileSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get profileSignIn;

  /// Interface text: profileRegisterPrompt.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tens compte? Registra’t'**
  String get profileRegisterPrompt;

  /// Interface text: profileChangeUsername.
  ///
  /// In ca, this message translates to:
  /// **'Canvia el nom d’usuari'**
  String get profileChangeUsername;

  /// Interface text: profileUsername.
  ///
  /// In ca, this message translates to:
  /// **'Nom d’usuari'**
  String get profileUsername;

  /// Interface text: profileSave.
  ///
  /// In ca, this message translates to:
  /// **'Desa'**
  String get profileSave;

  /// Interface text: profileConnected.
  ///
  /// In ca, this message translates to:
  /// **'Connectat'**
  String get profileConnected;

  /// Interface text: profileDisconnected.
  ///
  /// In ca, this message translates to:
  /// **'No es pot connectar'**
  String get profileDisconnected;

  /// Interface text: profileServerStatus.
  ///
  /// In ca, this message translates to:
  /// **'estat: {status}'**
  String profileServerStatus(String status);

  /// Interface text: navForYou.
  ///
  /// In ca, this message translates to:
  /// **'Per a tu'**
  String get navForYou;

  /// Interface text: profileChangePhoto.
  ///
  /// In ca, this message translates to:
  /// **'Canvia la foto de perfil'**
  String get profileChangePhoto;

  /// Interface text: profileTakePhoto.
  ///
  /// In ca, this message translates to:
  /// **'Fes una foto'**
  String get profileTakePhoto;

  /// Interface text: profileChoosePhoto.
  ///
  /// In ca, this message translates to:
  /// **'Tria de la galeria'**
  String get profileChoosePhoto;

  /// Interface text: profilePickerError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut obrir la càmera o la galeria'**
  String get profilePickerError;

  /// Interface text: profilePhotoUpdated.
  ///
  /// In ca, this message translates to:
  /// **'Foto de perfil actualitzada'**
  String get profilePhotoUpdated;

  /// Interface text: profileUploadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut pujar la foto'**
  String get profileUploadError;

  /// Interface text: profileCropError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut retallar la imatge'**
  String get profileCropError;

  /// Interface text: profileCropTitle.
  ///
  /// In ca, this message translates to:
  /// **'Retalla la foto'**
  String get profileCropTitle;

  /// Interface text: profileCropInstructions.
  ///
  /// In ca, this message translates to:
  /// **'Mou i amplia la foto perquè quedi dins del quadrat.'**
  String get profileCropInstructions;

  /// Interface text: profileCropCancel.
  ///
  /// In ca, this message translates to:
  /// **'Cancel·la'**
  String get profileCropCancel;

  /// Interface text: profileCropping.
  ///
  /// In ca, this message translates to:
  /// **'Retallant…'**
  String get profileCropping;

  /// Interface text: profileCropDone.
  ///
  /// In ca, this message translates to:
  /// **'Fet'**
  String get profileCropDone;

  /// Interface text: authUsernameRequired.
  ///
  /// In ca, this message translates to:
  /// **'El nom d’usuari és obligatori.'**
  String get authUsernameRequired;

  /// Interface text: authUsernameLength.
  ///
  /// In ca, this message translates to:
  /// **'El nom d’usuari ha de tenir entre 3 i 30 caràcters.'**
  String get authUsernameLength;

  /// Interface text: authUsernameCharacters.
  ///
  /// In ca, this message translates to:
  /// **'Utilitza només lletres, números, punt, guió o guió baix.'**
  String get authUsernameCharacters;

  /// Interface text: authEmailRequired.
  ///
  /// In ca, this message translates to:
  /// **'El correu electrònic és obligatori.'**
  String get authEmailRequired;

  /// Interface text: authEmailInvalid.
  ///
  /// In ca, this message translates to:
  /// **'Introdueix un correu electrònic vàlid.'**
  String get authEmailInvalid;

  /// Interface text: authPasswordRequired.
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya és obligatòria.'**
  String get authPasswordRequired;

  /// Interface text: authPasswordShort.
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya ha de tenir almenys 8 caràcters.'**
  String get authPasswordShort;

  /// Interface text: authPasswordLong.
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya no pot superar els 72 bytes UTF-8.'**
  String get authPasswordLong;

  /// Interface text: authPasswordControls.
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya no pot contenir caràcters de control.'**
  String get authPasswordControls;

  /// Interface text: authPasswordMismatch.
  ///
  /// In ca, this message translates to:
  /// **'Les contrasenyes no coincideixen.'**
  String get authPasswordMismatch;

  /// Interface text: loginPasswordChanged.
  ///
  /// In ca, this message translates to:
  /// **'Contrasenya canviada. Ja pots iniciar sessió amb la nova.'**
  String get loginPasswordChanged;

  /// Interface text: loginSessionSaveError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut desar la sessió de forma segura. Torna-ho a provar.'**
  String get loginSessionSaveError;

  /// Interface text: loginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get loginTitle;

  /// Interface text: loginWelcome.
  ///
  /// In ca, this message translates to:
  /// **'Benvingut/da de nou'**
  String get loginWelcome;

  /// Interface text: loginIntro.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per accedir al teu perfil i les teves preferències.'**
  String get loginIntro;

  /// Interface text: loginEmail.
  ///
  /// In ca, this message translates to:
  /// **'Correu electrònic'**
  String get loginEmail;

  /// Interface text: loginPassword.
  ///
  /// In ca, this message translates to:
  /// **'Contrasenya'**
  String get loginPassword;

  /// Interface text: loginShowPassword.
  ///
  /// In ca, this message translates to:
  /// **'Mostra la contrasenya'**
  String get loginShowPassword;

  /// Interface text: loginHidePassword.
  ///
  /// In ca, this message translates to:
  /// **'Amaga la contrasenya'**
  String get loginHidePassword;

  /// Interface text: loginForgotPassword.
  ///
  /// In ca, this message translates to:
  /// **'He oblidat la contrasenya'**
  String get loginForgotPassword;

  /// Interface text: registerSessionSaveError.
  ///
  /// In ca, this message translates to:
  /// **'El compte s’ha creat, però no s’ha pogut desar la sessió de forma segura. Inicia sessió per continuar.'**
  String get registerSessionSaveError;

  /// Interface text: registerTitle.
  ///
  /// In ca, this message translates to:
  /// **'Crear compte'**
  String get registerTitle;

  /// Interface text: registerWelcome.
  ///
  /// In ca, this message translates to:
  /// **'Uneix-te a Caliu'**
  String get registerWelcome;

  /// Interface text: registerIntro.
  ///
  /// In ca, this message translates to:
  /// **'Crea el teu compte per accedir a les funcionalitats personalitzades.'**
  String get registerIntro;

  /// Interface text: registerUsername.
  ///
  /// In ca, this message translates to:
  /// **'Nom d’usuari'**
  String get registerUsername;

  /// Interface text: registerEmail.
  ///
  /// In ca, this message translates to:
  /// **'Correu electrònic'**
  String get registerEmail;

  /// Interface text: registerPassword.
  ///
  /// In ca, this message translates to:
  /// **'Contrasenya'**
  String get registerPassword;

  /// Interface text: registerPasswordHelp.
  ///
  /// In ca, this message translates to:
  /// **'Mínim 8 caràcters Unicode i màxim 72 bytes UTF-8.'**
  String get registerPasswordHelp;

  /// Interface text: registerShowPassword.
  ///
  /// In ca, this message translates to:
  /// **'Mostra la contrasenya'**
  String get registerShowPassword;

  /// Interface text: registerHidePassword.
  ///
  /// In ca, this message translates to:
  /// **'Amaga la contrasenya'**
  String get registerHidePassword;

  /// Interface text: registerConfirmPassword.
  ///
  /// In ca, this message translates to:
  /// **'Repeteix la contrasenya'**
  String get registerConfirmPassword;

  /// Interface text: passwordResetSendError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut enviar el correu. Torna-ho a provar.'**
  String get passwordResetSendError;

  /// Interface text: passwordResetTitle.
  ///
  /// In ca, this message translates to:
  /// **'He oblidat la contrasenya'**
  String get passwordResetTitle;

  /// Interface text: passwordResetRecover.
  ///
  /// In ca, this message translates to:
  /// **'Recupera el teu compte'**
  String get passwordResetRecover;

  /// Interface text: passwordResetIntro.
  ///
  /// In ca, this message translates to:
  /// **'Escriu el correu del teu compte i t\'enviarem un codi per establir una contrasenya nova.'**
  String get passwordResetIntro;

  /// Interface text: passwordResetEmail.
  ///
  /// In ca, this message translates to:
  /// **'Correu electrònic'**
  String get passwordResetEmail;

  /// Interface text: passwordResetSend.
  ///
  /// In ca, this message translates to:
  /// **'Envia les instruccions'**
  String get passwordResetSend;

  /// Interface text: passwordResetHaveCode.
  ///
  /// In ca, this message translates to:
  /// **'Ja tinc un codi'**
  String get passwordResetHaveCode;

  /// Interface text: passwordResetCheckEmail.
  ///
  /// In ca, this message translates to:
  /// **'Revisa el teu correu'**
  String get passwordResetCheckEmail;

  /// Interface text: passwordResetEmailSent.
  ///
  /// In ca, this message translates to:
  /// **'Si {email} correspon a un compte de Caliu, rebràs un correu amb un codi per canviar la contrasenya. El codi caduca d’aquí a una estona.'**
  String passwordResetEmailSent(String email);

  /// Interface text: passwordResetEnterCode.
  ///
  /// In ca, this message translates to:
  /// **'Introdueix el codi'**
  String get passwordResetEnterCode;

  /// Interface text: passwordResetResend.
  ///
  /// In ca, this message translates to:
  /// **'No l\'he rebut: torna a enviar'**
  String get passwordResetResend;

  /// Interface text: passwordResetChangeError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut canviar la contrasenya. Torna-ho a provar.'**
  String get passwordResetChangeError;

  /// Interface text: newPasswordTitle.
  ///
  /// In ca, this message translates to:
  /// **'Nova contrasenya'**
  String get newPasswordTitle;

  /// Interface text: newPasswordIntro.
  ///
  /// In ca, this message translates to:
  /// **'Escriu el codi que t\'hem enviat per correu i la contrasenya nova.'**
  String get newPasswordIntro;

  /// Interface text: newPasswordCode.
  ///
  /// In ca, this message translates to:
  /// **'Codi del correu'**
  String get newPasswordCode;

  /// Interface text: newPasswordCodeRequired.
  ///
  /// In ca, this message translates to:
  /// **'Escriu el codi del correu.'**
  String get newPasswordCodeRequired;

  /// Interface text: newPasswordLabel.
  ///
  /// In ca, this message translates to:
  /// **'Contrasenya nova'**
  String get newPasswordLabel;

  /// Interface text: newPasswordShow.
  ///
  /// In ca, this message translates to:
  /// **'Mostra la contrasenya'**
  String get newPasswordShow;

  /// Interface text: newPasswordHide.
  ///
  /// In ca, this message translates to:
  /// **'Amaga la contrasenya'**
  String get newPasswordHide;

  /// Interface text: newPasswordConfirm.
  ///
  /// In ca, this message translates to:
  /// **'Repeteix la contrasenya nova'**
  String get newPasswordConfirm;

  /// Interface text: newPasswordSave.
  ///
  /// In ca, this message translates to:
  /// **'Canvia la contrasenya'**
  String get newPasswordSave;

  /// Interface text: eventDatePending.
  ///
  /// In ca, this message translates to:
  /// **'Data per confirmar'**
  String get eventDatePending;

  /// Interface text: eventToday.
  ///
  /// In ca, this message translates to:
  /// **'Avui'**
  String get eventToday;

  /// Interface text: eventTomorrow.
  ///
  /// In ca, this message translates to:
  /// **'Demà'**
  String get eventTomorrow;

  /// Interface text: eventUntil.
  ///
  /// In ca, this message translates to:
  /// **'Fins al {date}'**
  String eventUntil(String date);

  /// Interface text: eventDateTime.
  ///
  /// In ca, this message translates to:
  /// **'{date} · {time} h'**
  String eventDateTime(String date, String time);

  /// Interface text: eventKilometers.
  ///
  /// In ca, this message translates to:
  /// **'{distance} km'**
  String eventKilometers(String distance);

  /// Interface text: eventFree.
  ///
  /// In ca, this message translates to:
  /// **'Gratuït'**
  String get eventFree;

  /// Interface text: eventLoadError.
  ///
  /// In ca, this message translates to:
  /// **'Error carregant l\'esdeveniment'**
  String get eventLoadError;

  /// Interface text: eventInvalidOfficialUrl.
  ///
  /// In ca, this message translates to:
  /// **'L’enllaç oficial no és vàlid'**
  String get eventInvalidOfficialUrl;

  /// Interface text: eventOpenUrlError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut obrir l’enllaç'**
  String get eventOpenUrlError;

  /// Interface text: eventLocationUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'La ubicació de l’esdeveniment no està disponible'**
  String get eventLocationUnavailable;

  /// Interface text: eventRouteError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut obrir la ruta a Google Maps'**
  String get eventRouteError;

  /// Interface text: eventRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get eventRetry;

  /// Interface text: eventShare.
  ///
  /// In ca, this message translates to:
  /// **'Compartir'**
  String get eventShare;

  /// Date label in the shared text of an event.
  ///
  /// In ca, this message translates to:
  /// **'Data'**
  String get eventShareDate;

  /// Place label in the shared text of an event.
  ///
  /// In ca, this message translates to:
  /// **'Lloc'**
  String get eventSharePlace;

  /// Notice when the device share menu fails.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut compartir l’esdeveniment. Torna-ho a provar.'**
  String get eventShareError;

  /// Interface text: eventCalendarError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut obrir Google Calendar'**
  String get eventCalendarError;

  /// Interface text: eventAddToCalendar.
  ///
  /// In ca, this message translates to:
  /// **'Afegir al calendari'**
  String get eventAddToCalendar;

  /// Interface text: eventShowOnMap.
  ///
  /// In ca, this message translates to:
  /// **'Veure al mapa'**
  String get eventShowOnMap;

  /// Interface text: eventAbout.
  ///
  /// In ca, this message translates to:
  /// **'SOBRE L\'ESDEVENIMENT'**
  String get eventAbout;

  /// Interface text: eventOfficialWebsite.
  ///
  /// In ca, this message translates to:
  /// **'Web oficial'**
  String get eventOfficialWebsite;

  /// Interface text: eventDirections.
  ///
  /// In ca, this message translates to:
  /// **'Veure ruta'**
  String get eventDirections;

  /// Interface text: eventViewDetails.
  ///
  /// In ca, this message translates to:
  /// **'Veure fitxa'**
  String get eventViewDetails;

  /// Interface text: mapRationaleTitle.
  ///
  /// In ca, this message translates to:
  /// **'Ubicació'**
  String get mapRationaleTitle;

  /// Interface text: mapRationaleBody.
  ///
  /// In ca, this message translates to:
  /// **'Caliu fa servir la teva ubicació per centrar el mapa i mostrar-te esdeveniments a prop. No la compartim amb tercers.'**
  String get mapRationaleBody;

  /// Interface text: mapRationaleContinue.
  ///
  /// In ca, this message translates to:
  /// **'Continuar'**
  String get mapRationaleContinue;

  /// Interface text: mapRationaleNotNow.
  ///
  /// In ca, this message translates to:
  /// **'Ara no'**
  String get mapRationaleNotNow;

  /// Interface text: mapBannerDenied.
  ///
  /// In ca, this message translates to:
  /// **'Sense ubicació: explora Catalunya o cerca per comarca i municipi.'**
  String get mapBannerDenied;

  /// Interface text: mapBannerDeniedForever.
  ///
  /// In ca, this message translates to:
  /// **'Permís d\'ubicació bloquejat. Obre la configuració per activar-lo.'**
  String get mapBannerDeniedForever;

  /// Interface text: mapBannerServiceOff.
  ///
  /// In ca, this message translates to:
  /// **'Els serveis d\'ubicació estan desactivats.'**
  String get mapBannerServiceOff;

  /// Interface text: mapBannerGpsFailed.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut obtenir el GPS.'**
  String get mapBannerGpsFailed;

  /// Interface text: mapSettings.
  ///
  /// In ca, this message translates to:
  /// **'Configuració'**
  String get mapSettings;

  /// Interface text: mapRetry.
  ///
  /// In ca, this message translates to:
  /// **'Reintentar'**
  String get mapRetry;

  /// Interface text: mapOpenSettingsTitle.
  ///
  /// In ca, this message translates to:
  /// **'Permís d\'ubicació'**
  String get mapOpenSettingsTitle;

  /// Interface text: mapOpenSettingsBody.
  ///
  /// In ca, this message translates to:
  /// **'Has bloquejat l\'accés a la ubicació. Sense aquest permís no podem centrar el mapa a la teva posició.\n\nVols obrir la configuració de l\'app per activar-lo?'**
  String get mapOpenSettingsBody;

  /// Interface text: mapOpenSettingsConfirm.
  ///
  /// In ca, this message translates to:
  /// **'Obrir configuració'**
  String get mapOpenSettingsConfirm;

  /// Interface text: locationHelpTitle.
  ///
  /// In ca, this message translates to:
  /// **'Activa la ubicació al navegador'**
  String get locationHelpTitle;

  /// Interface text: locationHelpBody.
  ///
  /// In ca, this message translates to:
  /// **'Des del navegador, Caliu no pot obrir la configuració del mòbil. Per activar la ubicació:\n\n• iPhone: Configuració › Privadesa i seguretat › Localització. Activa-la i, a la llista, toca el navegador (Llocs web de Safari o Chrome) i tria «Mentre s\'utilitza l\'app». Si encara no funciona, a Safari: Configuració › Apps › Safari › Ubicació › Preguntar.\n\nA Safari, obre Caliu i toca Menú de pàgina › Configuració del lloc web › Ubicació. Tria «Preguntar» o «Permetre».\n\n• Android: toca la icona de l\'esquerra de l\'adreça › Permisos › Ubicació › Permet.\n\n• Ordinador: fes clic a la icona de l\'esquerra de l\'adreça i permet la ubicació.\n\nDesprés, torna a carregar la pàgina.'**
  String get locationHelpBody;

  /// Interface text: locationAppTitle.
  ///
  /// In ca, this message translates to:
  /// **'Activa la ubicació per a Caliu'**
  String get locationAppTitle;

  /// Interface text: locationAppBody.
  ///
  /// In ca, this message translates to:
  /// **'Android › Configuració › Aplicacions › Caliu › Permisos › Ubicació › Permet mentre s’utilitza l’app.\n\niPhone › Configuració › Privadesa i seguretat › Localització › Caliu › Mentre s’utilitza l’app.\n\nTorna a Caliu i prova-ho de nou.'**
  String get locationAppBody;

  /// Interface text: locationHelpOk.
  ///
  /// In ca, this message translates to:
  /// **'Entesos'**
  String get locationHelpOk;

  /// Interface text: mapComarcaLabel.
  ///
  /// In ca, this message translates to:
  /// **'Comarca'**
  String get mapComarcaLabel;

  /// Interface text: mapLocalityHint.
  ///
  /// In ca, this message translates to:
  /// **'Comarca o municipi'**
  String get mapLocalityHint;

  /// Interface text: mapMunicipalityLabel.
  ///
  /// In ca, this message translates to:
  /// **'Municipi'**
  String get mapMunicipalityLabel;

  /// Interface text: mapAllComarques.
  ///
  /// In ca, this message translates to:
  /// **'Totes les comarques'**
  String get mapAllComarques;

  /// Interface text: mapAllMunicipalities.
  ///
  /// In ca, this message translates to:
  /// **'Tots els municipis'**
  String get mapAllMunicipalities;

  /// Interface text: mapLocationsLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les comarques i els municipis.'**
  String get mapLocationsLoadError;

  /// Interface text: mapNoEventsForPlace.
  ///
  /// In ca, this message translates to:
  /// **'No hi ha esdeveniments en aquesta localitat.'**
  String get mapNoEventsForPlace;

  /// Empty map state when there are events but none has coordinates.
  ///
  /// In ca, this message translates to:
  /// **'Els esdeveniments d\'aquesta localitat no tenen coordenades per mostrar-los al mapa.'**
  String get mapNoCoordinatesForPlace;

  /// Interface text: mapEventsLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els esdeveniments.'**
  String get mapEventsLoadError;

  /// Interface text: mapNoEventsInRadius.
  ///
  /// In ca, this message translates to:
  /// **'Cap esdeveniment amb ubicació en aquest radi.'**
  String get mapNoEventsInRadius;

  /// Interface text: mapOpenMapsError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut obrir Google Maps'**
  String get mapOpenMapsError;

  /// Interface text: mapTitle.
  ///
  /// In ca, this message translates to:
  /// **'Mapa'**
  String get mapTitle;

  /// Interface text: mapRecenter.
  ///
  /// In ca, this message translates to:
  /// **'Centrar a la meva ubicació'**
  String get mapRecenter;

  /// Interface text: mapEnableLocation.
  ///
  /// In ca, this message translates to:
  /// **'Activar ubicació'**
  String get mapEnableLocation;

  /// Interface text: mapSearch.
  ///
  /// In ca, this message translates to:
  /// **'Cerca'**
  String get mapSearch;

  /// Interface text: mapRefresh.
  ///
  /// In ca, this message translates to:
  /// **'Actualitzar'**
  String get mapRefresh;

  /// Interface text: mapOpenInMaps.
  ///
  /// In ca, this message translates to:
  /// **'Obrir a Google Maps ↗'**
  String get mapOpenInMaps;

  /// Interface text: searchLoadError.
  ///
  /// In ca, this message translates to:
  /// **'Error cercant esdeveniments'**
  String get searchLoadError;

  /// Interface text: searchLocationsError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar les comarques i els municipis.'**
  String get searchLocationsError;

  /// Interface text: searchFilter.
  ///
  /// In ca, this message translates to:
  /// **'Filtrar'**
  String get searchFilter;

  /// Interface text: searchCloseFilters.
  ///
  /// In ca, this message translates to:
  /// **'Tancar filtres'**
  String get searchCloseFilters;

  /// Interface text: searchReset.
  ///
  /// In ca, this message translates to:
  /// **'Restablir tot'**
  String get searchReset;

  /// Interface text: searchHint.
  ///
  /// In ca, this message translates to:
  /// **'Cerca esdeveniments, llocs…'**
  String get searchHint;

  /// Interface text: searchClear.
  ///
  /// In ca, this message translates to:
  /// **'Esborrar cerca'**
  String get searchClear;

  /// Interface text: searchCategories.
  ///
  /// In ca, this message translates to:
  /// **'CATEGORIES'**
  String get searchCategories;

  /// Interface text: searchAllCounties.
  ///
  /// In ca, this message translates to:
  /// **'Totes les comarques'**
  String get searchAllCounties;

  /// Interface text: searchAllMunicipalities.
  ///
  /// In ca, this message translates to:
  /// **'Tots els municipis'**
  String get searchAllMunicipalities;

  /// Interface text: searchCounty.
  ///
  /// In ca, this message translates to:
  /// **'Comarca'**
  String get searchCounty;

  /// Interface text: searchMunicipality.
  ///
  /// In ca, this message translates to:
  /// **'Municipi'**
  String get searchMunicipality;

  /// Interface text: searchNoLocations.
  ///
  /// In ca, this message translates to:
  /// **'No hi ha localitats disponibles.'**
  String get searchNoLocations;

  /// Interface text: searchReloadLocations.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a carregar localitats'**
  String get searchReloadLocations;

  /// Interface text: searchPrice.
  ///
  /// In ca, this message translates to:
  /// **'PREU'**
  String get searchPrice;

  /// Interface text: searchAnyPrice.
  ///
  /// In ca, this message translates to:
  /// **'Tots'**
  String get searchAnyPrice;

  /// Interface text: searchFree.
  ///
  /// In ca, this message translates to:
  /// **'Gratuïts'**
  String get searchFree;

  /// Interface text: searchPaid.
  ///
  /// In ca, this message translates to:
  /// **'De pagament'**
  String get searchPaid;

  /// Interface text: searchDateTime.
  ///
  /// In ca, this message translates to:
  /// **'DATA I HORA'**
  String get searchDateTime;

  /// Interface text: searchCounting.
  ///
  /// In ca, this message translates to:
  /// **'Comptant…'**
  String get searchCounting;

  /// Interface text: searchUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'No disponible'**
  String get searchUnavailable;

  /// Interface text: searchApply.
  ///
  /// In ca, this message translates to:
  /// **'Aplicar filtres'**
  String get searchApply;

  /// Interface text: searchRadius.
  ///
  /// In ca, this message translates to:
  /// **'RADI DE DISTÀNCIA'**
  String get searchRadius;

  /// Interface text: searchLocating.
  ///
  /// In ca, this message translates to:
  /// **'Obtenint ubicació…'**
  String get searchLocating;

  /// Interface text: searchRemoveRadius.
  ///
  /// In ca, this message translates to:
  /// **'Treure radi'**
  String get searchRemoveRadius;

  /// Interface text: searchTitle.
  ///
  /// In ca, this message translates to:
  /// **'Cerca'**
  String get searchTitle;

  /// Interface text: searchFilters.
  ///
  /// In ca, this message translates to:
  /// **'Filtres'**
  String get searchFilters;

  /// Interface text: searchSearching.
  ///
  /// In ca, this message translates to:
  /// **'Cercant…'**
  String get searchSearching;

  /// Interface text: searchSubmit.
  ///
  /// In ca, this message translates to:
  /// **'Cercar'**
  String get searchSubmit;

  /// Interface text: searchRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get searchRetry;

  /// Interface text: searchEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Cap esdeveniment amb aquests criteris'**
  String get searchEmpty;

  /// Interface text: searchEventCount.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{{count} esdeveniment} other{{count} esdeveniments}}'**
  String searchEventCount(int count);

  /// Interface text: searchToday.
  ///
  /// In ca, this message translates to:
  /// **'Avui'**
  String get searchToday;

  /// Interface text: searchTomorrow.
  ///
  /// In ca, this message translates to:
  /// **'Demà'**
  String get searchTomorrow;

  /// Interface text: searchWeekend.
  ///
  /// In ca, this message translates to:
  /// **'Cap de setmana'**
  String get searchWeekend;

  /// Interface text: searchLocationRequired.
  ///
  /// In ca, this message translates to:
  /// **'No podem aplicar el radi sense la teva ubicació. Activa-la i torna-ho a provar.'**
  String get searchLocationRequired;

  /// Interface text: searchCountError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut calcular el recompte.'**
  String get searchCountError;

  /// Interface text: preferencesLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar les categories o preferències. Torna-ho a provar.'**
  String get preferencesLoadError;

  /// Interface text: preferencesSaveError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut desar les preferències. Torna-ho a provar.'**
  String get preferencesSaveError;

  /// Interface text: preferencesTitle.
  ///
  /// In ca, this message translates to:
  /// **'Preferències culturals'**
  String get preferencesTitle;

  /// Interface text: preferencesRetry.
  ///
  /// In ca, this message translates to:
  /// **'Torna-ho a provar'**
  String get preferencesRetry;

  /// Interface text: preferencesRadius.
  ///
  /// In ca, this message translates to:
  /// **'Radi d’activitat'**
  String get preferencesRadius;

  /// Interface text: preferencesRadiusDescription.
  ///
  /// In ca, this message translates to:
  /// **'El mapa i la cerca mostraran els esdeveniments a menys de {distance} km de la teva ubicació.'**
  String preferencesRadiusDescription(String distance);

  /// Interface text: preferencesNoDistanceLimit.
  ///
  /// In ca, this message translates to:
  /// **'Sense límit de distància.'**
  String get preferencesNoDistanceLimit;

  /// Interface text: preferencesNoCategories.
  ///
  /// In ca, this message translates to:
  /// **'Ara mateix no hi ha categories disponibles.'**
  String get preferencesNoCategories;

  /// Interface text: preferencesChooseCategories.
  ///
  /// In ca, this message translates to:
  /// **'Tria les categories que t’interessen'**
  String get preferencesChooseCategories;

  /// Interface text: preferencesSave.
  ///
  /// In ca, this message translates to:
  /// **'Desa preferències'**
  String get preferencesSave;

  /// Interface text: publicSharedEvents.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, =0{Cap acte compartit} one{1 acte compartit} other{{count} actes compartits}}'**
  String publicSharedEvents(int count);

  /// Interface text: publicFollowersNoun.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{seguidor} other{seguidors}}'**
  String publicFollowersNoun(int count);

  /// Interface text: publicFollowingNoun.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{seguit} other{seguits}}'**
  String publicFollowingNoun(int count);

  /// Interface text: publicLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar el perfil'**
  String get publicLoadError;

  /// Interface text: publicFollowError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut actualitzar el seguiment'**
  String get publicFollowError;

  /// Interface text: publicUnfollowed.
  ///
  /// In ca, this message translates to:
  /// **'Has deixat de seguir {username}'**
  String publicUnfollowed(String username);

  /// Interface text: publicFollowed.
  ///
  /// In ca, this message translates to:
  /// **'Ara segueixes {username}'**
  String publicFollowed(String username);

  /// Interface text: publicLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure perfils d\'altres usuaris.'**
  String get publicLoginNotice;

  /// Interface text: publicLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure perfils d\'altres usuaris'**
  String get publicLoginTitle;

  /// Interface text: publicSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get publicSignIn;

  /// Interface text: publicNotFound.
  ///
  /// In ca, this message translates to:
  /// **'Aquest usuari no existeix'**
  String get publicNotFound;

  /// Interface text: publicNotFoundBody.
  ///
  /// In ca, this message translates to:
  /// **'Potser ha canviat de nom o ha eliminat el compte. Comprova l\'enllaç i torna-ho a provar.'**
  String get publicNotFoundBody;

  /// Interface text: publicRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get publicRetry;

  /// Interface text: publicSharedEventsHelp.
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniments als quals heu anat tots dos'**
  String get publicSharedEventsHelp;

  /// Interface text: publicFollowing.
  ///
  /// In ca, this message translates to:
  /// **'Seguint'**
  String get publicFollowing;

  /// Interface text: publicFollow.
  ///
  /// In ca, this message translates to:
  /// **'Seguir'**
  String get publicFollow;

  /// Interface text: followListCount.
  ///
  /// In ca, this message translates to:
  /// **'{label} · {count}'**
  String followListCount(String label, int count);

  /// Interface text: followListLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les llistes'**
  String get followListLoadError;

  /// Interface text: followListFollowers.
  ///
  /// In ca, this message translates to:
  /// **'Seguidors'**
  String get followListFollowers;

  /// Interface text: followListFollowing.
  ///
  /// In ca, this message translates to:
  /// **'Seguits'**
  String get followListFollowing;

  /// Interface text: followListRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get followListRetry;

  /// Interface text: followListNoFollowers.
  ///
  /// In ca, this message translates to:
  /// **'Encara no té seguidors'**
  String get followListNoFollowers;

  /// Interface text: followListNoFollowing.
  ///
  /// In ca, this message translates to:
  /// **'Encara no segueix ningú'**
  String get followListNoFollowing;

  /// Interface text: followListYouFollow.
  ///
  /// In ca, this message translates to:
  /// **'El segueixes'**
  String get followListYouFollow;

  /// Interface text: achievementsUnlocked.
  ///
  /// In ca, this message translates to:
  /// **'Aconseguida'**
  String get achievementsUnlocked;

  /// Interface text: achievementsFraction.
  ///
  /// In ca, this message translates to:
  /// **'{progress}/{target}'**
  String achievementsFraction(int progress, int target);

  /// Interface text: achievementsLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els assoliments'**
  String get achievementsLoadError;

  /// Interface text: achievementsLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure els teus assoliments.'**
  String get achievementsLoginNotice;

  /// Interface text: achievementsTitle.
  ///
  /// In ca, this message translates to:
  /// **'Assoliments'**
  String get achievementsTitle;

  /// Interface text: achievementsLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure els teus assoliments'**
  String get achievementsLoginTitle;

  /// Interface text: achievementsSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get achievementsSignIn;

  /// Interface text: achievementsRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get achievementsRetry;

  /// Button to reload the achievements progress (task #251).
  ///
  /// In ca, this message translates to:
  /// **'Actualitza'**
  String get achievementsRefresh;

  /// Interface text: achievementsEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no hi ha assoliments disponibles'**
  String get achievementsEmpty;

  /// Interface text: achievementsCollection.
  ///
  /// In ca, this message translates to:
  /// **'{unlocked} de {total, plural, one{{total} medalla} other{{total} medalles}}'**
  String achievementsCollection(int unlocked, int total);

  /// Interface text: achievementsComplete.
  ///
  /// In ca, this message translates to:
  /// **'Has completat la col·lecció!'**
  String get achievementsComplete;

  /// Interface text: achievementsKeepGoing.
  ///
  /// In ca, this message translates to:
  /// **'Continua participant per completar la col·lecció.'**
  String get achievementsKeepGoing;

  /// Interface text: achievementsMedalUnlocked.
  ///
  /// In ca, this message translates to:
  /// **'Medalla aconseguida'**
  String get achievementsMedalUnlocked;

  /// Interface text: achievementsMedalLocked.
  ///
  /// In ca, this message translates to:
  /// **'Medalla bloquejada'**
  String get achievementsMedalLocked;

  /// Interface text: achievementsUnlockedExclamation.
  ///
  /// In ca, this message translates to:
  /// **'Aconseguida!'**
  String get achievementsUnlockedExclamation;

  /// Interface text: achievementsProgress.
  ///
  /// In ca, this message translates to:
  /// **'Progrés: {progress} de {target}'**
  String achievementsProgress(int progress, int target);

  /// Interface text: activityToday.
  ///
  /// In ca, this message translates to:
  /// **'avui'**
  String get activityToday;

  /// Interface text: activityYesterday.
  ///
  /// In ca, this message translates to:
  /// **'ahir'**
  String get activityYesterday;

  /// Interface text: activityDaysAgo.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{fa 1 dia} other{fa {count} dies}}'**
  String activityDaysAgo(int count);

  /// Interface text: activityRecentPeriod.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{Darrer mes} other{Darrers {count} mesos}}'**
  String activityRecentPeriod(int count);

  /// Interface text: activityLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'activitat'**
  String get activityLoadError;

  /// Interface text: activityLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure la teva activitat.'**
  String get activityLoginNotice;

  /// Interface text: activityLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure la teva activitat'**
  String get activityLoginTitle;

  /// Interface text: activitySignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get activitySignIn;

  /// Interface text: activityRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get activityRetry;

  /// Interface text: activityEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no hi ha activitat'**
  String get activityEmpty;

  /// Interface text: activityEmptyBody.
  ///
  /// In ca, this message translates to:
  /// **'Aquí veuràs els esdeveniments als quals assisteixis.'**
  String get activityEmptyBody;

  /// Interface text: activityNoRecent.
  ///
  /// In ca, this message translates to:
  /// **'Cap assistència en aquest període.'**
  String get activityNoRecent;

  /// Interface text: activityOlder.
  ///
  /// In ca, this message translates to:
  /// **'Anteriors'**
  String get activityOlder;

  /// Interface text: activitySectionCount.
  ///
  /// In ca, this message translates to:
  /// **'{title} · {count}'**
  String activitySectionCount(String title, int count);

  /// Interface text: activityAttendedWhen.
  ///
  /// In ca, this message translates to:
  /// **'Has assistit a · {when}'**
  String activityAttendedWhen(String when);

  /// Interface text: attendedYearCount.
  ///
  /// In ca, this message translates to:
  /// **'{year} · {count, plural, one{{count} esdeveniment} other{{count} esdeveniments}}'**
  String attendedYearCount(String year, int count);

  /// Interface text: attendedLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'historial'**
  String get attendedLoadError;

  /// Interface text: attendedLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure el teu historial.'**
  String get attendedLoginNotice;

  /// Interface text: attendedLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure el teu historial'**
  String get attendedLoginTitle;

  /// Interface text: attendedSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get attendedSignIn;

  /// Interface text: attendedRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get attendedRetry;

  /// Interface text: attendedEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no has assistit a cap esdeveniment'**
  String get attendedEmpty;

  /// Interface text: attendedEmptyBody.
  ///
  /// In ca, this message translates to:
  /// **'Quan assisteixis a exposicions, fires o concerts, els trobaràs aquí per recordar-los.'**
  String get attendedEmptyBody;

  /// Interface text: favoritesRemoveError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut treure dels preferits'**
  String get favoritesRemoveError;

  /// Interface text: favoritesRestoreError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut tornar a afegir als preferits'**
  String get favoritesRestoreError;

  /// Interface text: favoritesRemoved.
  ///
  /// In ca, this message translates to:
  /// **'\"{title}\" eliminat de preferits'**
  String favoritesRemoved(String title);

  /// Interface text: favoritesUndo.
  ///
  /// In ca, this message translates to:
  /// **'Desfer'**
  String get favoritesUndo;

  /// Interface text: favoritesLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure els teus preferits'**
  String get favoritesLoginTitle;

  /// Interface text: favoritesSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get favoritesSignIn;

  /// Interface text: favoritesRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get favoritesRetry;

  /// Interface text: favoritesEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tens preferits'**
  String get favoritesEmpty;

  /// Interface text: favoritesEmptyBody.
  ///
  /// In ca, this message translates to:
  /// **'Toca el cor d\'un esdeveniment per guardar-lo aquí i trobar-lo fàcilment.'**
  String get favoritesEmptyBody;

  /// Interface text: favoritesRemove.
  ///
  /// In ca, this message translates to:
  /// **'Treure'**
  String get favoritesRemove;

  /// Interface text: favoritesLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per guardar els teus preferits.'**
  String get favoritesLoginNotice;

  /// Interface text: favoritesLoginDialogTitle.
  ///
  /// In ca, this message translates to:
  /// **'Guarda els teus preferits'**
  String get favoritesLoginDialogTitle;

  /// Interface text: favoritesLoginDialogBody.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per guardar esdeveniments a Preferits i trobar-los des de qualsevol dispositiu.'**
  String get favoritesLoginDialogBody;

  /// Interface text: favoritesNotNow.
  ///
  /// In ca, this message translates to:
  /// **'Ara no'**
  String get favoritesNotNow;

  /// Interface text: favoritesLoginAction.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get favoritesLoginAction;

  /// Interface text: favoritesUpdateError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut actualitzar els preferits'**
  String get favoritesUpdateError;

  /// Interface text: favoritesSaved.
  ///
  /// In ca, this message translates to:
  /// **'Desat'**
  String get favoritesSaved;

  /// Interface text: favoritesSave.
  ///
  /// In ca, this message translates to:
  /// **'Desar'**
  String get favoritesSave;

  /// Interface text: favoritesRemoveTooltip.
  ///
  /// In ca, this message translates to:
  /// **'Treure de preferits'**
  String get favoritesRemoveTooltip;

  /// Interface text: favoritesAddTooltip.
  ///
  /// In ca, this message translates to:
  /// **'Afegir a preferits'**
  String get favoritesAddTooltip;

  /// Interface text: favoritesAdded.
  ///
  /// In ca, this message translates to:
  /// **'Afegit a preferits'**
  String get favoritesAdded;

  /// Interface text: alertsUpdateError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut actualitzar les alertes'**
  String get alertsUpdateError;

  /// Interface text: alertsMute.
  ///
  /// In ca, this message translates to:
  /// **'Silenciar alertes'**
  String get alertsMute;

  /// Interface text: alertsEnable.
  ///
  /// In ca, this message translates to:
  /// **'Activar alertes'**
  String get alertsEnable;

  /// Interface text: alertsEnabledFor.
  ///
  /// In ca, this message translates to:
  /// **'Alertes activades per a \"{title}\"'**
  String alertsEnabledFor(String title);

  /// Interface text: alertsMutedFor.
  ///
  /// In ca, this message translates to:
  /// **'Alertes silenciades per a \"{title}\"'**
  String alertsMutedFor(String title);

  /// Interface text: publicViewProfile.
  ///
  /// In ca, this message translates to:
  /// **'Veure el perfil de {username}'**
  String publicViewProfile(String username);

  /// Interface text: recommendationsLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les recomanacions. Torna-ho a provar.'**
  String get recommendationsLoadError;

  /// Interface text: recommendationsLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure les teves recomanacions.'**
  String get recommendationsLoginNotice;

  /// Interface text: recommendationsTitle.
  ///
  /// In ca, this message translates to:
  /// **'Per a tu'**
  String get recommendationsTitle;

  /// Interface text: recommendationsLoading.
  ///
  /// In ca, this message translates to:
  /// **'Carregant recomanacions…'**
  String get recommendationsLoading;

  /// Interface text: recommendationsRefresh.
  ///
  /// In ca, this message translates to:
  /// **'Actualitzar'**
  String get recommendationsRefresh;

  /// Interface text: recommendationsLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure recomanacions per a tu'**
  String get recommendationsLoginTitle;

  /// Interface text: recommendationsLoginBody.
  ///
  /// In ca, this message translates to:
  /// **'Les fem a partir dels teus preferits, les teves preferències i la teva ubicació.'**
  String get recommendationsLoginBody;

  /// Interface text: recommendationsSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get recommendationsSignIn;

  /// Interface text: recommendationsRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get recommendationsRetry;

  /// Interface text: recommendationsEmptyRadius.
  ///
  /// In ca, this message translates to:
  /// **'No hi ha recomanacions dins del teu radi d\'activitat'**
  String get recommendationsEmptyRadius;

  /// Interface text: recommendationsEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tenim recomanacions per a tu'**
  String get recommendationsEmpty;

  /// Interface text: recommendationsExpandRadius.
  ///
  /// In ca, this message translates to:
  /// **'Pots ampliar el radi a Perfil → Preferències.'**
  String get recommendationsExpandRadius;

  /// Interface text: recommendationsChoosePreferences.
  ///
  /// In ca, this message translates to:
  /// **'Marca alguns esdeveniments com a preferits o tria les teves categories a Perfil → Preferències.'**
  String get recommendationsChoosePreferences;

  /// Interface text: recommendationsCount.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{{count} recomanació} other{{count} recomanacions}}'**
  String recommendationsCount(int count);

  /// Interface text: homeForYou.
  ///
  /// In ca, this message translates to:
  /// **'PER A TU'**
  String get homeForYou;

  /// Interface text: homeRecommendations.
  ///
  /// In ca, this message translates to:
  /// **'Recomanacions'**
  String get homeRecommendations;

  /// Interface text: homeSeeAll.
  ///
  /// In ca, this message translates to:
  /// **'Veure tot'**
  String get homeSeeAll;

  /// Interface text: homeSeeAllRecommendations.
  ///
  /// In ca, this message translates to:
  /// **'Veure totes les recomanacions'**
  String get homeSeeAllRecommendations;

  /// Interface text: chatSuggestionToday.
  ///
  /// In ca, this message translates to:
  /// **'Què puc fer avui a Barcelona?'**
  String get chatSuggestionToday;

  /// Interface text: chatSuggestionFamily.
  ///
  /// In ca, this message translates to:
  /// **'Plans amb nens aquest cap de setmana'**
  String get chatSuggestionFamily;

  /// Interface text: chatSuggestionConcerts.
  ///
  /// In ca, this message translates to:
  /// **'Concerts gratuïts aquesta setmana'**
  String get chatSuggestionConcerts;

  /// Interface text: chatNewSaved.
  ///
  /// In ca, this message translates to:
  /// **'Conversa nova. L\'anterior és a l\'historial.'**
  String get chatNewSaved;

  /// Interface text: chatNewNotSaved.
  ///
  /// In ca, this message translates to:
  /// **'Conversa nova. L\'anterior no s\'ha pogut desar a l\'historial.'**
  String get chatNewNotSaved;

  /// Interface text: chatTitle.
  ///
  /// In ca, this message translates to:
  /// **'Assistent Caliu'**
  String get chatTitle;

  /// Interface text: chatHistory.
  ///
  /// In ca, this message translates to:
  /// **'Historial de converses'**
  String get chatHistory;

  /// Interface text: chatNewConversation.
  ///
  /// In ca, this message translates to:
  /// **'Nova conversa'**
  String get chatNewConversation;

  /// Interface text: chatWelcome.
  ///
  /// In ca, this message translates to:
  /// **'Hola! Sóc l\'assistent de Caliu'**
  String get chatWelcome;

  /// Interface text: chatIntro.
  ///
  /// In ca, this message translates to:
  /// **'Pregunta\'m què fer, on i quan, i et proposaré plans culturals.'**
  String get chatIntro;

  /// Interface text: chatLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per parlar amb l\'assistent'**
  String get chatLoginTitle;

  /// Interface text: chatSignIn.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get chatSignIn;

  /// Interface text: chatClose.
  ///
  /// In ca, this message translates to:
  /// **'Tancar'**
  String get chatClose;

  /// Interface text: chatInputHint.
  ///
  /// In ca, this message translates to:
  /// **'Pregunta què fer, on i quan…'**
  String get chatInputHint;

  /// Interface text: chatSend.
  ///
  /// In ca, this message translates to:
  /// **'Enviar'**
  String get chatSend;

  /// Interface text: chatCharacterCount.
  ///
  /// In ca, this message translates to:
  /// **'{current}/{maximum}'**
  String chatCharacterCount(int current, int maximum);

  /// Interface text: chatHistoryUnexpectedError.
  ///
  /// In ca, this message translates to:
  /// **'S\'ha produït un error inesperat. Torna-ho a provar.'**
  String get chatHistoryUnexpectedError;

  /// Interface text: chatHistoryTitle.
  ///
  /// In ca, this message translates to:
  /// **'Historial de converses'**
  String get chatHistoryTitle;

  /// Interface text: chatHistoryLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'historial'**
  String get chatHistoryLoadError;

  /// Interface text: chatHistoryRetry.
  ///
  /// In ca, this message translates to:
  /// **'Torna-ho a provar'**
  String get chatHistoryRetry;

  /// Interface text: chatHistoryEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tens cap conversa'**
  String get chatHistoryEmpty;

  /// Interface text: chatHistoryEmptyBody.
  ///
  /// In ca, this message translates to:
  /// **'Quan facis una pregunta a l\'assistent, la conversa apareixerà aquí perquè la puguis tornar a obrir.'**
  String get chatHistoryEmptyBody;

  /// Interface text: chatHistoryCurrent.
  ///
  /// In ca, this message translates to:
  /// **'Conversa actual'**
  String get chatHistoryCurrent;

  /// Interface text: chatDatePassed.
  ///
  /// In ca, this message translates to:
  /// **'Data ja passada'**
  String get chatDatePassed;

  /// Interface text: chatWeekend.
  ///
  /// In ca, this message translates to:
  /// **'Cap de setmana'**
  String get chatWeekend;

  /// Interface text: chatDateRange.
  ///
  /// In ca, this message translates to:
  /// **'Del {start} al {end}'**
  String chatDateRange(String start, String end);

  /// Interface text: chatFree.
  ///
  /// In ca, this message translates to:
  /// **'Gratuït'**
  String get chatFree;

  /// Interface text: chatPriceUpTo.
  ///
  /// In ca, this message translates to:
  /// **'Fins a {amount} €'**
  String chatPriceUpTo(String amount);

  /// Interface text: chatMorning.
  ///
  /// In ca, this message translates to:
  /// **'Matí'**
  String get chatMorning;

  /// Interface text: chatMidday.
  ///
  /// In ca, this message translates to:
  /// **'Migdia'**
  String get chatMidday;

  /// Interface text: chatAfternoon.
  ///
  /// In ca, this message translates to:
  /// **'Tarda'**
  String get chatAfternoon;

  /// Interface text: chatEvening.
  ///
  /// In ca, this message translates to:
  /// **'Vespre'**
  String get chatEvening;

  /// Interface text: chatNight.
  ///
  /// In ca, this message translates to:
  /// **'Nit'**
  String get chatNight;

  /// Interface text: chatFamily.
  ///
  /// In ca, this message translates to:
  /// **'Familiar'**
  String get chatFamily;

  /// Interface text: chatChildren.
  ///
  /// In ca, this message translates to:
  /// **'Infantil'**
  String get chatChildren;

  /// Interface text: chatInterpretedFilters.
  ///
  /// In ca, this message translates to:
  /// **'Filtres interpretats: {filters}'**
  String chatInterpretedFilters(String filters);

  /// Interface text: chatUnderstood.
  ///
  /// In ca, this message translates to:
  /// **'He entès:'**
  String get chatUnderstood;

  /// Interface text: chatNotSent.
  ///
  /// In ca, this message translates to:
  /// **'No enviat · Tornar a provar'**
  String get chatNotSent;

  /// Interface text: chatIncompleteReply.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent no ha pogut respondre del tot.'**
  String get chatIncompleteReply;

  /// Interface text: chatRetry.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get chatRetry;

  /// Interface text: chatViewEvent.
  ///
  /// In ca, this message translates to:
  /// **'Veure fitxa de {title}'**
  String chatViewEvent(String title);

  /// Interface text: chatTyping.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent està escrivint'**
  String get chatTyping;

  /// Interface text: chatStops.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{{count} parada} other{{count} parades}}'**
  String chatStops(int count);

  /// Interface text: chatMeters.
  ///
  /// In ca, this message translates to:
  /// **'{distance} m'**
  String chatMeters(String distance);

  /// Interface text: chatWalkingMinutes.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{{count} min a peu} other{{count} min a peu}}'**
  String chatWalkingMinutes(int count);

  /// Interface text: chatItinerary.
  ///
  /// In ca, this message translates to:
  /// **'Itinerari'**
  String get chatItinerary;

  /// Interface text: chatOpenRoute.
  ///
  /// In ca, this message translates to:
  /// **'Veure la ruta a Google Maps'**
  String get chatOpenRoute;

  /// Interface text: chatViewStep.
  ///
  /// In ca, this message translates to:
  /// **'Veure fitxa de {title}'**
  String chatViewStep(String title);

  /// Interface text: chatConversationMissing.
  ///
  /// In ca, this message translates to:
  /// **'Aquesta conversa ja no existeix.'**
  String get chatConversationMissing;

  /// Interface text: chatSessionExpired.
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Torna a iniciar sessió.'**
  String get chatSessionExpired;

  /// Interface text: authProfileFormatError.
  ///
  /// In ca, this message translates to:
  /// **'El perfil rebut no té el format esperat.'**
  String get authProfileFormatError;

  /// Interface text: authCreateAccountError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut crear el compte.'**
  String get authCreateAccountError;

  /// Interface text: authAccountConflict.
  ///
  /// In ca, this message translates to:
  /// **'Aquest correu electrònic o nom d’usuari ja està en ús.'**
  String get authAccountConflict;

  /// Interface text: authNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get authNetworkError;

  /// Interface text: authSignInError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut autenticar.'**
  String get authSignInError;

  /// Interface text: authUnexpectedStatus.
  ///
  /// In ca, this message translates to:
  /// **'El servidor ha retornat una resposta inesperada ({status}).'**
  String authUnexpectedStatus(int status);

  /// Interface text: authInvalidResponse.
  ///
  /// In ca, this message translates to:
  /// **'El servidor ha retornat una resposta d’autenticació no vàlida.'**
  String get authInvalidResponse;

  /// Interface text: authLoadProfileError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut carregar el perfil.'**
  String get authLoadProfileError;

  /// Interface text: authUpdateProfileError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut actualitzar el perfil.'**
  String get authUpdateProfileError;

  /// Interface text: authUsernameConflict.
  ///
  /// In ca, this message translates to:
  /// **'Aquest nom d’usuari ja està en ús.'**
  String get authUsernameConflict;

  /// Interface text: authLoadPreferencesError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar les preferències.'**
  String get authLoadPreferencesError;

  /// Interface text: authSavePreferencesError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut desar les preferències.'**
  String get authSavePreferencesError;

  /// Interface text: authPreferencesFormatError.
  ///
  /// In ca, this message translates to:
  /// **'La resposta de categories o preferències no té el format esperat.'**
  String get authPreferencesFormatError;

  /// Interface text: authLoadCategoriesError.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar les categories.'**
  String get authLoadCategoriesError;

  /// Interface text: authReviewInput.
  ///
  /// In ca, this message translates to:
  /// **'Revisa les dades introduïdes.'**
  String get authReviewInput;

  /// Interface text: authSessionInvalid.
  ///
  /// In ca, this message translates to:
  /// **'La sessió o les credencials no són vàlides. Inicia sessió de nou.'**
  String get authSessionInvalid;

  /// Interface text: authTooManyAttempts.
  ///
  /// In ca, this message translates to:
  /// **'S’han fet massa intents. Espera una estona i torna-ho a provar.'**
  String get authTooManyAttempts;

  /// Interface text: authServerError.
  ///
  /// In ca, this message translates to:
  /// **'El servidor ha tingut un problema. Torna-ho a provar més tard.'**
  String get authServerError;

  /// Interface text: authLogoutError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut tancar la sessió.'**
  String get authLogoutError;

  /// Error deleting the account.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut eliminar el compte. Torna-ho a provar.'**
  String get authDeleteAccountError;

  /// Error deleting the account with a wrong password (403).
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya no és correcta.'**
  String get authDeleteAccountWrongPassword;

  /// Interface text: eventsLocationsFormatError.
  ///
  /// In ca, this message translates to:
  /// **'Resposta inesperada del catàleg de localitats'**
  String get eventsLocationsFormatError;

  /// Interface text: eventsHttpStatus.
  ///
  /// In ca, this message translates to:
  /// **'HTTP {status}'**
  String eventsHttpStatus(int status);

  /// Interface text: eventsUnexpectedResponse.
  ///
  /// In ca, this message translates to:
  /// **'Resposta inesperada'**
  String get eventsUnexpectedResponse;

  /// Interface text: eventsListFormatError.
  ///
  /// In ca, this message translates to:
  /// **'Resposta inesperada de /events'**
  String get eventsListFormatError;

  /// Interface text: eventsDetailFormatError.
  ///
  /// In ca, this message translates to:
  /// **'Resposta inesperada de /events/{id}'**
  String eventsDetailFormatError(String id);

  /// Interface text: eventsCategoriesFormatError.
  ///
  /// In ca, this message translates to:
  /// **'Resposta inesperada de /events/categories'**
  String get eventsCategoriesFormatError;

  /// Interface text: eventsConnectionError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar a {url} ({detail})'**
  String eventsConnectionError(String url, String detail);

  /// Interface text: eventsNotFound.
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniment no trobat'**
  String get eventsNotFound;

  /// Interface text: eventsApiError.
  ///
  /// In ca, this message translates to:
  /// **'API {status}: {detail}'**
  String eventsApiError(int status, String detail);

  /// Interface text: chatRequestTimeout.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent està trigant massa a respondre. Torna-ho a provar.'**
  String get chatRequestTimeout;

  /// Interface text: chatConnectionError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb l\'assistent. Comprova la connexió.'**
  String get chatConnectionError;

  /// Interface text: chatUnexpectedResponse.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent ha retornat una resposta inesperada.'**
  String get chatUnexpectedResponse;

  /// Interface text: chatUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent no està disponible ara mateix. Torna-ho a provar d\'aquí a una estona.'**
  String get chatUnavailable;

  /// Interface text: chatResponseTimeout.
  ///
  /// In ca, this message translates to:
  /// **'L\'assistent ha tardat massa a respondre. Torna-ho a provar.'**
  String get chatResponseTimeout;

  /// Interface text: chatEventsUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'Ara mateix no es poden consultar els esdeveniments. Torna-ho a provar d\'aquí a una estona.'**
  String get chatEventsUnavailable;

  /// Interface text: chatSessionMissing.
  ///
  /// In ca, this message translates to:
  /// **'Aquesta conversa ja no existeix. Torna a enviar el missatge per començar-ne una de nova.'**
  String get chatSessionMissing;

  /// Interface text: chatInvalidMessage.
  ///
  /// In ca, this message translates to:
  /// **'El missatge no és vàlid.'**
  String get chatInvalidMessage;

  /// Interface text: chatApiSessionExpired.
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Torna a iniciar sessió.'**
  String get chatApiSessionExpired;

  /// Interface text: chatRouteUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'El servidor no té el servei de xat disponible (ruta no trobada).'**
  String get chatRouteUnavailable;

  /// Interface text: chatRateLimited.
  ///
  /// In ca, this message translates to:
  /// **'Has enviat massa missatges. Espera un minut i torna-ho a provar.'**
  String get chatRateLimited;

  /// Interface text: chatHttpError.
  ///
  /// In ca, this message translates to:
  /// **'Error inesperat de l\'assistent (HTTP {status}).'**
  String chatHttpError(int status);

  /// Interface text: chatMessageTooLong.
  ///
  /// In ca, this message translates to:
  /// **'El missatge és massa llarg (màxim {maximum} caràcters).'**
  String chatMessageTooLong(int maximum);

  /// Interface text: recommendationsTimeout.
  ///
  /// In ca, this message translates to:
  /// **'Les recomanacions estan trigant massa. Torna-ho a provar.'**
  String get recommendationsTimeout;

  /// Interface text: recommendationsConnectionError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les recomanacions. Comprova la connexió.'**
  String get recommendationsConnectionError;

  /// Interface text: recommendationsResponseError.
  ///
  /// In ca, this message translates to:
  /// **'El servidor ha retornat una resposta inesperada.'**
  String get recommendationsResponseError;

  /// Interface text: recommendationsSessionExpired.
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Torna a iniciar sessió.'**
  String get recommendationsSessionExpired;

  /// Interface text: recommendationsUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les recomanacions ara mateix. Torna-ho a provar d\'aquí a una estona.'**
  String get recommendationsUnavailable;

  /// Interface text: favoritesLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els preferits'**
  String get favoritesLoadError;

  /// Interface text: favoritesResponseError.
  ///
  /// In ca, this message translates to:
  /// **'El servidor ha retornat una resposta inesperada'**
  String get favoritesResponseError;

  /// Interface text: favoritesFormatError.
  ///
  /// In ca, this message translates to:
  /// **'La llista de preferits no té el format esperat'**
  String get favoritesFormatError;

  /// Interface text: favoritesAddError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut afegir als preferits'**
  String get favoritesAddError;

  /// Interface text: favoritesEventMissing.
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment ja no existeix'**
  String get favoritesEventMissing;

  /// Interface text: favoritesApiRemoveError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut treure dels preferits'**
  String get favoritesApiRemoveError;

  /// Interface text: favoritesApiAlertsError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut actualitzar les alertes'**
  String get favoritesApiAlertsError;

  /// Interface text: favoritesEventNotSaved.
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment ja no és als teus preferits'**
  String get favoritesEventNotSaved;

  /// Interface text: favoritesNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get favoritesNetworkError;

  /// Interface text: favoritesSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per gestionar els preferits'**
  String get favoritesSessionRequired;

  /// Interface text: favoritesControllerLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els preferits'**
  String get favoritesControllerLoadError;

  /// Interface text: profilePhotoSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per canviar la foto de perfil'**
  String get profilePhotoSessionRequired;

  /// Interface text: profilePhotoNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get profilePhotoNetworkError;

  /// Interface text: profilePhotoLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar la foto de perfil'**
  String get profilePhotoLoadError;

  /// Interface text: profilePhotoInvalid.
  ///
  /// In ca, this message translates to:
  /// **'La imatge no és vàlida. Tria una foto JPG o PNG.'**
  String get profilePhotoInvalid;

  /// Interface text: profilePhotoTooLarge.
  ///
  /// In ca, this message translates to:
  /// **'La imatge és massa gran. La mida màxima és de 2 MB.'**
  String get profilePhotoTooLarge;

  /// Interface text: profilePhotoUploadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut pujar la foto'**
  String get profilePhotoUploadError;

  /// Interface text: profilePhotoResponseError.
  ///
  /// In ca, this message translates to:
  /// **'La resposta del servidor no té el format esperat'**
  String get profilePhotoResponseError;

  /// Interface text: publicSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per veure perfils d\'altres usuaris'**
  String get publicSessionRequired;

  /// Interface text: publicApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar el perfil'**
  String get publicApiLoadError;

  /// Interface text: publicProfileFormatError.
  ///
  /// In ca, this message translates to:
  /// **'El perfil rebut no té el format esperat.'**
  String get publicProfileFormatError;

  /// Interface text: publicFollowSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per seguir altres usuaris'**
  String get publicFollowSessionRequired;

  /// Interface text: publicCannotFollowSelf.
  ///
  /// In ca, this message translates to:
  /// **'No et pots seguir a tu mateix'**
  String get publicCannotFollowSelf;

  /// Interface text: publicApiFollowError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut actualitzar el seguiment'**
  String get publicApiFollowError;

  /// Interface text: followListSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per veure les llistes'**
  String get followListSessionRequired;

  /// Interface text: followListApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les llistes'**
  String get followListApiLoadError;

  /// Interface text: followListFormatError.
  ///
  /// In ca, this message translates to:
  /// **'La llista no té el format esperat.'**
  String get followListFormatError;

  /// Interface text: publicOwnProfileLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar el teu perfil'**
  String get publicOwnProfileLoadError;

  /// Interface text: publicApiUserMissing.
  ///
  /// In ca, this message translates to:
  /// **'Aquest usuari no existeix'**
  String get publicApiUserMissing;

  /// Interface text: publicSignInRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió'**
  String get publicSignInRequired;

  /// Interface text: publicNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get publicNetworkError;

  /// Interface text: publicModelFormatError.
  ///
  /// In ca, this message translates to:
  /// **'El perfil rebut no té el format esperat.'**
  String get publicModelFormatError;

  /// Interface text: achievementsSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per veure els teus assoliments'**
  String get achievementsSessionRequired;

  /// Interface text: achievementsNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get achievementsNetworkError;

  /// Interface text: achievementsApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els assoliments'**
  String get achievementsApiLoadError;

  /// Interface text: achievementsResponseError.
  ///
  /// In ca, this message translates to:
  /// **'La resposta del servidor no té el format esperat'**
  String get achievementsResponseError;

  /// Interface text: achievementsModelFormatError.
  ///
  /// In ca, this message translates to:
  /// **'L\'assoliment rebut no té el format esperat.'**
  String get achievementsModelFormatError;

  /// Interface text: activityNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get activityNetworkError;

  /// Interface text: activityResponseError.
  ///
  /// In ca, this message translates to:
  /// **'La resposta del servidor no té el format esperat'**
  String get activityResponseError;

  /// Interface text: activitySessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per veure la teva activitat'**
  String get activitySessionRequired;

  /// Interface text: activityApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'activitat'**
  String get activityApiLoadError;

  /// Interface text: attendedSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per veure el teu historial'**
  String get attendedSessionRequired;

  /// Interface text: attendedApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'historial'**
  String get attendedApiLoadError;

  /// Interface text: passwordResetRateLimited.
  ///
  /// In ca, this message translates to:
  /// **'Massa intents. Espera uns minuts i torna-ho a provar.'**
  String get passwordResetRateLimited;

  /// Interface text: passwordResetUnavailable.
  ///
  /// In ca, this message translates to:
  /// **'La recuperació de contrasenya no està disponible ara mateix. Torna-ho a provar més tard.'**
  String get passwordResetUnavailable;

  /// Interface text: passwordResetReviewEmail.
  ///
  /// In ca, this message translates to:
  /// **'Revisa el correu electrònic i torna-ho a provar.'**
  String get passwordResetReviewEmail;

  /// Interface text: passwordResetApiSendError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut enviar el correu. Torna-ho a provar.'**
  String get passwordResetApiSendError;

  /// Interface text: passwordResetInvalidCode.
  ///
  /// In ca, this message translates to:
  /// **'El codi no és vàlid o ha caducat. Demana\'n un de nou.'**
  String get passwordResetInvalidCode;

  /// Interface text: passwordResetApiChangeError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut canviar la contrasenya. Torna-ho a provar.'**
  String get passwordResetApiChangeError;

  /// Interface text: passwordResetNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get passwordResetNetworkError;

  /// Interface text: profilePhotoFormatInvalid.
  ///
  /// In ca, this message translates to:
  /// **'Format no permès. Tria una imatge JPG, PNG o WebP.'**
  String get profilePhotoFormatInvalid;

  /// Interface text: profilePhotoOriginalTooLarge.
  ///
  /// In ca, this message translates to:
  /// **'La imatge és massa gran. La mida màxima és de 5 MB.'**
  String get profilePhotoOriginalTooLarge;

  /// Interface text: eventUntitled.
  ///
  /// In ca, this message translates to:
  /// **'Sense títol'**
  String get eventUntitled;

  /// Interface text: eventDetailsLine.
  ///
  /// In ca, this message translates to:
  /// **'{date} · {details}'**
  String eventDetailsLine(String date, String details);

  /// Interface text: chatHistoryDateTime.
  ///
  /// In ca, this message translates to:
  /// **'{date} · {time}'**
  String chatHistoryDateTime(String date, String time);

  /// Interface text: profileSocialTab.
  ///
  /// In ca, this message translates to:
  /// **'Social'**
  String get profileSocialTab;

  /// Interface text: socialSearchHint.
  ///
  /// In ca, this message translates to:
  /// **'Cerca usuaris pel nom'**
  String get socialSearchHint;

  /// Interface text: socialSearchClear.
  ///
  /// In ca, this message translates to:
  /// **'Esborra la cerca'**
  String get socialSearchClear;

  /// Interface text: socialSearchIdleTitle.
  ///
  /// In ca, this message translates to:
  /// **'Troba altres usuaris'**
  String get socialSearchIdleTitle;

  /// Interface text: socialSearchIdleBody.
  ///
  /// In ca, this message translates to:
  /// **'Escriu un nom d\'usuari per veure\'n el perfil i seguir-lo.'**
  String get socialSearchIdleBody;

  /// Interface text: socialSearchTooShort.
  ///
  /// In ca, this message translates to:
  /// **'Escriu almenys 2 caràcters'**
  String get socialSearchTooShort;

  /// Interface text: socialSearchNoResults.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha trobat cap usuari'**
  String get socialSearchNoResults;

  /// Interface text: socialSearchNoResultsBody.
  ///
  /// In ca, this message translates to:
  /// **'Prova amb una altra part del nom d\'usuari.'**
  String get socialSearchNoResultsBody;

  /// Interface text: socialSearchSignInTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per cercar usuaris'**
  String get socialSearchSignInTitle;

  /// Interface text: socialSearchLoadMoreError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar més resultats'**
  String get socialSearchLoadMoreError;

  /// Interface text: socialSearchError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut fer la cerca'**
  String get socialSearchError;

  /// Interface text: socialSearchSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per cercar usuaris'**
  String get socialSearchSessionRequired;

  /// Interface text: socialSearchApiError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut fer la cerca. Torna-ho a provar.'**
  String get socialSearchApiError;

  /// Interface text: socialSearchFormatError.
  ///
  /// In ca, this message translates to:
  /// **'La resposta de la cerca no té el format esperat.'**
  String get socialSearchFormatError;

  /// Interface text: followListYou.
  ///
  /// In ca, this message translates to:
  /// **'Tu'**
  String get followListYou;

  /// Interface text: publicFavoritesTitle.
  ///
  /// In ca, this message translates to:
  /// **'Preferits'**
  String get publicFavoritesTitle;

  /// Interface text: publicFavoritesEmpty.
  ///
  /// In ca, this message translates to:
  /// **'Encara no té cap preferit'**
  String get publicFavoritesEmpty;

  /// Interface text: publicFavoritesError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els preferits'**
  String get publicFavoritesError;

  /// Interface text: publicFavoritesApiLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els preferits'**
  String get publicFavoritesApiLoadError;

  /// Interface text: publicFavoritesFormatError.
  ///
  /// In ca, this message translates to:
  /// **'Els preferits no tenen el format esperat.'**
  String get publicFavoritesFormatError;

  /// Interface text: goingButtonInactive.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniré'**
  String get goingButtonInactive;

  /// Interface text: goingButtonActive.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniràs'**
  String get goingButtonActive;

  /// Interface text: goingLoginDialogTitle.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniràs?'**
  String get goingLoginDialogTitle;

  /// Interface text: goingLoginDialogBody.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per marcar «Hi aniré» i tenir els teus plans a qualsevol dispositiu.'**
  String get goingLoginDialogBody;

  /// Interface text: goingLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per marcar «Hi aniré».'**
  String get goingLoginNotice;

  /// Interface text: goingUpdateError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut actualitzar «Hi aniré»'**
  String get goingUpdateError;

  /// Interface text: goingSessionRequired.
  ///
  /// In ca, this message translates to:
  /// **'Cal iniciar sessió per marcar «Hi aniré»'**
  String get goingSessionRequired;

  /// Interface text: goingEventMissing.
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniment sense identificador'**
  String get goingEventMissing;

  /// Interface text: profileGoingTab.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniré'**
  String get profileGoingTab;

  /// Interface text: goingListLoginNotice.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure els teus plans.'**
  String get goingListLoginNotice;

  /// Interface text: goingListLoginTitle.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure els teus plans'**
  String get goingListLoginTitle;

  /// Interface text: goingRemoved.
  ///
  /// In ca, this message translates to:
  /// **'Ja no hi aniràs'**
  String get goingRemoved;

  /// Interface text: goingRemoveTooltip.
  ///
  /// In ca, this message translates to:
  /// **'Ja no hi aniré'**
  String get goingRemoveTooltip;

  /// Interface text: goingRestoreError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut tornar a marcar «Hi aniré»'**
  String get goingRestoreError;

  /// Interface text: goingLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els teus plans'**
  String get goingLoadError;

  /// Interface text: goingNetworkError.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.'**
  String get goingNetworkError;

  /// Interface text: goingEventNotFound.
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment ja no existeix'**
  String get goingEventNotFound;

  /// Interface text: goingEventEnded.
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment ja ha acabat o s\'ha arxivat'**
  String get goingEventEnded;

  /// Interface text: goingEmptyTitle.
  ///
  /// In ca, this message translates to:
  /// **'Encara no tens cap pla'**
  String get goingEmptyTitle;

  /// Interface text: goingEmptyBody.
  ///
  /// In ca, this message translates to:
  /// **'Toca «Hi aniré» a la fitxa d\'un esdeveniment i el trobaràs aquí per tenir els teus plans a mà.'**
  String get goingEmptyBody;

  /// Interface text: registerTermsRequired.
  ///
  /// In ca, this message translates to:
  /// **'Has d’acceptar els termes d’ús i la política de privacitat per crear el compte.'**
  String get registerTermsRequired;

  /// Interface text: registerTermsPrefix.
  ///
  /// In ca, this message translates to:
  /// **'He llegit i accepto els '**
  String get registerTermsPrefix;

  /// Interface text: registerTermsOfUse.
  ///
  /// In ca, this message translates to:
  /// **'termes d’ús'**
  String get registerTermsOfUse;

  /// Interface text: registerTermsAnd.
  ///
  /// In ca, this message translates to:
  /// **' i la '**
  String get registerTermsAnd;

  /// Interface text: registerPrivacyPolicy.
  ///
  /// In ca, this message translates to:
  /// **'política de privacitat'**
  String get registerPrivacyPolicy;

  /// Interface text: registerTermsSuffix.
  ///
  /// In ca, this message translates to:
  /// **'.'**
  String get registerTermsSuffix;

  /// Sign-up: GET /auth/terms failed or the backend has no terms configured.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar els termes d’ús.'**
  String get registerTermsUnavailable;

  /// Sign-up: the backend responded TERMS_VERSION_MISMATCH.
  ///
  /// In ca, this message translates to:
  /// **'Els termes d’ús s’han actualitzat. Revisa’ls i torna’ls a acceptar per crear el compte.'**
  String get registerTermsOutdated;

  /// Sign-up: the terms page could not be opened.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut obrir els termes d’ús.'**
  String get registerTermsOpenError;

  /// Sign-up: requests GET /auth/terms again.
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get registerTermsRetry;

  /// Interactions calendar: calendarTitle.
  ///
  /// In ca, this message translates to:
  /// **'Calendari'**
  String get calendarTitle;

  /// Interactions calendar: calendarLogin.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per veure el teu calendari'**
  String get calendarLogin;

  /// Interactions calendar: calendarLoadError.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut carregar el calendari. Torna-ho a provar.'**
  String get calendarLoadError;

  /// Interactions calendar: calendarEmptyMonth.
  ///
  /// In ca, this message translates to:
  /// **'Aquest mes no tens cap esdeveniment preferit ni cap pla «Hi aniré».'**
  String get calendarEmptyMonth;

  /// Interactions calendar: calendarEmptyDay.
  ///
  /// In ca, this message translates to:
  /// **'No tens esdeveniments per a aquest dia.'**
  String get calendarEmptyDay;

  /// Interactions calendar: calendarEventSource.
  ///
  /// In ca, this message translates to:
  /// **'Preferits i «Hi aniré»'**
  String get calendarEventSource;

  /// Interactions calendar: calendarEventCount.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, =0{Cap esdeveniment} =1{1 esdeveniment} other{{count} esdeveniments}}'**
  String calendarEventCount(int count);

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Fer check-in'**
  String get checkInButton;

  /// Check-in button when the user has already done it (#434).
  ///
  /// In ca, this message translates to:
  /// **'Check-in fet'**
  String get checkInDone;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Verificant assistència…'**
  String get checkInLoading;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Assistència confirmada!'**
  String get checkInConfirmed;

  /// Unlocked medals notice after the check-in (#250).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{Has aconseguit una medalla!} other{Has aconseguit {count} medalles!}}'**
  String achievementUnlockedTitle(int count);

  /// Unlocked medals notice after the check-in (#250).
  ///
  /// In ca, this message translates to:
  /// **'Veure assoliments'**
  String get achievementUnlockedView;

  /// Unlocked medals notice after the check-in (#250).
  ///
  /// In ca, this message translates to:
  /// **'Tancar'**
  String get achievementUnlockedClose;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'La teva assistència ja estava confirmada.'**
  String get checkInAlreadyConfirmed;

  /// Event check-in (#246 / #247). Figures from the app constants (#414).
  ///
  /// In ca, this message translates to:
  /// **'Ets massa lluny. Apropa’t a menys de {meters} m de l’esdeveniment i torna-ho a provar.'**
  String checkInTooFar(int meters);

  /// Event check-in (#246 / #247). Figures from the app constants (#414).
  ///
  /// In ca, this message translates to:
  /// **'El check-in només està disponible durant l’esdeveniment, amb {minutes} minuts de marge abans i després.'**
  String checkInOutsideTimeWindow(int minutes);

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'La ubicació no és prou precisa. Busca un lloc amb millor senyal GPS i torna-ho a provar.'**
  String get checkInLowAccuracy;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment no té ubicació i no s’hi pot fer check-in.'**
  String get checkInNoLocation;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Les dades del check-in no són vàlides. Torna-ho a provar.'**
  String get checkInInvalidRequest;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per confirmar la teva assistència.'**
  String get checkInSessionRequired;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha trobat l’esdeveniment. Torna a obrir-ne la fitxa.'**
  String get checkInNotFound;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut connectar per confirmar l’assistència. Torna-ho a provar.'**
  String get checkInNetworkError;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut interpretar la resposta del check-in. Torna-ho a provar.'**
  String get checkInResponseError;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut confirmar l’assistència. Torna-ho a provar.'**
  String get checkInError;

  /// Event check-in (#246 / #247).
  ///
  /// In ca, this message translates to:
  /// **'Cal la ubicació del dispositiu per fer check-in. Permet l’accés a la ubicació als ajustos del dispositiu i torna-ho a provar. Només s’enviarà al servidor quan confirmis l’assistència.'**
  String get checkInLocationRequired;

  /// Event chat (H.U #63–#65): repository errors (#259).
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per entrar al xat de l’esdeveniment.'**
  String get eventChatSessionRequired;

  /// Event chat (H.U #63–#65): repository errors (#259).
  ///
  /// In ca, this message translates to:
  /// **'Només qui ha marcat «Hi aniré» o hi ha fet check-in pot entrar al xat.'**
  String get eventChatNotMember;

  /// Event chat (H.U #63–#65): repository errors (#259).
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment o missatge ja no existeix.'**
  String get eventChatNotFound;

  /// Event chat (H.U #63–#65): repository errors (#259).
  ///
  /// In ca, this message translates to:
  /// **'El missatge ha de tenir entre 1 i 1.000 caràcters.'**
  String get eventChatInvalidText;

  /// Event chat (H.U #63–#65): repository errors (#259).
  ///
  /// In ca, this message translates to:
  /// **'Has enviat massa missatges seguits. Espera un moment i torna-ho a provar.'**
  String get eventChatRateLimited;

  /// Event chat (H.U #63–#65): repository errors (#259).
  ///
  /// In ca, this message translates to:
  /// **'Només pots esborrar els teus missatges.'**
  String get eventChatNotOwner;

  /// Event chat (H.U #63–#65): repository errors (#259).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut connectar amb el xat. Comprova la connexió i torna-ho a provar.'**
  String get eventChatNetworkError;

  /// Event chat (H.U #63–#65): repository errors (#259).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut llegir la resposta del xat. Torna-ho a provar.'**
  String get eventChatResponseError;

  /// Event chat (H.U #63–#65): repository errors (#259).
  ///
  /// In ca, this message translates to:
  /// **'Hi ha hagut un error al xat. Torna-ho a provar.'**
  String get eventChatError;

  /// Event chat: room screen (#255).
  ///
  /// In ca, this message translates to:
  /// **'Xat de l’esdeveniment'**
  String get eventChatTitle;

  /// Event chat: room screen (#255).
  ///
  /// In ca, this message translates to:
  /// **'Participants: {count}'**
  String eventChatMembers(int count);

  /// Event chat: room screen (#255).
  ///
  /// In ca, this message translates to:
  /// **'Encara no hi ha missatges'**
  String get eventChatEmptyTitle;

  /// Event chat: room screen (#255).
  ///
  /// In ca, this message translates to:
  /// **'Saluda i coordina’t amb la resta d’assistents abans de l’acte.'**
  String get eventChatEmptyBody;

  /// Event chat: «Xat» button of the detail (#254).
  ///
  /// In ca, this message translates to:
  /// **'Xat'**
  String get eventChatButton;

  /// Event chat: «Xat» button of the detail (#254).
  ///
  /// In ca, this message translates to:
  /// **'Vols entrar al xat?'**
  String get eventChatLoginTitle;

  /// Event chat: «Xat» button of the detail (#254).
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per parlar amb la resta d’assistents de l’esdeveniment.'**
  String get eventChatLoginBody;

  /// Event chat: «Xat» button of the detail (#254).
  ///
  /// In ca, this message translates to:
  /// **'Xat només per a assistents'**
  String get eventChatMembersOnlyTitle;

  /// Event chat: «Xat» button of the detail (#254).
  ///
  /// In ca, this message translates to:
  /// **'Marca «Hi aniré» per entrar al xat i coordinar-te amb la resta d’assistents.'**
  String get eventChatMembersOnlyBody;

  /// Event chat: «Xat» button of the detail (#254).
  ///
  /// In ca, this message translates to:
  /// **'D’acord'**
  String get eventChatOk;

  /// Event chat: message list (#261).
  ///
  /// In ca, this message translates to:
  /// **'Usuari eliminat'**
  String get eventChatDeletedUser;

  /// Event chat: message list (#261).
  ///
  /// In ca, this message translates to:
  /// **'Avui'**
  String get eventChatToday;

  /// Event chat: message list (#261).
  ///
  /// In ca, this message translates to:
  /// **'Ahir'**
  String get eventChatYesterday;

  /// Event chat: message list (#261).
  ///
  /// In ca, this message translates to:
  /// **'Tornar a provar'**
  String get eventChatRetry;

  /// Event chat: message list (#261).
  ///
  /// In ca, this message translates to:
  /// **'Enviat a les {time}'**
  String eventChatSentAt(String time);

  /// Event chat: sending messages (#260).
  ///
  /// In ca, this message translates to:
  /// **'Escriu un missatge…'**
  String get eventChatInputHint;

  /// Event chat: sending messages (#260).
  ///
  /// In ca, this message translates to:
  /// **'Enviar'**
  String get eventChatSend;

  /// Event chat: sending messages (#260).
  ///
  /// In ca, this message translates to:
  /// **'Enviant…'**
  String get eventChatSending;

  /// Event chat: sending messages (#260).
  ///
  /// In ca, this message translates to:
  /// **'No enviat · Tornar a provar'**
  String get eventChatNotSent;

  /// Event chat: KLIPY GIFs.
  ///
  /// In ca, this message translates to:
  /// **'Enviar un GIF'**
  String get eventChatGifButton;

  /// Event chat: KLIPY GIFs.
  ///
  /// In ca, this message translates to:
  /// **'Cerca a KLIPY'**
  String get eventChatGifSearchHint;

  /// Event chat: KLIPY GIFs.
  ///
  /// In ca, this message translates to:
  /// **'No s’han pogut carregar els GIFs.'**
  String get eventChatGifError;

  /// Event chat: KLIPY GIFs.
  ///
  /// In ca, this message translates to:
  /// **'No s’ha trobat cap GIF.'**
  String get eventChatGifEmpty;

  /// Event chat: KLIPY GIFs.
  ///
  /// In ca, this message translates to:
  /// **'Amb la tecnologia de KLIPY'**
  String get eventChatGifAttribution;

  /// Event chat: KLIPY GIFs.
  ///
  /// In ca, this message translates to:
  /// **'GIF'**
  String get eventChatGifLabel;

  /// Event chat: KLIPY GIFs.
  ///
  /// In ca, this message translates to:
  /// **'GIF no disponible'**
  String get eventChatGifUnavailable;

  /// Event chat: sending messages (#260).
  ///
  /// In ca, this message translates to:
  /// **'{current}/{maximum}'**
  String eventChatCharacterCount(int current, int maximum);

  /// Event chat: reconnection (#265).
  ///
  /// In ca, this message translates to:
  /// **'S’ha perdut la connexió. Reconnectant…'**
  String get eventChatReconnecting;

  /// Event chat: reconnection (#265).
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Torna a iniciar sessió per continuar xatejant.'**
  String get eventChatSessionExpired;

  /// Event chat: deleted message (#269).
  ///
  /// In ca, this message translates to:
  /// **'Missatge retirat per l’autor'**
  String get eventChatMessageRemoved;

  /// Event chat: deleting an own message (#268).
  ///
  /// In ca, this message translates to:
  /// **'Esborrar el missatge'**
  String get eventChatDeleteAction;

  /// Event chat: deleting an own message (#268).
  ///
  /// In ca, this message translates to:
  /// **'Vols esborrar el missatge?'**
  String get eventChatDeleteTitle;

  /// Event chat: deleting an own message (#268).
  ///
  /// In ca, this message translates to:
  /// **'Tothom veurà «Missatge retirat per l’autor» al seu lloc. No es pot desfer.'**
  String get eventChatDeleteBody;

  /// Event chat: deleting an own message (#268).
  ///
  /// In ca, this message translates to:
  /// **'Esborrar'**
  String get eventChatDeleteConfirm;

  /// Event chat: deleting an own message (#268).
  ///
  /// In ca, this message translates to:
  /// **'Cancel·lar'**
  String get eventChatCancel;

  /// Event chat: deleting an own message (#268).
  ///
  /// In ca, this message translates to:
  /// **'opcions del missatge'**
  String get eventChatMessageOptions;

  /// Dialog of pending moderation warnings when opening the app (#327): title.
  ///
  /// In ca, this message translates to:
  /// **'Avís de l\'equip de Caliu'**
  String get pendingWarningTitle;

  /// Warnings dialog (#327): position when there is more than one.
  ///
  /// In ca, this message translates to:
  /// **'{position} de {total}'**
  String pendingWarningCounter(int position, int total);

  /// Warnings dialog (#327): date of the warning.
  ///
  /// In ca, this message translates to:
  /// **'Enviat el {date}'**
  String pendingWarningSentOn(String date);

  /// Warnings dialog (#327): button that marks it as read.
  ///
  /// In ca, this message translates to:
  /// **'Entesos'**
  String get pendingWarningAccept;

  /// Label of the login identity field.
  ///
  /// In ca, this message translates to:
  /// **'Nom d’usuari o correu'**
  String get loginIdentifier;

  /// Empty field validation in the login.
  ///
  /// In ca, this message translates to:
  /// **'El nom d’usuari o correu és obligatori.'**
  String get authIdentifierRequired;

  /// Login error for HTTP statuses 400 and 401.
  ///
  /// In ca, this message translates to:
  /// **'Credencials incorrectes'**
  String get authIncorrectCredentials;

  /// Admin panel (H.U #237): title and profile button to open it.
  ///
  /// In ca, this message translates to:
  /// **'Panell d\'administració'**
  String get adminPanelTitle;

  /// Admin panel: system summary section.
  ///
  /// In ca, this message translates to:
  /// **'Resum'**
  String get adminSectionSummary;

  /// Admin panel: users section.
  ///
  /// In ca, this message translates to:
  /// **'Usuaris'**
  String get adminSectionUsers;

  /// Admin panel: moderation history section.
  ///
  /// In ca, this message translates to:
  /// **'Historial'**
  String get adminSectionHistory;

  /// Admin panel without a session: title.
  ///
  /// In ca, this message translates to:
  /// **'Accés d\'administració'**
  String get adminSignInTitle;

  /// Admin panel without a session: explanation.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió amb un compte d\'administrador per gestionar Caliu.'**
  String get adminSignInMessage;

  /// Admin panel without a session: button to sign in.
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió'**
  String get adminSignInAction;

  /// Admin panel with an account without the administrator role: title.
  ///
  /// In ca, this message translates to:
  /// **'Accés restringit'**
  String get adminForbiddenTitle;

  /// Admin panel with an account without the administrator role: explanation.
  ///
  /// In ca, this message translates to:
  /// **'Aquest compte no té permisos d\'administrador.'**
  String get adminForbiddenMessage;

  /// Admin panel: sign out and sign in with another account.
  ///
  /// In ca, this message translates to:
  /// **'Canvia de compte'**
  String get adminSwitchAccount;

  /// Admin panel: go back to the previous screen.
  ///
  /// In ca, this message translates to:
  /// **'Torna'**
  String get adminBack;

  /// Web admin panel: sign out.
  ///
  /// In ca, this message translates to:
  /// **'Tanca la sessió'**
  String get adminSignOut;

  /// Admin panel: error checking access.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut comprovar l\'accés. Torna-ho a provar.'**
  String get adminAccessCheckError;

  /// Admin panel: retry a failed load.
  ///
  /// In ca, this message translates to:
  /// **'Torna-ho a provar'**
  String get adminRetry;

  /// Admin panel: account used to sign in.
  ///
  /// In ca, this message translates to:
  /// **'Sessió de {username}'**
  String adminSignedInAs(String username);

  /// Admin panel, users: search field hint.
  ///
  /// In ca, this message translates to:
  /// **'Cerca per nom d\'usuari o correu'**
  String get adminUsersSearchHint;

  /// Admin panel, users: filter without status.
  ///
  /// In ca, this message translates to:
  /// **'Tots'**
  String get adminUsersFilterAll;

  /// Admin panel, users: active accounts filter.
  ///
  /// In ca, this message translates to:
  /// **'Actius'**
  String get adminUsersFilterActive;

  /// Admin panel, users: blocked accounts filter.
  ///
  /// In ca, this message translates to:
  /// **'Bloquejats'**
  String get adminUsersFilterBlocked;

  /// Admin panel, users: number of results.
  ///
  /// In ca, this message translates to:
  /// **'Resultats: {count}'**
  String adminUsersTotal(int count);

  /// Admin panel, users: no results.
  ///
  /// In ca, this message translates to:
  /// **'Cap usuari coincideix amb la cerca.'**
  String get adminUsersEmpty;

  /// Admin panel, users: load error.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar els usuaris.'**
  String get adminUsersLoadError;

  /// Admin panel: load the next page of a list.
  ///
  /// In ca, this message translates to:
  /// **'Carrega\'n més'**
  String get adminLoadMore;

  /// Admin panel: status of an active account.
  ///
  /// In ca, this message translates to:
  /// **'Actiu'**
  String get adminUserStatusActive;

  /// Admin panel: status of a blocked account.
  ///
  /// In ca, this message translates to:
  /// **'Bloquejat'**
  String get adminUserStatusBlocked;

  /// Admin panel: label of an administrator account.
  ///
  /// In ca, this message translates to:
  /// **'Administrador'**
  String get adminUserRoleAdmin;

  /// Admin panel: account without a username.
  ///
  /// In ca, this message translates to:
  /// **'Sense nom d\'usuari'**
  String get adminUserUnnamed;

  /// Admin panel: reason for an account block.
  ///
  /// In ca, this message translates to:
  /// **'Motiu: {reason}'**
  String adminUserBlockedReason(String reason);

  /// Admin panel: actions menu of a user.
  ///
  /// In ca, this message translates to:
  /// **'Accions'**
  String get adminUserActions;

  /// Admin panel: send a warning to a user.
  ///
  /// In ca, this message translates to:
  /// **'Envia un avís'**
  String get adminActionWarn;

  /// Admin panel: block a user.
  ///
  /// In ca, this message translates to:
  /// **'Bloqueja'**
  String get adminActionBlock;

  /// Admin panel: unblock a user.
  ///
  /// In ca, this message translates to:
  /// **'Desbloqueja'**
  String get adminActionUnblock;

  /// Block confirmation: title with the user's name.
  ///
  /// In ca, this message translates to:
  /// **'Vols bloquejar {user}?'**
  String adminBlockTitle(String user);

  /// Block confirmation: consequences.
  ///
  /// In ca, this message translates to:
  /// **'No podrà iniciar sessió i es tancaran totes les seves sessions. El podràs desbloquejar més endavant.'**
  String get adminBlockMessage;

  /// Unblock: title with the user's name.
  ///
  /// In ca, this message translates to:
  /// **'Vols desbloquejar {user}?'**
  String adminUnblockTitle(String user);

  /// Unblock: explanation.
  ///
  /// In ca, this message translates to:
  /// **'Podrà tornar a iniciar sessió.'**
  String get adminUnblockMessage;

  /// Send a warning: title with the user's name.
  ///
  /// In ca, this message translates to:
  /// **'Avís per a {user}'**
  String adminWarnTitle(String user);

  /// Send a warning: explanation.
  ///
  /// In ca, this message translates to:
  /// **'L\'usuari el veurà la propera vegada que obri l\'app.'**
  String get adminWarnMessage;

  /// Block or unblock: reason field (required).
  ///
  /// In ca, this message translates to:
  /// **'Motiu'**
  String get adminReasonLabel;

  /// Send a warning: text field.
  ///
  /// In ca, this message translates to:
  /// **'Text de l\'avís'**
  String get adminWarningTextLabel;

  /// Admin panel: empty required field.
  ///
  /// In ca, this message translates to:
  /// **'Aquest camp és obligatori.'**
  String get adminFieldRequired;

  /// Admin panel: cancel an action.
  ///
  /// In ca, this message translates to:
  /// **'Cancel·la'**
  String get adminCancel;

  /// Send a warning: confirmation button.
  ///
  /// In ca, this message translates to:
  /// **'Envia'**
  String get adminSend;

  /// Block done.
  ///
  /// In ca, this message translates to:
  /// **'S\'ha bloquejat {user}.'**
  String adminBlockedDone(String user);

  /// Unblock done.
  ///
  /// In ca, this message translates to:
  /// **'S\'ha desbloquejat {user}.'**
  String adminUnblockedDone(String user);

  /// Warning sent.
  ///
  /// In ca, this message translates to:
  /// **'S\'ha enviat l\'avís a {user}.'**
  String adminWarningSent(String user);

  /// Admin panel: generic action error.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut completar l\'acció. Torna-ho a provar.'**
  String get adminActionError;

  /// Block: the account was already blocked (409).
  ///
  /// In ca, this message translates to:
  /// **'Aquest usuari ja estava bloquejat.'**
  String get adminAlreadyBlocked;

  /// Unblock: the account was not blocked (409).
  ///
  /// In ca, this message translates to:
  /// **'Aquest usuari ja no estava bloquejat.'**
  String get adminNotBlocked;

  /// Block: an administrator cannot be blocked (409).
  ///
  /// In ca, this message translates to:
  /// **'No es pot bloquejar un administrador.'**
  String get adminCannotBlockAdmin;

  /// Admin panel: the user no longer exists (404).
  ///
  /// In ca, this message translates to:
  /// **'Aquest usuari ja no existeix.'**
  String get adminUserNotFound;

  /// Moderation history: filter without type.
  ///
  /// In ca, this message translates to:
  /// **'Totes'**
  String get adminHistoryFilterAll;

  /// Moderation history: blocks filter.
  ///
  /// In ca, this message translates to:
  /// **'Bloquejos'**
  String get adminHistoryFilterBlock;

  /// Moderation history: unblocks filter.
  ///
  /// In ca, this message translates to:
  /// **'Desbloquejos'**
  String get adminHistoryFilterUnblock;

  /// Moderation history: warnings filter.
  ///
  /// In ca, this message translates to:
  /// **'Avisos'**
  String get adminHistoryFilterWarning;

  /// Moderation history: an administrator has blocked a user.
  ///
  /// In ca, this message translates to:
  /// **'{admin} ha bloquejat {user}'**
  String adminHistoryBlock(String admin, String user);

  /// Moderation history: an administrator has unblocked a user.
  ///
  /// In ca, this message translates to:
  /// **'{admin} ha desbloquejat {user}'**
  String adminHistoryUnblock(String admin, String user);

  /// Moderation history: an administrator has sent a warning.
  ///
  /// In ca, this message translates to:
  /// **'{admin} ha enviat un avís a {user}'**
  String adminHistoryWarning(String admin, String user);

  /// Moderation history: account that no longer exists.
  ///
  /// In ca, this message translates to:
  /// **'un compte eliminat'**
  String get adminHistoryDeletedUser;

  /// Moderation history: date and time of an action.
  ///
  /// In ca, this message translates to:
  /// **'{date} a les {time}'**
  String adminHistoryDate(String date, String time);

  /// Moderation history: no actions.
  ///
  /// In ca, this message translates to:
  /// **'No hi ha cap acció de moderació.'**
  String get adminHistoryEmpty;

  /// Moderation history: load error.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut carregar l\'historial.'**
  String get adminHistoryLoadError;

  /// User list: open the moderation history of a user.
  ///
  /// In ca, this message translates to:
  /// **'Historial de moderació'**
  String get adminActionHistory;

  /// User page: title with their name.
  ///
  /// In ca, this message translates to:
  /// **'Historial de {user}'**
  String adminUserHistoryTitle(String user);

  /// Panel summary: title.
  ///
  /// In ca, this message translates to:
  /// **'Estat del sistema'**
  String get adminSummaryTitle;

  /// Panel summary: reload the data.
  ///
  /// In ca, this message translates to:
  /// **'Actualitza'**
  String get adminSummaryRefresh;

  /// Panel summary: load error.
  ///
  /// In ca, this message translates to:
  /// **'No s\'han pogut carregar les dades del sistema.'**
  String get adminSummaryLoadError;

  /// Panel summary: time of the data.
  ///
  /// In ca, this message translates to:
  /// **'Dades de les {time}'**
  String adminSummaryGeneratedAt(String time);

  /// Panel summary: total number of users.
  ///
  /// In ca, this message translates to:
  /// **'Usuaris registrats'**
  String get adminStatUsers;

  /// Panel summary: administrators and blocked accounts.
  ///
  /// In ca, this message translates to:
  /// **'{admins} administradors · {blocked} bloquejats'**
  String adminStatUsersDetail(String admins, String blocked);

  /// Panel summary: events in the catalog (not archived).
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniments al catàleg'**
  String get adminStatEvents;

  /// Panel summary: archived events.
  ///
  /// In ca, this message translates to:
  /// **'{archived} arxivats'**
  String adminStatEventsDetail(String archived);

  /// Panel summary: last sync of the Agenda Cultural.
  ///
  /// In ca, this message translates to:
  /// **'Última sincronització de l\'Agenda Cultural'**
  String get adminSyncTitle;

  /// Panel summary: the sync has never run.
  ///
  /// In ca, this message translates to:
  /// **'Encara no s\'ha fet cap sincronització.'**
  String get adminSyncNever;

  /// Sync result: successful.
  ///
  /// In ca, this message translates to:
  /// **'Correcta'**
  String get adminSyncSuccess;

  /// Sync result: it failed and will be retried.
  ///
  /// In ca, this message translates to:
  /// **'Pendent de reintent'**
  String get adminSyncRetryScheduled;

  /// Sync result: it failed.
  ///
  /// In ca, this message translates to:
  /// **'Ha fallat'**
  String get adminSyncFailed;

  /// Sync result: unknown status.
  ///
  /// In ca, this message translates to:
  /// **'Estat desconegut'**
  String get adminSyncUnknown;

  /// Sync: when it will be retried.
  ///
  /// In ca, this message translates to:
  /// **'Proper intent: {date}'**
  String adminSyncNextRetry(String date);

  /// Sync: counters of the last run.
  ///
  /// In ca, this message translates to:
  /// **'{read} llegits · {inserted} nous · {updated} actualitzats · {errors} errors'**
  String adminSyncCounts(
    String read,
    String inserted,
    String updated,
    String errors,
  );

  /// Placeholder of the Home header search field
  ///
  /// In ca, this message translates to:
  /// **'Cerca esdeveniments, llocs'**
  String get homeSearchHint;

  /// Tooltip of the Home header profile button
  ///
  /// In ca, this message translates to:
  /// **'Obrir el perfil'**
  String get homeOpenProfile;

  /// Tooltip to clear the Home header search field
  ///
  /// In ca, this message translates to:
  /// **'Esborrar la cerca'**
  String get homeClearSearch;

  /// Label of events that have already ended (favorites, activity, history and detail).
  ///
  /// In ca, this message translates to:
  /// **'Finalitzat'**
  String get eventFinished;

  /// Detail notice of an event that has already ended.
  ///
  /// In ca, this message translates to:
  /// **'Aquest esdeveniment ja ha acabat.'**
  String get eventFinishedNotice;

  /// Google sign-in (H.U #233, #316/#317): title of the first access screen.
  ///
  /// In ca, this message translates to:
  /// **'Tria el teu nom d\'usuari'**
  String get googleUsernameTitle;

  /// Google sign-in (H.U #233, #316/#317): text of the first access screen.
  ///
  /// In ca, this message translates to:
  /// **'És el primer cop que entres amb Google. Tria el nom amb què et veuran els altres usuaris i accepta els termes.'**
  String get googleUsernameIntro;

  /// Google sign-in (H.U #233, #316/#317): button that creates the account.
  ///
  /// In ca, this message translates to:
  /// **'Crea el compte'**
  String get googleUsernameSubmit;

  /// Google sign-in (H.U #233, #316/#317): title of the dialog to link an existing account.
  ///
  /// In ca, this message translates to:
  /// **'Ja tens un compte amb aquest correu'**
  String get googleLinkTitle;

  /// Google sign-in (H.U #233, #316/#317): text of the linking dialog.
  ///
  /// In ca, this message translates to:
  /// **'Escriu la contrasenya del teu compte de Caliu per vincular-hi Google. Després podràs entrar de les dues maneres.'**
  String get googleLinkBody;

  /// Google sign-in (H.U #233, #316/#317): button of the linking dialog.
  ///
  /// In ca, this message translates to:
  /// **'Vincula'**
  String get googleLinkSubmit;

  /// Google sign-in (H.U #233, #316/#317): Google error when choosing the account.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut iniciar sessió amb Google. Torna-ho a provar.'**
  String get googleSignInFailed;

  /// Google sign-in (H.U #233, #316/#317): the backend does not accept the token (401).
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut confirmar el compte de Google. Torna-ho a provar.'**
  String get googleTokenRejected;

  /// Google sign-in (H.U #233, #316/#317): the backend does not have Google configured (503).
  ///
  /// In ca, this message translates to:
  /// **'L\'accés amb Google no està disponible ara mateix.'**
  String get googleUnavailable;

  /// Google sign-in (H.U #233, #316/#317): wrong password when linking (403).
  ///
  /// In ca, this message translates to:
  /// **'La contrasenya no és correcta.'**
  String get googleLinkWrongPassword;

  /// Google sign-in (H.U #233, #316/#317): first access: a username must be chosen (409).
  ///
  /// In ca, this message translates to:
  /// **'Tria un nom d\'usuari per crear el compte.'**
  String get googleRegistrationRequired;

  /// Sign-in (with password or with Google) of an account blocked by an administrator (H.U #235, task #325).
  ///
  /// In ca, this message translates to:
  /// **'El teu compte està bloquejat. Si creus que és un error, posa\'t en contacte amb l\'equip de Caliu.'**
  String get authAccountBlocked;

  /// Google sign-in button on the login screen (H.U #233, task #315).
  ///
  /// In ca, this message translates to:
  /// **'Continua amb Google'**
  String get googleContinue;

  /// Separator between the password login and the Google one (task #315).
  ///
  /// In ca, this message translates to:
  /// **'o'**
  String get loginOr;

  /// Interface text: mobilityTitle.
  ///
  /// In ca, this message translates to:
  /// **'COM ARRIBAR-HI'**
  String get mobilityTitle;

  /// Interface text: mobilityShow.
  ///
  /// In ca, this message translates to:
  /// **'Veure mobilitat'**
  String get mobilityShow;

  /// Interface text: mobilityScreenTitle.
  ///
  /// In ca, this message translates to:
  /// **'Mobilitat sostenible'**
  String get mobilityScreenTitle;

  /// Interface text: mobilityRoute.
  ///
  /// In ca, this message translates to:
  /// **'Ruta'**
  String get mobilityRoute;

  /// Interface text: mobilitySource.
  ///
  /// In ca, this message translates to:
  /// **'Dades de mobilitat de WayGo'**
  String get mobilitySource;

  /// Detail: explains that mobility is only available in Barcelona.
  ///
  /// In ca, this message translates to:
  /// **'Les opcions de mobilitat sostenible (Bicing, AMBici i punts de recàrrega) de moment només estan disponibles per als esdeveniments de Barcelona.'**
  String get mobilityOutOfArea;

  /// Interface text: mobilityBikeStation.
  ///
  /// In ca, this message translates to:
  /// **'Estació de bici'**
  String get mobilityBikeStation;

  /// Interface text: mobilityChargingPoint.
  ///
  /// In ca, this message translates to:
  /// **'Punt de recàrrega'**
  String get mobilityChargingPoint;

  /// Interface text: mobilityBikeStationsWithin.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 estació de bici a menys de {meters} m} other{{count} estacions de bici a menys de {meters} m}}'**
  String mobilityBikeStationsWithin(int count, int meters);

  /// Interface text: mobilityFreeSlots.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, =0{Cap ancoratge lliure} one{1 ancoratge lliure} other{{count} ancoratges lliures}}'**
  String mobilityFreeSlots(int count);

  /// Interface text: mobilityChargingPointsWithin.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 punt de recàrrega a menys de {meters} m} other{{count} punts de recàrrega a menys de {meters} m}}'**
  String mobilityChargingPointsWithin(int count, int meters);

  /// Interface text: mobilityNearbyPoints.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 punt de mobilitat sostenible a la zona} other{{count} punts de mobilitat sostenible a la zona}}'**
  String mobilityNearbyPoints(int count);

  /// Interface text: mobilityDistance.
  ///
  /// In ca, this message translates to:
  /// **'a {meters} m'**
  String mobilityDistance(int meters);

  /// Interface text: mobilityBikeDetails.
  ///
  /// In ca, this message translates to:
  /// **'{electric} elèctriques · {mechanical} mecàniques · {slots} ancoratges'**
  String mobilityBikeDetails(int electric, int mechanical, int slots);

  /// Interface text: mobilityChargerDetails.
  ///
  /// In ca, this message translates to:
  /// **'{available} de {total} connectors lliures'**
  String mobilityChargerDetails(int available, int total);

  /// Google sign-in (H.U #233, task #317): notice when the user cancels the flow.
  ///
  /// In ca, this message translates to:
  /// **'Has cancel·lat l\'accés amb Google. Pots tornar-ho a provar quan vulguis.'**
  String get googleSignInCancelled;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Selecciona'**
  String get favoritesSelect;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, =0{Cap seleccionat} one{1 seleccionat} other{{count} seleccionats}}'**
  String favoritesSelectedCount(int count);

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Selecciona-ho tot'**
  String get favoritesSelectAll;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Cancel·la la selecció'**
  String get favoritesCancelSelection;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Comparteix'**
  String get favoritesShareSelected;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Pots compartir fins a {max} esdeveniments en un enllaç.'**
  String favoritesSelectionLimit(int max);

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Creant l’enllaç…'**
  String get shareLinkCreating;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{Mira aquest esdeveniment a Caliu: {url}} other{Mira aquests {count} esdeveniments a Caliu: {url}}}'**
  String shareLinkText(int count, String url);

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 esdeveniment ja no existeix i no s’ha inclòs a l’enllaç.} other{{count} esdeveniments ja no existeixen i no s’han inclòs a l’enllaç.}}'**
  String shareLinkDropped(int count);

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Comparteix els teus plans'**
  String get shareLinkLoginTitle;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Inicia sessió per crear un enllaç amb els esdeveniments que triïs.'**
  String get shareLinkLoginBody;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'La sessió ha caducat. Torna a iniciar sessió per compartir.'**
  String get shareLinkSessionExpired;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut crear l’enllaç amb aquesta selecció. Revisa-la i torna-ho a provar.'**
  String get shareLinkInvalidEvents;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Els esdeveniments triats ja no existeixen.'**
  String get shareLinkEventsNotFound;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Has creat massa enllaços en poc temps. Espera un minut i torna-ho a provar.'**
  String get shareLinkRateLimited;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Ara mateix no es pot crear l’enllaç. Torna-ho a provar.'**
  String get shareLinkUnavailable;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut connectar per crear l’enllaç. Revisa la connexió i torna-ho a provar.'**
  String get shareLinkNetworkError;

  /// Multiple selection and shared link (#345, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut crear l’enllaç. Torna-ho a provar.'**
  String get shareLinkError;

  /// Shared plan opened from a link (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Pla compartit'**
  String get sharedPlanTitle;

  /// Shared plan opened from a link (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 esdeveniment} other{{count} esdeveniments}}'**
  String sharedPlanCount(int count);

  /// Shared plan opened from a link (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, one{1 esdeveniment ja no existeix.} other{{count} esdeveniments ja no existeixen.}}'**
  String sharedPlanMissing(int count);

  /// Shared plan opened from a link (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Aquest enllaç no existeix'**
  String get sharedPlanNotFound;

  /// Shared plan opened from a link (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Comprova que l’enllaç estigui sencer o demana’n un de nou.'**
  String get sharedPlanNotFoundBody;

  /// Shared plan opened from a link (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'Aquest pla ja no està disponible'**
  String get sharedPlanEmpty;

  /// Shared plan opened from a link (#346, HU #238).
  ///
  /// In ca, this message translates to:
  /// **'No s’ha pogut carregar el pla. Comprova la connexió i torna-ho a provar.'**
  String get sharedPlanError;

  /// Name of the «first-event» medal of the achievements catalog.
  ///
  /// In ca, this message translates to:
  /// **'Primeres passes'**
  String get achievementFirstEventTitle;

  /// Rule of the «first-event» medal. target: number to reach.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Assisteix al teu primer acte cultural.} other{Assisteix a {target} actes culturals.}}'**
  String achievementFirstEventDescription(int target);

  /// Name of the «explorer» medal of the achievements catalog.
  ///
  /// In ca, this message translates to:
  /// **'Explorador cultural'**
  String get achievementExplorerTitle;

  /// Rule of the «explorer» medal. target: number to reach.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Assisteix a {target} acte cultural.} other{Assisteix a {target} actes culturals.}}'**
  String achievementExplorerDescription(int target);

  /// Name of the «museums» medal of the achievements catalog.
  ///
  /// In ca, this message translates to:
  /// **'Amant dels museus'**
  String get achievementMuseumsTitle;

  /// Rule of the «museums» medal. target: number to reach.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Assisteix a {target} exposició.} other{Assisteix a {target} exposicions.}}'**
  String achievementMuseumsDescription(int target);

  /// Name of the «fairs» medal of the achievements catalog.
  ///
  /// In ca, this message translates to:
  /// **'Fira rere fira'**
  String get achievementFairsTitle;

  /// Rule of the «fairs» medal. target: number to reach.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Assisteix a {target} fira.} other{Assisteix a {target} fires.}}'**
  String achievementFairsDescription(int target);

  /// Name of the «collector» medal of the achievements catalog.
  ///
  /// In ca, this message translates to:
  /// **'Col·leccionista'**
  String get achievementCollectorTitle;

  /// Rule of the «collector» medal. target: number to reach.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Desa {target} esdeveniment a Preferits.} other{Desa {target} esdeveniments a Preferits.}}'**
  String achievementCollectorDescription(int target);

  /// Name of the «social» medal of the achievements catalog.
  ///
  /// In ca, this message translates to:
  /// **'Ànima social'**
  String get achievementSocialTitle;

  /// Rule of the «social» medal. target: number to reach.
  ///
  /// In ca, this message translates to:
  /// **'{target, plural, one{Segueix {target} persona de la comunitat.} other{Segueix {target} persones de la comunitat.}}'**
  String achievementSocialDescription(int target);

  /// Event category or tag «Música» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Música'**
  String get eventLabelMusic;

  /// Event category or tag «Teatre» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Teatre'**
  String get eventLabelTheater;

  /// Event category or tag «Gastronomia» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Gastronomia'**
  String get eventLabelGastronomy;

  /// Event category or tag «Arts» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Arts'**
  String get eventLabelArts;

  /// Event category or tag «Esports» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Esports'**
  String get eventLabelSports;

  /// Event category or tag «Menjar i beguda» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Menjar i beguda'**
  String get eventLabelFoodAndDrink;

  /// Event category or tag «Nit» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Nit'**
  String get eventLabelNightlife;

  /// Event category or tag «Tallers» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Tallers'**
  String get eventLabelWorkshops;

  /// Event category or tag «Comèdia» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Comèdia'**
  String get eventLabelComedy;

  /// Event category or tag «A l’aire lliure» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'A l’aire lliure'**
  String get eventLabelOutdoors;

  /// Event category or tag «Infantil» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Infantil'**
  String get eventLabelKids;

  /// Event category or tag «Concerts» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Concerts'**
  String get eventLabelConcerts;

  /// Event category or tag «Exposicions» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Exposicions'**
  String get eventLabelExhibitions;

  /// Event category or tag «Nadal» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Nadal'**
  String get eventLabelChristmas;

  /// Event category or tag «Commemoracions» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Commemoracions'**
  String get eventLabelCommemorations;

  /// Event category or tag «Rutes i visites» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Rutes i visites'**
  String get eventLabelToursAndVisits;

  /// Event category or tag «Dansa» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Dansa'**
  String get eventLabelDance;

  /// Event category or tag «Festivals i mostres» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Festivals i mostres'**
  String get eventLabelFestivals;

  /// Event category or tag «Conferències» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Conferències'**
  String get eventLabelTalks;

  /// Event category or tag «Fires i mercats» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Fires i mercats'**
  String get eventLabelFairsAndMarkets;

  /// Event category or tag «Circ» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Circ'**
  String get eventLabelCircus;

  /// Event category or tag «Any Gaudí» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Any Gaudí'**
  String get eventLabelGaudiYear;

  /// Event category or tag «Festes» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Festes'**
  String get eventLabelFestivities;

  /// Event category or tag «Cicles» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Cicles'**
  String get eventLabelSeries;

  /// Event category or tag «Òpera» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Òpera'**
  String get eventLabelOpera;

  /// Event category or tag «Cursos» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Cursos'**
  String get eventLabelCourses;

  /// Event category or tag «Cultura digital» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Cultura digital'**
  String get eventLabelDigitalCulture;

  /// Event category or tag «Màgia» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Màgia'**
  String get eventLabelMagic;

  /// Event category or tag «Gegants» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Gegants'**
  String get eventLabelGiants;

  /// Event category or tag «Sardanes» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Sardanes'**
  String get eventLabelSardanas;

  /// Event category or tag «Activitats virtuals» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Activitats virtuals'**
  String get eventLabelVirtualActivities;

  /// Event category or tag «Música clàssica» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Música clàssica'**
  String get eventLabelClassicalMusic;

  /// Event category or tag «Jazz» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Jazz'**
  String get eventLabelJazz;

  /// Event category or tag «Cinema» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Cinema'**
  String get eventLabelCinema;

  /// Event category or tag «Festes populars» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Festes populars'**
  String get eventLabelPopularFestivals;

  /// Event category or tag «Família» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Família'**
  String get eventLabelFamily;

  /// Event category or tag «Cultura popular» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Cultura popular'**
  String get eventLabelFolkCulture;

  /// Event category or tag «Literatura» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Literatura'**
  String get eventLabelLiterature;

  /// Event category or tag «Fires» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Fires'**
  String get eventLabelFairs;

  /// Event category or tag «Espectacles» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Espectacles'**
  String get eventLabelShows;

  /// Event category or tag «Divulgació» (the backend sends it in Catalan).
  ///
  /// In ca, this message translates to:
  /// **'Divulgació'**
  String get eventLabelOutreach;

  /// Title of the Help usage guides screen (#413, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Guies d’ús'**
  String get helpGuidesTitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Trobar esdeveniments'**
  String get helpGuideSearchTitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Cerca, filtres i mapa'**
  String get helpGuideSearchSubtitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Cerca per paraules'**
  String get helpGuideSearchStep1Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'A l’Inici, escriu al camp «Cerca esdeveniments, llocs» el nom d’un acte, d’un lloc o d’un artista.'**
  String get helpGuideSearchStep1Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Obre els filtres'**
  String get helpGuideSearchStep2Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca «Filtrar» per triar categories, preu, data i hora, comarca o municipi i un radi de distància.'**
  String get helpGuideSearchStep2Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Aplica els filtres'**
  String get helpGuideSearchStep3Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca «Aplicar filtres» per veure els resultats. Amb «Restablir tot» els treus tots alhora.'**
  String get helpGuideSearchStep3Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Explora el mapa'**
  String get helpGuideSearchStep4Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'A la pestanya «Mapa», toca un grup de marcadors per apropar-t’hi i «Centrar a la meva ubicació» per tornar on ets.'**
  String get helpGuideSearchStep4Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Obre la fitxa'**
  String get helpGuideSearchStep5Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca un marcador o un resultat per veure’n la previsualització i, després, la fitxa completa de l’esdeveniment.'**
  String get helpGuideSearchStep5Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Preferits i enllaços compartits'**
  String get helpGuideFavoritesTitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Desa esdeveniments i comparteix-los amb un enllaç'**
  String get helpGuideFavoritesSubtitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Desa un esdeveniment'**
  String get helpGuideFavoritesStep1Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca el cor d’una targeta o de la fitxa. Si el tornes a tocar, el treus dels preferits.'**
  String get helpGuideFavoritesStep1Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Consulta els preferits'**
  String get helpGuideFavoritesStep2Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Ves a Perfil, pestanya «Guardats». Llisca un esdeveniment cap al costat per treure’l.'**
  String get helpGuideFavoritesStep2Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Tria’n uns quants'**
  String get helpGuideFavoritesStep3Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'A «Guardats», toca «Selecciona» o mantén premut un esdeveniment, i marca’n fins a {max}.'**
  String helpGuideFavoritesStep3Body(int max);

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Comparteix l’enllaç'**
  String get helpGuideFavoritesStep4Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca «Comparteix» per crear un enllaç i envia’l per l’app que vulguis.'**
  String get helpGuideFavoritesStep4Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Obre un pla compartit'**
  String get helpGuideFavoritesStep5Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Qui obri l’enllaç veurà el «Pla compartit» amb els esdeveniments que has triat.'**
  String get helpGuideFavoritesStep5Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'«Hi aniré» i check-in'**
  String get helpGuideGoingTitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Planifica els teus plans i confirma que hi has anat'**
  String get helpGuideGoingSubtitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Marca «Hi aniré»'**
  String get helpGuideGoingStep1Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'A la fitxa de l’esdeveniment, toca «Hi aniré». El botó passa a dir «Hi aniràs».'**
  String get helpGuideGoingStep1Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Revisa els teus plans'**
  String get helpGuideGoingStep2Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Els trobaràs a Perfil, pestanya «Hi aniré», i al «Calendari» de la pestanya «Compte».'**
  String get helpGuideGoingStep2Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Fes check-in'**
  String get helpGuideGoingStep3Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Quan hi siguis, toca «Fer check-in» a la fitxa. Has d’estar a menys de {meters} m, des de {minutes} minuts abans de l’inici fins a {minutes} minuts després de la fi.'**
  String helpGuideGoingStep3Body(int meters, int minutes);

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Consulta l’historial'**
  String get helpGuideGoingStep4Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Els esdeveniments on has fet check-in queden a Perfil, pestanya «Historial», quan s’acaben.'**
  String get helpGuideGoingStep4Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Xat de l’esdeveniment'**
  String get helpGuideEventChatTitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Parla amb la resta d’assistents'**
  String get helpGuideEventChatSubtitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Qui hi pot entrar'**
  String get helpGuideEventChatStep1Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Qui ha marcat «Hi aniré» o hi ha fet check-in. S’obre amb el botó «Xat» de la fitxa.'**
  String get helpGuideEventChatStep1Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Missatges'**
  String get helpGuideEventChatStep2Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Escriu a «Escriu un missatge…» i toca «Enviar». Si un missatge no surt, toca «No enviat · Tornar a provar».'**
  String get helpGuideEventChatStep2Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Esborrar un missatge'**
  String get helpGuideEventChatStep3Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Mantén premut un missatge teu i tria «Esborrar el missatge». La resta veurà «Missatge retirat per l’autor».'**
  String get helpGuideEventChatStep3Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Avisos de missatges'**
  String get helpGuideEventChatStep4Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Amb «Missatges del xat» activat a les notificacions del Perfil, t’avisem dels missatges nous. Si toques l’avís, s’obre el xat.'**
  String get helpGuideEventChatStep4Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Assistent de plans'**
  String get helpGuideAssistantTitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Demana plans al xatbot de Caliu'**
  String get helpGuideAssistantSubtitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Preguntes'**
  String get helpGuideAssistantStep1Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'A la pestanya «Xat», pregunta què fer, on i quan amb les teves paraules, per exemple «Concerts gratuïts aquesta setmana».'**
  String get helpGuideAssistantStep1Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Filtres entesos'**
  String get helpGuideAssistantStep2Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Sota la resposta, «He entès:» mostra la data, el preu o el públic que l’assistent ha tret de la pregunta.'**
  String get helpGuideAssistantStep2Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Itineraris'**
  String get helpGuideAssistantStep3Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Si demanes un pla amb diverses parades, l’assistent proposa un «Itinerari». Toca «Veure la ruta a Google Maps» per seguir-lo.'**
  String get helpGuideAssistantStep3Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Converses'**
  String get helpGuideAssistantStep4Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Amb «Nova conversa» en comences una altra. Les anteriors són a l’«Historial de converses».'**
  String get helpGuideAssistantStep4Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Assoliments'**
  String get helpGuideAchievementsTitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Medalles per anar a esdeveniments'**
  String get helpGuideAchievementsSubtitle;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Medalles'**
  String get helpGuideAchievementsStep1Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Les trobaràs a «Assoliments», a la pestanya «Compte» del Perfil: de color les aconseguides i en gris les que encara no.'**
  String get helpGuideAchievementsStep1Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Progrés'**
  String get helpGuideAchievementsStep2Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Toca una medalla per veure què demana i quant et falta per aconseguir-la.'**
  String get helpGuideAchievementsStep2Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Com es guanyen'**
  String get helpGuideAchievementsStep3Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Només compten les assistències confirmades: cada «Fer check-in» suma al progrés de les medalles.'**
  String get helpGuideAchievementsStep3Body;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Medalla nova'**
  String get helpGuideAchievementsStep4Title;

  /// Help usage guides (#414, HU #412).
  ///
  /// In ca, this message translates to:
  /// **'Quan un check-in en desbloqueja una, surt un avís amb «Veure assoliments».'**
  String get helpGuideAchievementsStep4Body;

  /// Title of the Help and of the profile entry.
  ///
  /// In ca, this message translates to:
  /// **'Ajuda'**
  String get helpTitle;

  /// Title of the FAQ section.
  ///
  /// In ca, this message translates to:
  /// **'Preguntes freqüents'**
  String get helpFaqsTitle;

  /// Hint text of the FAQ search field.
  ///
  /// In ca, this message translates to:
  /// **'Busca preguntes'**
  String get helpFaqSearchHint;

  /// FAQ: no results.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha trobat cap pregunta'**
  String get helpFaqEmpty;

  /// Question category: all.
  ///
  /// In ca, this message translates to:
  /// **'Totes'**
  String get helpFaqCategoryAll;

  /// Question category.
  ///
  /// In ca, this message translates to:
  /// **'Esdeveniments'**
  String get helpFaqCategoryEvents;

  /// Question category.
  ///
  /// In ca, this message translates to:
  /// **'Agenda i assistència'**
  String get helpFaqCategoryAgenda;

  /// Question category.
  ///
  /// In ca, this message translates to:
  /// **'Comunitat'**
  String get helpFaqCategoryCommunity;

  /// Question category.
  ///
  /// In ca, this message translates to:
  /// **'Check-in i assoliments'**
  String get helpFaqCategoryAchievements;

  /// Question category.
  ///
  /// In ca, this message translates to:
  /// **'Compte i privacitat'**
  String get helpFaqCategoryAccount;

  /// Question category.
  ///
  /// In ca, this message translates to:
  /// **'Problemes tècnics'**
  String get helpFaqCategoryTechnical;

  /// Help: helpFaqFindQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com trobo plans que m\'interessin?'**
  String get helpFaqFindQuestion;

  /// Help: helpFaqFindAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A Inici pots buscar per paraula i filtrar per data, lloc o categoria, i a «Per a tu» tens recomanacions segons els teus gustos. A Mapa veus els esdeveniments que tens a prop.'**
  String get helpFaqFindAnswer;

  /// Help: helpFaqMobilityQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Per què no em surt «Com arribar-hi»?'**
  String get helpFaqMobilityQuestion;

  /// Help: helpFaqMobilityAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Les opcions de mobilitat sostenible (Bicing, AMBici i punts de recàrrega) les dona el servei WayGo i de moment només estan disponibles per als esdeveniments de {area}. També cal que l\'esdeveniment tingui la ubicació exacta.'**
  String helpFaqMobilityAnswer(String area);

  /// Help: helpFaqFinishedQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Què vol dir «Finalitzat»?'**
  String get helpFaqFinishedQuestion;

  /// Help: helpFaqFinishedAnswer.
  ///
  /// In ca, this message translates to:
  /// **'L\'esdeveniment ja s\'ha acabat. El pots continuar consultant, però ja no hi pots fer check-in.'**
  String get helpFaqFinishedAnswer;

  /// Help: helpFaqDataQuestion.
  ///
  /// In ca, this message translates to:
  /// **'D\'on surten els esdeveniments?'**
  String get helpFaqDataQuestion;

  /// Help: helpFaqDataAnswer.
  ///
  /// In ca, this message translates to:
  /// **'De l\'Agenda Cultural de les dades obertes de la Generalitat de Catalunya. Caliu l\'actualitza cada dia; si una dada no és correcta, consulta la web oficial de l\'esdeveniment.'**
  String get helpFaqDataAnswer;

  /// Help: helpFaqSaveQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com guardo un esdeveniment?'**
  String get helpFaqSaveQuestion;

  /// Help: helpFaqSaveAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A la fitxa de l\'esdeveniment, toca «Desar». El trobaràs a Perfil › Guardats.'**
  String get helpFaqSaveAnswer;

  /// Help: helpFaqGoingQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Què vol dir «Hi aniré»?'**
  String get helpFaqGoingQuestion;

  /// Help: helpFaqGoingAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Que penses anar-hi. L\'esdeveniment surt a Perfil › Hi aniré, pots entrar al seu xat i reps els recordatoris abans que comenci.'**
  String get helpFaqGoingAnswer;

  /// Help: helpFaqRemindersQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Quan rebré els recordatoris?'**
  String get helpFaqRemindersQuestion;

  /// Help: helpFaqRemindersAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Si has marcat «Hi aniré», reps un avís el dia abans a les {dayBeforeHour}:00 i un altre {minutes} minuts abans de començar. Si l\'esdeveniment no té hora, el segon avís arriba a les {allDayHour}:00 del mateix dia.'**
  String helpFaqRemindersAnswer(int dayBeforeHour, int minutes, int allDayHour);

  /// Help: helpFaqCalendarQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com afegeixo un esdeveniment al calendari?'**
  String get helpFaqCalendarQuestion;

  /// Help: helpFaqCalendarAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A la fitxa, toca «Afegir al calendari» per portar-lo al calendari del mòbil. A Perfil › Compte › Calendari tens també el calendari de Caliu amb els teus plans.'**
  String get helpFaqCalendarAnswer;

  /// Help: helpFaqShareQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com comparteixo plans amb algú?'**
  String get helpFaqShareQuestion;

  /// Help: helpFaqShareAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Un esdeveniment sol: botó de compartir de la fitxa. Diversos: a Perfil › Guardats, toca «Selecciona», marca\'ls i toca «Comparteix». Qui obri l\'enllaç els veurà encara que no tingui Caliu.'**
  String get helpFaqShareAnswer;

  /// Help: helpFaqChatQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Qui pot escriure al xat d\'un esdeveniment?'**
  String get helpFaqChatQuestion;

  /// Help: helpFaqChatAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Les persones que hi han marcat «Hi aniré» o que hi han fet check-in. Pots eliminar els teus missatges mantenint-los premuts.'**
  String get helpFaqChatAnswer;

  /// Help: helpFaqFollowQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com segueixo altres persones?'**
  String get helpFaqFollowQuestion;

  /// Help: helpFaqFollowAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A Perfil › Social, busca el seu nom d\'usuari, obre el perfil i toca «Seguir».'**
  String get helpFaqFollowAnswer;

  /// Help: helpFaqAssistantQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Què és l\'assistent de la pestanya Xat?'**
  String get helpFaqAssistantQuestion;

  /// Help: helpFaqAssistantAnswer.
  ///
  /// In ca, this message translates to:
  /// **'És un assistent amb intel·ligència artificial que et proposa esdeveniments de Caliu. Demana-li el que vulguis, per exemple «un pla per dissabte a la tarda a prop de Girona».'**
  String get helpFaqAssistantAnswer;

  /// Help: helpFaqCheckInQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Per què no puc fer check-in?'**
  String get helpFaqCheckInQuestion;

  /// Help: helpFaqCheckInAnswer.
  ///
  /// In ca, this message translates to:
  /// **'El check-in comprova que ets a l\'esdeveniment. Has de ser a menys de {meters} m del lloc, des de {minutes} minuts abans que comenci fins a {minutes} minuts després que acabi, i amb la ubicació activada i prou precisa. Si ets a dins d\'un edifici, prova-ho a prop d\'una finestra o a l\'entrada.'**
  String helpFaqCheckInAnswer(int meters, int minutes);

  /// Help: helpFaqAchievementsQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com aconsegueixo assoliments?'**
  String get helpFaqAchievementsQuestion;

  /// Help: helpFaqAchievementsAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Fent check-in als esdeveniments, guardant-ne als preferits i seguint altres persones. A Perfil › Compte › Assoliments veus el progrés de cadascun.'**
  String get helpFaqAchievementsAnswer;

  /// Help: helpFaqLanguageQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com canvio l\'idioma?'**
  String get helpFaqLanguageQuestion;

  /// Help: helpFaqLanguageAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A Perfil › Compte › Idioma. Pots triar català, castellà, anglès o l\'idioma del dispositiu.'**
  String get helpFaqLanguageAnswer;

  /// Help: helpFaqPasswordQuestion.
  ///
  /// In ca, this message translates to:
  /// **'He oblidat la contrasenya'**
  String get helpFaqPasswordQuestion;

  /// Help: helpFaqPasswordAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A la pantalla d\'inici de sessió, toca «He oblidat la contrasenya». Rebràs un correu amb un codi que has d\'enganxar a l\'app abans de 30 minuts per posar-ne una de nova. No el comparteixis amb ningú.'**
  String get helpFaqPasswordAnswer;

  /// Help: helpFaqNotificationsQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com trio quines notificacions rebo?'**
  String get helpFaqNotificationsQuestion;

  /// Help: helpFaqNotificationsAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Amb la sessió iniciada, a Perfil › Compte › Notificacions pots activar o desactivar cada tipus d\'avís.'**
  String get helpFaqNotificationsAnswer;

  /// Help: helpFaqDeleteQuestion.
  ///
  /// In ca, this message translates to:
  /// **'Com elimino el meu compte?'**
  String get helpFaqDeleteQuestion;

  /// Help: helpFaqDeleteAnswer.
  ///
  /// In ca, this message translates to:
  /// **'A Perfil › Compte, al final de la targeta del compte, toca «Elimina el compte». S\'esborren el perfil i les teves dades, i no es pot desfer.'**
  String get helpFaqDeleteAnswer;

  /// Help: helpFaqLocationQuestion.
  ///
  /// In ca, this message translates to:
  /// **'L\'app no troba la meva ubicació'**
  String get helpFaqLocationQuestion;

  /// Help: helpFaqLocationAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Comprova que la ubicació del mòbil està activada i que Caliu hi té permís (també a Perfil › Compte › Usar la meva ubicació). Des del navegador, dona permís d\'ubicació a la pàgina a la configuració del navegador i torna-la a carregar.'**
  String get helpFaqLocationAnswer;

  /// Help: helpFaqPushQuestion.
  ///
  /// In ca, this message translates to:
  /// **'No em arriben les notificacions'**
  String get helpFaqPushQuestion;

  /// Help: helpFaqPushAnswer.
  ///
  /// In ca, this message translates to:
  /// **'De moment les notificacions només arriben a l\'app d\'Android, no a la versió web ni a l\'iPhone. Comprova que has acceptat el permís de notificacions i que no les tens desactivades a Perfil › Compte › Notificacions.'**
  String get helpFaqPushAnswer;

  /// Help: helpFaqSlowQuestion.
  ///
  /// In ca, this message translates to:
  /// **'L\'app tarda a carregar'**
  String get helpFaqSlowQuestion;

  /// Help: helpFaqSlowAnswer.
  ///
  /// In ca, this message translates to:
  /// **'Quan fa estona que ningú la fa servir, el servidor de Caliu s\'adorm i la primera càrrega pot trigar fins a un minut. Espera uns segons i torna-ho a provar.'**
  String get helpFaqSlowAnswer;

  /// Help, glossary: helpGlossaryTitle.
  ///
  /// In ca, this message translates to:
  /// **'Glossari'**
  String get helpGlossaryTitle;

  /// Help, glossary: helpGlossarySearchHint.
  ///
  /// In ca, this message translates to:
  /// **'Busca termes'**
  String get helpGlossarySearchHint;

  /// Help, glossary: helpGlossaryEmpty.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha trobat cap terme'**
  String get helpGlossaryEmpty;

  /// Help, glossary: helpTermGoingName.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniré'**
  String get helpTermGoingName;

  /// Help, glossary: helpTermGoingDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Botó per dir que penses anar a un esdeveniment. Activa els recordatoris i et dona accés al seu xat.'**
  String get helpTermGoingDefinition;

  /// Help, glossary: helpTermCheckInName.
  ///
  /// In ca, this message translates to:
  /// **'Check-in'**
  String get helpTermCheckInName;

  /// Help, glossary: helpTermCheckInDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Confirmació que ets a l\'esdeveniment, feta amb la teva ubicació: cal ser a menys de {meters} m del lloc.'**
  String helpTermCheckInDefinition(int meters);

  /// Help, glossary: helpTermAchievementName.
  ///
  /// In ca, this message translates to:
  /// **'Assoliment'**
  String get helpTermAchievementName;

  /// Help, glossary: helpTermAchievementDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Insígnia que guanyes en arribar a un objectiu, com anar a diversos esdeveniments o seguir altres persones.'**
  String get helpTermAchievementDefinition;

  /// Help, glossary: helpTermSavedName.
  ///
  /// In ca, this message translates to:
  /// **'Guardats'**
  String get helpTermSavedName;

  /// Help, glossary: helpTermSavedDefinition.
  ///
  /// In ca, this message translates to:
  /// **'La teva llista d\'esdeveniments desats, a Perfil. Des d\'aquí en pots compartir diversos alhora.'**
  String get helpTermSavedDefinition;

  /// Help, glossary: helpTermSharedLinkName.
  ///
  /// In ca, this message translates to:
  /// **'Enllaç compartit'**
  String get helpTermSharedLinkName;

  /// Help, glossary: helpTermSharedLinkDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Adreça amb un o diversos esdeveniments que pots enviar a qualsevol persona, tingui Caliu o no.'**
  String get helpTermSharedLinkDefinition;

  /// Help, glossary: helpTermEventChatName.
  ///
  /// In ca, this message translates to:
  /// **'Xat de l\'esdeveniment'**
  String get helpTermEventChatName;

  /// Help, glossary: helpTermEventChatDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Conversa entre les persones que hi aniran o que hi han fet check-in.'**
  String get helpTermEventChatDefinition;

  /// Help, glossary: helpTermAssistantName.
  ///
  /// In ca, this message translates to:
  /// **'Assistent de plans'**
  String get helpTermAssistantName;

  /// Help, glossary: helpTermAssistantDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Xat amb intel·ligència artificial, a la pestanya Xat, que et proposa esdeveniments a partir del que li demanes.'**
  String get helpTermAssistantDefinition;

  /// Help, glossary: helpTermForYouName.
  ///
  /// In ca, this message translates to:
  /// **'Per a tu'**
  String get helpTermForYouName;

  /// Help, glossary: helpTermForYouDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Recomanacions d\'esdeveniments segons els teus gustos i la teva activitat.'**
  String get helpTermForYouDefinition;

  /// Help, glossary: helpTermReminderName.
  ///
  /// In ca, this message translates to:
  /// **'Recordatori'**
  String get helpTermReminderName;

  /// Help, glossary: helpTermReminderDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Notificació que reps el dia abans i {minutes} minuts abans d\'un esdeveniment marcat amb «Hi aniré».'**
  String helpTermReminderDefinition(int minutes);

  /// Help, glossary: helpTermCalendarName.
  ///
  /// In ca, this message translates to:
  /// **'Calendari'**
  String get helpTermCalendarName;

  /// Help, glossary: helpTermCalendarDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Vista per dies dels teus plans dins de Caliu, a Perfil › Compte › Calendari.'**
  String get helpTermCalendarDefinition;

  /// Help, glossary: helpTermFollowName.
  ///
  /// In ca, this message translates to:
  /// **'Seguir'**
  String get helpTermFollowName;

  /// Help, glossary: helpTermFollowDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Afegir algú a les persones que segueixes per trobar-lo fàcilment i veure quins esdeveniments teniu en comú.'**
  String get helpTermFollowDefinition;

  /// Help, glossary: helpTermGettingThereName.
  ///
  /// In ca, this message translates to:
  /// **'Com arribar-hi'**
  String get helpTermGettingThereName;

  /// Help, glossary: helpTermGettingThereDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Secció de la fitxa amb les estacions de bici i els punts de recàrrega propers. De moment, només per als esdeveniments de {area}.'**
  String helpTermGettingThereDefinition(String area);

  /// Help, glossary: helpTermFinishedName.
  ///
  /// In ca, this message translates to:
  /// **'Finalitzat'**
  String get helpTermFinishedName;

  /// Help, glossary: helpTermFinishedDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Etiqueta dels esdeveniments que ja s\'han acabat.'**
  String get helpTermFinishedDefinition;

  /// Help, glossary: helpTermAgendaName.
  ///
  /// In ca, this message translates to:
  /// **'Agenda Cultural'**
  String get helpTermAgendaName;

  /// Help, glossary: helpTermAgendaDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Catàleg de dades obertes de la Generalitat de Catalunya d\'on surten els esdeveniments de Caliu. S\'actualitza cada dia.'**
  String get helpTermAgendaDefinition;

  /// Help, glossary: helpTermMapName.
  ///
  /// In ca, this message translates to:
  /// **'Mapa'**
  String get helpTermMapName;

  /// Help, glossary: helpTermMapDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Pestanya amb els esdeveniments situats al voltant de la teva ubicació.'**
  String get helpTermMapDefinition;

  /// Help, glossary: helpTermFiltersName.
  ///
  /// In ca, this message translates to:
  /// **'Filtres'**
  String get helpTermFiltersName;

  /// Help, glossary: helpTermFiltersDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Opcions per acotar la cerca per data, categoria o municipi.'**
  String get helpTermFiltersDefinition;

  /// Help, glossary: helpTermHistoryName.
  ///
  /// In ca, this message translates to:
  /// **'Historial'**
  String get helpTermHistoryName;

  /// Help, glossary: helpTermHistoryDefinition.
  ///
  /// In ca, this message translates to:
  /// **'Pestanya del perfil amb els esdeveniments on has fet check-in.'**
  String get helpTermHistoryDefinition;

  /// Help, quick tutorial: helpTutorialTitle.
  ///
  /// In ca, this message translates to:
  /// **'Tutorial ràpid'**
  String get helpTutorialTitle;

  /// Help, quick tutorial: helpTutorialStepCounter.
  ///
  /// In ca, this message translates to:
  /// **'Pas {current} de {total}'**
  String helpTutorialStepCounter(int current, int total);

  /// Help, quick tutorial: helpTutorialTips.
  ///
  /// In ca, this message translates to:
  /// **'Consells'**
  String get helpTutorialTips;

  /// Help, quick tutorial: helpTutorialPrevious.
  ///
  /// In ca, this message translates to:
  /// **'Anterior'**
  String get helpTutorialPrevious;

  /// Help, quick tutorial: helpTutorialNext.
  ///
  /// In ca, this message translates to:
  /// **'Següent'**
  String get helpTutorialNext;

  /// Help, quick tutorial: helpTutorialFinish.
  ///
  /// In ca, this message translates to:
  /// **'Acaba'**
  String get helpTutorialFinish;

  /// Help, quick tutorial: helpTutorialDoneTitle.
  ///
  /// In ca, this message translates to:
  /// **'Tutorial completat'**
  String get helpTutorialDoneTitle;

  /// Help, quick tutorial: helpTutorialDoneBody.
  ///
  /// In ca, this message translates to:
  /// **'Ja saps el més important de Caliu. Si tens dubtes, consulta les guies i les preguntes freqüents.'**
  String get helpTutorialDoneBody;

  /// Help, quick tutorial: helpTutorialRestart.
  ///
  /// In ca, this message translates to:
  /// **'Torna a veure\'l'**
  String get helpTutorialRestart;

  /// Help, quick tutorial: helpTutorialWelcomeTitle.
  ///
  /// In ca, this message translates to:
  /// **'Benvingut a Caliu'**
  String get helpTutorialWelcomeTitle;

  /// Help, quick tutorial: helpTutorialWelcomeBody.
  ///
  /// In ca, this message translates to:
  /// **'Caliu t\'ajuda a trobar plans culturals arreu de Catalunya, guardar-los i compartir-los.'**
  String get helpTutorialWelcomeBody;

  /// Help, quick tutorial: helpTutorialWelcomeTip1.
  ///
  /// In ca, this message translates to:
  /// **'Pots fer servir l\'app en català, castellà o anglès.'**
  String get helpTutorialWelcomeTip1;

  /// Help, quick tutorial: helpTutorialWelcomeTip2.
  ///
  /// In ca, this message translates to:
  /// **'Amb un compte, els teus plans es guarden al núvol.'**
  String get helpTutorialWelcomeTip2;

  /// Help, quick tutorial: helpTutorialWelcomeTip3.
  ///
  /// In ca, this message translates to:
  /// **'Pots tornar a aquest tutorial des de Perfil › Ajuda.'**
  String get helpTutorialWelcomeTip3;

  /// Help, quick tutorial: helpTutorialDiscoverTitle.
  ///
  /// In ca, this message translates to:
  /// **'Descobreix plans'**
  String get helpTutorialDiscoverTitle;

  /// Help, quick tutorial: helpTutorialDiscoverBody.
  ///
  /// In ca, this message translates to:
  /// **'A Inici busques i filtres esdeveniments, i a Mapa veus els que tens a prop.'**
  String get helpTutorialDiscoverBody;

  /// Help, quick tutorial: helpTutorialDiscoverTip1.
  ///
  /// In ca, this message translates to:
  /// **'«Per a tu» et recomana plans segons els teus gustos.'**
  String get helpTutorialDiscoverTip1;

  /// Help, quick tutorial: helpTutorialDiscoverTip2.
  ///
  /// In ca, this message translates to:
  /// **'Activa la ubicació per veure el que passa al teu voltant.'**
  String get helpTutorialDiscoverTip2;

  /// Help, quick tutorial: helpTutorialDiscoverTip3.
  ///
  /// In ca, this message translates to:
  /// **'A la pestanya Xat, l\'assistent et proposa plans.'**
  String get helpTutorialDiscoverTip3;

  /// Help, quick tutorial: helpTutorialSaveTitle.
  ///
  /// In ca, this message translates to:
  /// **'Guarda i comparteix'**
  String get helpTutorialSaveTitle;

  /// Help, quick tutorial: helpTutorialSaveBody.
  ///
  /// In ca, this message translates to:
  /// **'Desa els esdeveniments que t\'agradin i envia\'ls a qui vulguis amb un sol enllaç.'**
  String get helpTutorialSaveBody;

  /// Help, quick tutorial: helpTutorialSaveTip1.
  ///
  /// In ca, this message translates to:
  /// **'Els trobaràs a Perfil › Guardats.'**
  String get helpTutorialSaveTip1;

  /// Help, quick tutorial: helpTutorialSaveTip2.
  ///
  /// In ca, this message translates to:
  /// **'Afegeix-los al calendari des de la fitxa.'**
  String get helpTutorialSaveTip2;

  /// Help, quick tutorial: helpTutorialSaveTip3.
  ///
  /// In ca, this message translates to:
  /// **'L\'enllaç s\'obre encara que no tinguin Caliu.'**
  String get helpTutorialSaveTip3;

  /// Help, quick tutorial: helpTutorialGoingTitle.
  ///
  /// In ca, this message translates to:
  /// **'Hi aniré i check-in'**
  String get helpTutorialGoingTitle;

  /// Help, quick tutorial: helpTutorialGoingBody.
  ///
  /// In ca, this message translates to:
  /// **'Marca «Hi aniré» per rebre recordatoris i, quan hi siguis, fes check-in.'**
  String get helpTutorialGoingBody;

  /// Help, quick tutorial: helpTutorialGoingTip1.
  ///
  /// In ca, this message translates to:
  /// **'Amb «Hi aniré» entres al xat de l\'esdeveniment.'**
  String get helpTutorialGoingTip1;

  /// Help, quick tutorial: helpTutorialGoingTip2.
  ///
  /// In ca, this message translates to:
  /// **'Per fer check-in has de ser a menys de {meters} m.'**
  String helpTutorialGoingTip2(int meters);

  /// Help, quick tutorial: helpTutorialGoingTip3.
  ///
  /// In ca, this message translates to:
  /// **'Els check-ins queden al teu historial.'**
  String get helpTutorialGoingTip3;

  /// Help, quick tutorial: helpTutorialCommunityTitle.
  ///
  /// In ca, this message translates to:
  /// **'Assoliments i comunitat'**
  String get helpTutorialCommunityTitle;

  /// Help, quick tutorial: helpTutorialCommunityBody.
  ///
  /// In ca, this message translates to:
  /// **'Guanya assoliments amb la teva activitat i segueix altres persones per veure què teniu en comú.'**
  String get helpTutorialCommunityBody;

  /// Help, quick tutorial: helpTutorialCommunityTip1.
  ///
  /// In ca, this message translates to:
  /// **'Mira el progrés a Perfil › Compte › Assoliments.'**
  String get helpTutorialCommunityTip1;

  /// Help, quick tutorial: helpTutorialCommunityTip2.
  ///
  /// In ca, this message translates to:
  /// **'Busca persones a Perfil › Social.'**
  String get helpTutorialCommunityTip2;

  /// Help, quick tutorial: helpTutorialCommunityTip3.
  ///
  /// In ca, this message translates to:
  /// **'Tria quines notificacions vols a Perfil › Compte.'**
  String get helpTutorialCommunityTip3;

  /// Help, contact: helpContactTitle.
  ///
  /// In ca, this message translates to:
  /// **'Contacte i suport'**
  String get helpContactTitle;

  /// Help, contact: helpContactHeading.
  ///
  /// In ca, this message translates to:
  /// **'Necessites ajuda?'**
  String get helpContactHeading;

  /// Help, contact: helpContactIntro.
  ///
  /// In ca, this message translates to:
  /// **'Si l\'ajuda no resol el teu dubte, escriu a l\'equip de Caliu.'**
  String get helpContactIntro;

  /// Help, contact: helpContactEmailLabel.
  ///
  /// In ca, this message translates to:
  /// **'Correu'**
  String get helpContactEmailLabel;

  /// Help, contact: helpContactCopied.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut obrir el correu. Hem copiat l\'adreça: {email}'**
  String helpContactCopied(String email);

  /// Help, contact: helpContactResponse.
  ///
  /// In ca, this message translates to:
  /// **'Llegim tots els missatges i et respondrem tan aviat com puguem.'**
  String get helpContactResponse;

  /// Help, contact: helpContactTipTitle.
  ///
  /// In ca, this message translates to:
  /// **'Consell'**
  String get helpContactTipTitle;

  /// Help, contact: helpContactTip.
  ///
  /// In ca, this message translates to:
  /// **'Explica què volies fer i què ha passat. Si és d\'un esdeveniment, digues-ne el nom i, si pots, adjunta una captura de pantalla.'**
  String get helpContactTip;

  /// Help, contact: helpContactMailSubject.
  ///
  /// In ca, this message translates to:
  /// **'Ajuda amb Caliu'**
  String get helpContactMailSubject;

  /// Help, contact: helpContactMailGreeting.
  ///
  /// In ca, this message translates to:
  /// **'Hola, necessito ajuda amb Caliu:'**
  String get helpContactMailGreeting;

  /// Help, contact: helpContactMailUser.
  ///
  /// In ca, this message translates to:
  /// **'Usuari: {username}'**
  String helpContactMailUser(String username);

  /// Help, contact: helpContactMailDevice.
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

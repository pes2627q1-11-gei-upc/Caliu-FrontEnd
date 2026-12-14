// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get notificationSettingsTitle => 'Notificacions';

  @override
  String get notificationSettingsNearbyEvents => 'Esdeveniments propers';

  @override
  String get notificationSettingsChatMessages => 'Missatges del xat';

  @override
  String get notificationSettingsEventReminders => 'Recordatoris de «Hi aniré»';

  @override
  String get notificationSettingsLoadError =>
      'No s’han pogut carregar les preferències de notificació. Torna-ho a provar.';

  @override
  String get notificationSettingsSaveError =>
      'No s’ha pogut desar la preferència de notificació. S’ha desfet el canvi. Torna-ho a provar.';

  @override
  String get appTitle => 'Caliu';

  @override
  String get navHome => 'Inici';

  @override
  String get navMap => 'Mapa';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navChat => 'Xat';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageDevice => 'Dispositiu';

  @override
  String get languageSaveError =>
      'No s’ha pogut desar l’idioma. Torna-ho a provar.';

  @override
  String get locationPrefTitle => 'Usar la meva ubicació';

  @override
  String get locationPrefOnSubtitle => 'El mapa es centra on ets.';

  @override
  String get locationPrefOffSubtitle =>
      'Desactivada: el mapa funciona sense ubicació.';

  @override
  String get locationPrefOsNote =>
      'Caliu no pot retirar el permís del sistema. Si vols revocar-lo del tot, fes-ho a la configuració del dispositiu.';

  @override
  String get locationPrefOpenSettings => 'Obrir configuració del sistema';

  @override
  String get locationSaveError =>
      'No s’ha pogut desar la preferència d’ubicació. Torna-ho a provar.';

  @override
  String get mapBannerDisabledByUser =>
      'Has desactivat la ubicació. Pots tornar-la a activar al Perfil.';

  @override
  String get profileSessionReadError =>
      'No s’ha pogut llegir la sessió desada al dispositiu.';

  @override
  String get profileSessionExpired =>
      'La sessió ha caducat. Inicia sessió de nou.';

  @override
  String get profileSessionClearError =>
      'No s’ha pogut esborrar la sessió desada al dispositiu.';

  @override
  String get profileUpdateError =>
      'No s’ha pogut actualitzar el perfil. Torna-ho a provar.';

  @override
  String get profileUnknownError => 'Error desconegut';

  @override
  String get profileCatalan => 'Català';

  @override
  String get profileSpanish => 'Español';

  @override
  String get profileEnglish => 'English';

  @override
  String get profileOwnTitle => 'El meu perfil';

  @override
  String get profileLogoutTitle => 'Tancar sessió?';

  @override
  String get profileLogoutBody =>
      'Hauràs de tornar a iniciar sessió per accedir a les dades del teu perfil.';

  @override
  String get profileCancel => 'Cancel·la';

  @override
  String get profileLogout => 'Tanca la sessió';

  @override
  String get profileLogoutUnconfirmedTitle =>
      'No s’ha pogut confirmar el tancament';

  @override
  String get profileLogoutUnconfirmedBody =>
      'El servidor pot mantenir activa aquesta sessió. Pots reintentar o tancar-la només en aquest dispositiu; en aquest cas el token remot podria continuar vàlid fins que caduqui.';

  @override
  String get profileKeepSession => 'Mantén la sessió';

  @override
  String get profileRetry => 'Reintenta';

  @override
  String get profileLogoutLocal => 'Tanca només aquí';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileAccountTab => 'Compte';

  @override
  String get profileSavedTab => 'Guardats';

  @override
  String get profileActivityTab => 'Activitat';

  @override
  String get profileHistoryTab => 'Historial';

  @override
  String get profileServerTitle => 'Estat del servidor';

  @override
  String profileServerInstructions(String url) {
    return 'Comprova que el mòbil arriba a l’API ($url). Estira cap avall per tornar a provar.';
  }

  @override
  String profileChatbotServerInstructions(String url) {
    return 'Comprova, a través de l’API, que el xatbot respon ($url). Si el servei estava adormit, pot trigar uns segons.';
  }

  @override
  String get profileCheckAgain => 'Tornar a comprovar';

  @override
  String get profileUnnamedUser => 'Sense nom d’usuari';

  @override
  String get profileEditUsername => 'Edita el nom d’usuari';

  @override
  String get profileFollowers => 'Seguidors';

  @override
  String get profileFollowing => 'Seguits';

  @override
  String get profileNoPreferences => 'Encara no tens preferències desades.';

  @override
  String profilePreferences(String categories) {
    return 'Preferències: $categories';
  }

  @override
  String get profileEditPreferences => 'Edita les preferències';

  @override
  String get profileAchievements => 'Assoliments';

  @override
  String get profileSigningOut => 'Tancant sessió…';

  @override
  String get profileDeleteAccount => 'Elimina el compte';

  @override
  String get profileDeletingAccount => 'Eliminant el compte…';

  @override
  String get profileDeleteAccountTitle => 'Vols eliminar el compte?';

  @override
  String get profileDeleteAccountBody =>
      'S’esborraran el teu perfil, els preferits, els plans i tot l’historial. Aquesta acció no es pot desfer.';

  @override
  String get profileDeleteAccountContinue => 'Continua';

  @override
  String get profileDeleteAccountConfirmTitle => 'N’estàs segur?';

  @override
  String get deleteAccountWithGoogle =>
      'Confirma la identitat amb la contrasenya o amb el compte de Google vinculat. Prem el botó d’eliminació per esborrar definitivament el compte i les dades.';

  @override
  String get profileDeleteAccountConfirmBody =>
      'És l’última confirmació. Escriu la teva contrasenya per eliminar el compte. Un cop eliminat, no podràs recuperar el compte ni les dades.';

  @override
  String get profileDeleteAccountConfirm => 'Elimina definitivament';

  @override
  String get profileAccountDeleted => 'S’ha eliminat el compte';

  @override
  String get profileAccessAccount => 'Accedeix al teu compte';

  @override
  String get profileSignIn => 'Inicia sessió';

  @override
  String get profileRegisterPrompt => 'Encara no tens compte? Registra’t';

  @override
  String get profileChangeUsername => 'Canvia el nom d’usuari';

  @override
  String get profileUsername => 'Nom d’usuari';

  @override
  String get profileSave => 'Desa';

  @override
  String get profileConnected => 'Connectat';

  @override
  String get profileDisconnected => 'No es pot connectar';

  @override
  String profileServerStatus(String status) {
    return 'estat: $status';
  }

  @override
  String get navForYou => 'Per a tu';

  @override
  String get profileChangePhoto => 'Canvia la foto de perfil';

  @override
  String get profileTakePhoto => 'Fes una foto';

  @override
  String get profileChoosePhoto => 'Tria de la galeria';

  @override
  String get profilePickerError =>
      'No s\'ha pogut obrir la càmera o la galeria';

  @override
  String get profilePhotoUpdated => 'Foto de perfil actualitzada';

  @override
  String get profileUploadError => 'No s\'ha pogut pujar la foto';

  @override
  String get profileCropError => 'No s\'ha pogut retallar la imatge';

  @override
  String get profileCropTitle => 'Retalla la foto';

  @override
  String get profileCropInstructions =>
      'Mou i amplia la foto perquè quedi dins del quadrat.';

  @override
  String get profileCropCancel => 'Cancel·la';

  @override
  String get profileCropping => 'Retallant…';

  @override
  String get profileCropDone => 'Fet';

  @override
  String get authUsernameRequired => 'El nom d’usuari és obligatori.';

  @override
  String get authUsernameLength =>
      'El nom d’usuari ha de tenir entre 3 i 30 caràcters.';

  @override
  String get authUsernameCharacters =>
      'Utilitza només lletres, números, punt, guió o guió baix.';

  @override
  String get authEmailRequired => 'El correu electrònic és obligatori.';

  @override
  String get authEmailInvalid => 'Introdueix un correu electrònic vàlid.';

  @override
  String get authPasswordRequired => 'La contrasenya és obligatòria.';

  @override
  String get authPasswordShort =>
      'La contrasenya ha de tenir almenys 8 caràcters.';

  @override
  String get authPasswordLong =>
      'La contrasenya no pot superar els 72 bytes UTF-8.';

  @override
  String get authPasswordControls =>
      'La contrasenya no pot contenir caràcters de control.';

  @override
  String get authPasswordMismatch => 'Les contrasenyes no coincideixen.';

  @override
  String get loginPasswordChanged =>
      'Contrasenya canviada. Ja pots iniciar sessió amb la nova.';

  @override
  String get loginSessionSaveError =>
      'No s’ha pogut desar la sessió de forma segura. Torna-ho a provar.';

  @override
  String get loginTitle => 'Inicia sessió';

  @override
  String get loginWelcome => 'Benvingut/da de nou';

  @override
  String get loginIntro =>
      'Inicia sessió per accedir al teu perfil i les teves preferències.';

  @override
  String get loginEmail => 'Correu electrònic';

  @override
  String get loginPassword => 'Contrasenya';

  @override
  String get loginShowPassword => 'Mostra la contrasenya';

  @override
  String get loginHidePassword => 'Amaga la contrasenya';

  @override
  String get loginForgotPassword => 'He oblidat la contrasenya';

  @override
  String get registerSessionSaveError =>
      'El compte s’ha creat, però no s’ha pogut desar la sessió de forma segura. Inicia sessió per continuar.';

  @override
  String get registerTitle => 'Crear compte';

  @override
  String get registerWelcome => 'Uneix-te a Caliu';

  @override
  String get registerIntro =>
      'Crea el teu compte per accedir a les funcionalitats personalitzades.';

  @override
  String get registerUsername => 'Nom d’usuari';

  @override
  String get registerEmail => 'Correu electrònic';

  @override
  String get registerPassword => 'Contrasenya';

  @override
  String get registerPasswordHelp =>
      'Mínim 8 caràcters Unicode i màxim 72 bytes UTF-8.';

  @override
  String get registerShowPassword => 'Mostra la contrasenya';

  @override
  String get registerHidePassword => 'Amaga la contrasenya';

  @override
  String get registerConfirmPassword => 'Repeteix la contrasenya';

  @override
  String get passwordResetSendError =>
      'No s\'ha pogut enviar el correu. Torna-ho a provar.';

  @override
  String get passwordResetTitle => 'He oblidat la contrasenya';

  @override
  String get passwordResetRecover => 'Recupera el teu compte';

  @override
  String get passwordResetIntro =>
      'Escriu el correu del teu compte i t\'enviarem un codi per establir una contrasenya nova.';

  @override
  String get passwordResetEmail => 'Correu electrònic';

  @override
  String get passwordResetSend => 'Envia les instruccions';

  @override
  String get passwordResetHaveCode => 'Ja tinc un codi';

  @override
  String get passwordResetCheckEmail => 'Revisa el teu correu';

  @override
  String passwordResetEmailSent(String email) {
    return 'Si $email correspon a un compte de Caliu, rebràs un correu amb un codi per canviar la contrasenya. El codi caduca d’aquí a una estona.';
  }

  @override
  String get passwordResetEnterCode => 'Introdueix el codi';

  @override
  String get passwordResetResend => 'No l\'he rebut: torna a enviar';

  @override
  String get passwordResetChangeError =>
      'No s\'ha pogut canviar la contrasenya. Torna-ho a provar.';

  @override
  String get newPasswordTitle => 'Nova contrasenya';

  @override
  String get newPasswordIntro =>
      'Escriu el codi que t\'hem enviat per correu i la contrasenya nova.';

  @override
  String get newPasswordCode => 'Codi del correu';

  @override
  String get newPasswordCodeRequired => 'Escriu el codi del correu.';

  @override
  String get newPasswordLabel => 'Contrasenya nova';

  @override
  String get newPasswordShow => 'Mostra la contrasenya';

  @override
  String get newPasswordHide => 'Amaga la contrasenya';

  @override
  String get newPasswordConfirm => 'Repeteix la contrasenya nova';

  @override
  String get newPasswordSave => 'Canvia la contrasenya';

  @override
  String get eventDatePending => 'Data per confirmar';

  @override
  String get eventToday => 'Avui';

  @override
  String get eventTomorrow => 'Demà';

  @override
  String eventUntil(String date) {
    return 'Fins al $date';
  }

  @override
  String eventDateTime(String date, String time) {
    return '$date · $time h';
  }

  @override
  String eventKilometers(String distance) {
    return '$distance km';
  }

  @override
  String get eventFree => 'Gratuït';

  @override
  String get eventLoadError => 'Error carregant l\'esdeveniment';

  @override
  String get eventInvalidOfficialUrl => 'L’enllaç oficial no és vàlid';

  @override
  String get eventOpenUrlError => 'No s’ha pogut obrir l’enllaç';

  @override
  String get eventLocationUnavailable =>
      'La ubicació de l’esdeveniment no està disponible';

  @override
  String get eventRouteError => 'No s’ha pogut obrir la ruta a Google Maps';

  @override
  String get eventRetry => 'Tornar a provar';

  @override
  String get eventShare => 'Compartir';

  @override
  String get eventShareDate => 'Data';

  @override
  String get eventSharePlace => 'Lloc';

  @override
  String get eventShareError =>
      'No s’ha pogut compartir l’esdeveniment. Torna-ho a provar.';

  @override
  String get eventCalendarError => 'No s’ha pogut obrir Google Calendar';

  @override
  String get eventAddToCalendar => 'Afegir al calendari';

  @override
  String get eventShowOnMap => 'Veure al mapa';

  @override
  String get eventAbout => 'SOBRE L\'ESDEVENIMENT';

  @override
  String get eventOfficialWebsite => 'Web oficial';

  @override
  String get eventDirections => 'Veure ruta';

  @override
  String get eventViewDetails => 'Veure fitxa';

  @override
  String get mapRationaleTitle => 'Ubicació';

  @override
  String get mapRationaleBody =>
      'Caliu fa servir la teva ubicació per centrar el mapa i mostrar-te esdeveniments a prop. No la compartim amb tercers.';

  @override
  String get mapRationaleContinue => 'Continuar';

  @override
  String get mapRationaleNotNow => 'Ara no';

  @override
  String get mapBannerDenied =>
      'Sense ubicació: explora Catalunya o cerca per comarca i municipi.';

  @override
  String get mapBannerDeniedForever =>
      'Permís d\'ubicació bloquejat. Obre la configuració per activar-lo.';

  @override
  String get mapBannerServiceOff =>
      'Els serveis d\'ubicació estan desactivats.';

  @override
  String get mapBannerGpsFailed => 'No s\'ha pogut obtenir el GPS.';

  @override
  String get mapSettings => 'Configuració';

  @override
  String get mapRetry => 'Reintentar';

  @override
  String get mapOpenSettingsTitle => 'Permís d\'ubicació';

  @override
  String get mapOpenSettingsBody =>
      'Has bloquejat l\'accés a la ubicació. Sense aquest permís no podem centrar el mapa a la teva posició.\n\nVols obrir la configuració de l\'app per activar-lo?';

  @override
  String get mapOpenSettingsConfirm => 'Obrir configuració';

  @override
  String get locationHelpTitle => 'Activa la ubicació al navegador';

  @override
  String get locationHelpBody =>
      'Des del navegador, Caliu no pot obrir la configuració del mòbil. Per activar la ubicació:\n\n• iPhone: Configuració › Privadesa i seguretat › Localització. Activa-la i, a la llista, toca el navegador (Llocs web de Safari o Chrome) i tria «Mentre s\'utilitza l\'app». Si encara no funciona, a Safari: Configuració › Apps › Safari › Ubicació › Preguntar.\n\nA Safari, obre Caliu i toca Menú de pàgina › Configuració del lloc web › Ubicació. Tria «Preguntar» o «Permetre».\n\n• Android: toca la icona de l\'esquerra de l\'adreça › Permisos › Ubicació › Permet.\n\n• Ordinador: fes clic a la icona de l\'esquerra de l\'adreça i permet la ubicació.\n\nDesprés, torna a carregar la pàgina.';

  @override
  String get locationAppTitle => 'Activa la ubicació per a Caliu';

  @override
  String get locationAppBody =>
      'Android › Configuració › Aplicacions › Caliu › Permisos › Ubicació › Permet mentre s’utilitza l’app.\n\niPhone › Configuració › Privadesa i seguretat › Localització › Caliu › Mentre s’utilitza l’app.\n\nTorna a Caliu i prova-ho de nou.';

  @override
  String get locationHelpOk => 'Entesos';

  @override
  String get mapComarcaLabel => 'Comarca';

  @override
  String get mapLocalityHint => 'Comarca o municipi';

  @override
  String get mapMunicipalityLabel => 'Municipi';

  @override
  String get mapAllComarques => 'Totes les comarques';

  @override
  String get mapAllMunicipalities => 'Tots els municipis';

  @override
  String get mapLocationsLoadError =>
      'No s\'han pogut carregar les comarques i els municipis.';

  @override
  String get mapNoEventsForPlace =>
      'No hi ha esdeveniments en aquesta localitat.';

  @override
  String get mapNoCoordinatesForPlace =>
      'Els esdeveniments d\'aquesta localitat no tenen coordenades per mostrar-los al mapa.';

  @override
  String get mapEventsLoadError =>
      'No s\'han pogut carregar els esdeveniments.';

  @override
  String get mapNoEventsInRadius =>
      'Cap esdeveniment amb ubicació en aquest radi.';

  @override
  String get mapOpenMapsError => 'No s\'ha pogut obrir Google Maps';

  @override
  String get mapTitle => 'Mapa';

  @override
  String get mapRecenter => 'Centrar a la meva ubicació';

  @override
  String get mapEnableLocation => 'Activar ubicació';

  @override
  String get mapSearch => 'Cerca';

  @override
  String get mapRefresh => 'Actualitzar';

  @override
  String get mapOpenInMaps => 'Obrir a Google Maps ↗';

  @override
  String get searchLoadError => 'Error cercant esdeveniments';

  @override
  String get searchLocationsError =>
      'No s’han pogut carregar les comarques i els municipis.';

  @override
  String get searchFilter => 'Filtrar';

  @override
  String get searchCloseFilters => 'Tancar filtres';

  @override
  String get searchReset => 'Restablir tot';

  @override
  String get searchHint => 'Cerca esdeveniments, llocs…';

  @override
  String get searchClear => 'Esborrar cerca';

  @override
  String get searchCategories => 'CATEGORIES';

  @override
  String get searchAllCounties => 'Totes les comarques';

  @override
  String get searchAllMunicipalities => 'Tots els municipis';

  @override
  String get searchCounty => 'Comarca';

  @override
  String get searchMunicipality => 'Municipi';

  @override
  String get searchNoLocations => 'No hi ha localitats disponibles.';

  @override
  String get searchReloadLocations => 'Tornar a carregar localitats';

  @override
  String get searchPrice => 'PREU';

  @override
  String get searchAnyPrice => 'Tots';

  @override
  String get searchFree => 'Gratuïts';

  @override
  String get searchPaid => 'De pagament';

  @override
  String get searchDateTime => 'DATA I HORA';

  @override
  String get searchCounting => 'Comptant…';

  @override
  String get searchUnavailable => 'No disponible';

  @override
  String get searchApply => 'Aplicar filtres';

  @override
  String get searchRadius => 'RADI DE DISTÀNCIA';

  @override
  String get searchLocating => 'Obtenint ubicació…';

  @override
  String get searchRemoveRadius => 'Treure radi';

  @override
  String get searchTitle => 'Cerca';

  @override
  String get searchFilters => 'Filtres';

  @override
  String get searchSearching => 'Cercant…';

  @override
  String get searchSubmit => 'Cercar';

  @override
  String get searchRetry => 'Tornar a provar';

  @override
  String get searchEmpty => 'Cap esdeveniment amb aquests criteris';

  @override
  String searchEventCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString esdeveniments',
      one: '$countString esdeveniment',
    );
    return '$_temp0';
  }

  @override
  String get searchToday => 'Avui';

  @override
  String get searchTomorrow => 'Demà';

  @override
  String get searchWeekend => 'Cap de setmana';

  @override
  String get searchLocationRequired =>
      'No podem aplicar el radi sense la teva ubicació. Activa-la i torna-ho a provar.';

  @override
  String get searchCountError => 'No s’ha pogut calcular el recompte.';

  @override
  String get preferencesLoadError =>
      'No s’han pogut carregar les categories o preferències. Torna-ho a provar.';

  @override
  String get preferencesSaveError =>
      'No s’han pogut desar les preferències. Torna-ho a provar.';

  @override
  String get preferencesTitle => 'Preferències culturals';

  @override
  String get preferencesRetry => 'Torna-ho a provar';

  @override
  String get preferencesRadius => 'Radi d’activitat';

  @override
  String preferencesRadiusDescription(String distance) {
    return 'El mapa i la cerca mostraran els esdeveniments a menys de $distance km de la teva ubicació.';
  }

  @override
  String get preferencesNoDistanceLimit => 'Sense límit de distància.';

  @override
  String get preferencesNoCategories =>
      'Ara mateix no hi ha categories disponibles.';

  @override
  String get preferencesChooseCategories =>
      'Tria les categories que t’interessen';

  @override
  String get preferencesSave => 'Desa preferències';

  @override
  String publicSharedEvents(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString actes compartits',
      one: '1 acte compartit',
      zero: 'Cap acte compartit',
    );
    return '$_temp0';
  }

  @override
  String publicFollowersNoun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'seguidors',
      one: 'seguidor',
    );
    return '$_temp0';
  }

  @override
  String publicFollowingNoun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'seguits',
      one: 'seguit',
    );
    return '$_temp0';
  }

  @override
  String get publicLoadError => 'No s\'ha pogut carregar el perfil';

  @override
  String get publicFollowError => 'No s\'ha pogut actualitzar el seguiment';

  @override
  String publicUnfollowed(String username) {
    return 'Has deixat de seguir $username';
  }

  @override
  String publicFollowed(String username) {
    return 'Ara segueixes $username';
  }

  @override
  String get publicLoginNotice =>
      'Inicia sessió per veure perfils d\'altres usuaris.';

  @override
  String get publicLoginTitle =>
      'Inicia sessió per veure perfils d\'altres usuaris';

  @override
  String get publicSignIn => 'Inicia sessió';

  @override
  String get publicNotFound => 'Aquest usuari no existeix';

  @override
  String get publicNotFoundBody =>
      'Potser ha canviat de nom o ha eliminat el compte. Comprova l\'enllaç i torna-ho a provar.';

  @override
  String get publicRetry => 'Tornar a provar';

  @override
  String get publicSharedEventsHelp =>
      'Esdeveniments als quals heu anat tots dos';

  @override
  String get publicFollowing => 'Seguint';

  @override
  String get publicFollow => 'Seguir';

  @override
  String followListCount(String label, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$label · $countString';
  }

  @override
  String get followListLoadError => 'No s\'han pogut carregar les llistes';

  @override
  String get followListFollowers => 'Seguidors';

  @override
  String get followListFollowing => 'Seguits';

  @override
  String get followListRetry => 'Tornar a provar';

  @override
  String get followListNoFollowers => 'Encara no té seguidors';

  @override
  String get followListNoFollowing => 'Encara no segueix ningú';

  @override
  String get followListYouFollow => 'El segueixes';

  @override
  String get achievementsUnlocked => 'Aconseguida';

  @override
  String achievementsFraction(int progress, int target) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$progressString/$targetString';
  }

  @override
  String get achievementsLoadError =>
      'No s\'han pogut carregar els assoliments';

  @override
  String get achievementsLoginNotice =>
      'Inicia sessió per veure els teus assoliments.';

  @override
  String get achievementsTitle => 'Assoliments';

  @override
  String get achievementsLoginTitle =>
      'Inicia sessió per veure els teus assoliments';

  @override
  String get achievementsSignIn => 'Inicia sessió';

  @override
  String get achievementsRetry => 'Tornar a provar';

  @override
  String get achievementsRefresh => 'Actualitza';

  @override
  String get achievementsEmpty => 'Encara no hi ha assoliments disponibles';

  @override
  String achievementsCollection(int unlocked, int total) {
    final intl.NumberFormat unlockedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String unlockedString = unlockedNumberFormat.format(unlocked);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$totalString medalles',
      one: '$totalString medalla',
    );
    return '$unlockedString de $_temp0';
  }

  @override
  String get achievementsComplete => 'Has completat la col·lecció!';

  @override
  String get achievementsKeepGoing =>
      'Continua participant per completar la col·lecció.';

  @override
  String get achievementsMedalUnlocked => 'Medalla aconseguida';

  @override
  String get achievementsMedalLocked => 'Medalla bloquejada';

  @override
  String get achievementsUnlockedExclamation => 'Aconseguida!';

  @override
  String achievementsProgress(int progress, int target) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return 'Progrés: $progressString de $targetString';
  }

  @override
  String get activityToday => 'avui';

  @override
  String get activityYesterday => 'ahir';

  @override
  String activityDaysAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fa $countString dies',
      one: 'fa 1 dia',
    );
    return '$_temp0';
  }

  @override
  String activityRecentPeriod(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Darrers $countString mesos',
      one: 'Darrer mes',
    );
    return '$_temp0';
  }

  @override
  String get activityLoadError => 'No s\'ha pogut carregar l\'activitat';

  @override
  String get activityLoginNotice =>
      'Inicia sessió per veure la teva activitat.';

  @override
  String get activityLoginTitle => 'Inicia sessió per veure la teva activitat';

  @override
  String get activitySignIn => 'Inicia sessió';

  @override
  String get activityRetry => 'Tornar a provar';

  @override
  String get activityEmpty => 'Encara no hi ha activitat';

  @override
  String get activityEmptyBody =>
      'Aquí veuràs els esdeveniments als quals assisteixis.';

  @override
  String get activityNoRecent => 'Cap assistència en aquest període.';

  @override
  String get activityOlder => 'Anteriors';

  @override
  String activitySectionCount(String title, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$title · $countString';
  }

  @override
  String activityAttendedWhen(String when) {
    return 'Has assistit a · $when';
  }

  @override
  String attendedYearCount(String year, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString esdeveniments',
      one: '$countString esdeveniment',
    );
    return '$year · $_temp0';
  }

  @override
  String get attendedLoadError => 'No s\'ha pogut carregar l\'historial';

  @override
  String get attendedLoginNotice => 'Inicia sessió per veure el teu historial.';

  @override
  String get attendedLoginTitle => 'Inicia sessió per veure el teu historial';

  @override
  String get attendedSignIn => 'Inicia sessió';

  @override
  String get attendedRetry => 'Tornar a provar';

  @override
  String get attendedEmpty => 'Encara no has assistit a cap esdeveniment';

  @override
  String get attendedEmptyBody =>
      'Quan assisteixis a exposicions, fires o concerts, els trobaràs aquí per recordar-los.';

  @override
  String get favoritesRemoveError => 'No s\'ha pogut treure dels preferits';

  @override
  String get favoritesRestoreError =>
      'No s\'ha pogut tornar a afegir als preferits';

  @override
  String favoritesRemoved(String title) {
    return '\"$title\" eliminat de preferits';
  }

  @override
  String get favoritesUndo => 'Desfer';

  @override
  String get favoritesLoginTitle =>
      'Inicia sessió per veure els teus preferits';

  @override
  String get favoritesSignIn => 'Inicia sessió';

  @override
  String get favoritesRetry => 'Tornar a provar';

  @override
  String get favoritesEmpty => 'Encara no tens preferits';

  @override
  String get favoritesEmptyBody =>
      'Toca el cor d\'un esdeveniment per guardar-lo aquí i trobar-lo fàcilment.';

  @override
  String get favoritesRemove => 'Treure';

  @override
  String get favoritesLoginNotice =>
      'Inicia sessió per guardar els teus preferits.';

  @override
  String get favoritesLoginDialogTitle => 'Guarda els teus preferits';

  @override
  String get favoritesLoginDialogBody =>
      'Inicia sessió per guardar esdeveniments a Preferits i trobar-los des de qualsevol dispositiu.';

  @override
  String get favoritesNotNow => 'Ara no';

  @override
  String get favoritesLoginAction => 'Inicia sessió';

  @override
  String get favoritesUpdateError =>
      'No s\'han pogut actualitzar els preferits';

  @override
  String get favoritesSaved => 'Desat';

  @override
  String get favoritesSave => 'Desar';

  @override
  String get favoritesRemoveTooltip => 'Treure de preferits';

  @override
  String get favoritesAddTooltip => 'Afegir a preferits';

  @override
  String get favoritesAdded => 'Afegit a preferits';

  @override
  String get alertsUpdateError => 'No s\'han pogut actualitzar les alertes';

  @override
  String get alertsMute => 'Silenciar alertes';

  @override
  String get alertsEnable => 'Activar alertes';

  @override
  String alertsEnabledFor(String title) {
    return 'Alertes activades per a \"$title\"';
  }

  @override
  String alertsMutedFor(String title) {
    return 'Alertes silenciades per a \"$title\"';
  }

  @override
  String publicViewProfile(String username) {
    return 'Veure el perfil de $username';
  }

  @override
  String get recommendationsLoadError =>
      'No s\'han pogut carregar les recomanacions. Torna-ho a provar.';

  @override
  String get recommendationsLoginNotice =>
      'Inicia sessió per veure les teves recomanacions.';

  @override
  String get recommendationsTitle => 'Per a tu';

  @override
  String get recommendationsLoading => 'Carregant recomanacions…';

  @override
  String get recommendationsRefresh => 'Actualitzar';

  @override
  String get recommendationsLoginTitle =>
      'Inicia sessió per veure recomanacions per a tu';

  @override
  String get recommendationsLoginBody =>
      'Les fem a partir dels teus preferits, les teves preferències i la teva ubicació.';

  @override
  String get recommendationsSignIn => 'Inicia sessió';

  @override
  String get recommendationsRetry => 'Tornar a provar';

  @override
  String get recommendationsEmptyRadius =>
      'No hi ha recomanacions dins del teu radi d\'activitat';

  @override
  String get recommendationsEmpty => 'Encara no tenim recomanacions per a tu';

  @override
  String get recommendationsExpandRadius =>
      'Pots ampliar el radi a Perfil → Preferències.';

  @override
  String get recommendationsChoosePreferences =>
      'Marca alguns esdeveniments com a preferits o tria les teves categories a Perfil → Preferències.';

  @override
  String recommendationsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString recomanacions',
      one: '$countString recomanació',
    );
    return '$_temp0';
  }

  @override
  String get homeForYou => 'PER A TU';

  @override
  String get homeRecommendations => 'Recomanacions';

  @override
  String get homeSeeAll => 'Veure tot';

  @override
  String get homeSeeAllRecommendations => 'Veure totes les recomanacions';

  @override
  String get chatSuggestionToday => 'Què puc fer avui a Barcelona?';

  @override
  String get chatSuggestionFamily => 'Plans amb nens aquest cap de setmana';

  @override
  String get chatSuggestionConcerts => 'Concerts gratuïts aquesta setmana';

  @override
  String get chatNewSaved => 'Conversa nova. L\'anterior és a l\'historial.';

  @override
  String get chatNewNotSaved =>
      'Conversa nova. L\'anterior no s\'ha pogut desar a l\'historial.';

  @override
  String get chatTitle => 'Assistent Caliu';

  @override
  String get chatHistory => 'Historial de converses';

  @override
  String get chatNewConversation => 'Nova conversa';

  @override
  String get chatWelcome => 'Hola! Sóc l\'assistent de Caliu';

  @override
  String get chatIntro =>
      'Pregunta\'m què fer, on i quan, i et proposaré plans culturals.';

  @override
  String get chatLoginTitle => 'Inicia sessió per parlar amb l\'assistent';

  @override
  String get chatSignIn => 'Inicia sessió';

  @override
  String get chatClose => 'Tancar';

  @override
  String get chatInputHint => 'Pregunta què fer, on i quan…';

  @override
  String get chatSend => 'Enviar';

  @override
  String chatCharacterCount(int current, int maximum) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat maximumNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maximumString = maximumNumberFormat.format(maximum);

    return '$currentString/$maximumString';
  }

  @override
  String get chatHistoryUnexpectedError =>
      'S\'ha produït un error inesperat. Torna-ho a provar.';

  @override
  String get chatHistoryTitle => 'Historial de converses';

  @override
  String get chatHistoryLoadError => 'No s\'ha pogut carregar l\'historial';

  @override
  String get chatHistoryRetry => 'Torna-ho a provar';

  @override
  String get chatHistoryEmpty => 'Encara no tens cap conversa';

  @override
  String get chatHistoryEmptyBody =>
      'Quan facis una pregunta a l\'assistent, la conversa apareixerà aquí perquè la puguis tornar a obrir.';

  @override
  String get chatHistoryCurrent => 'Conversa actual';

  @override
  String get chatDatePassed => 'Data ja passada';

  @override
  String get chatWeekend => 'Cap de setmana';

  @override
  String chatDateRange(String start, String end) {
    return 'Del $start al $end';
  }

  @override
  String get chatFree => 'Gratuït';

  @override
  String chatPriceUpTo(String amount) {
    return 'Fins a $amount €';
  }

  @override
  String get chatMorning => 'Matí';

  @override
  String get chatMidday => 'Migdia';

  @override
  String get chatAfternoon => 'Tarda';

  @override
  String get chatEvening => 'Vespre';

  @override
  String get chatNight => 'Nit';

  @override
  String get chatFamily => 'Familiar';

  @override
  String get chatChildren => 'Infantil';

  @override
  String chatInterpretedFilters(String filters) {
    return 'Filtres interpretats: $filters';
  }

  @override
  String get chatUnderstood => 'He entès:';

  @override
  String get chatNotSent => 'No enviat · Tornar a provar';

  @override
  String get chatIncompleteReply =>
      'L\'assistent no ha pogut respondre del tot.';

  @override
  String get chatRetry => 'Tornar a provar';

  @override
  String chatViewEvent(String title) {
    return 'Veure fitxa de $title';
  }

  @override
  String get chatTyping => 'L\'assistent està escrivint';

  @override
  String chatStops(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString parades',
      one: '$countString parada',
    );
    return '$_temp0';
  }

  @override
  String chatMeters(String distance) {
    return '$distance m';
  }

  @override
  String chatWalkingMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString min a peu',
      one: '$countString min a peu',
    );
    return '$_temp0';
  }

  @override
  String get chatItinerary => 'Itinerari';

  @override
  String get chatOpenRoute => 'Veure la ruta a Google Maps';

  @override
  String chatViewStep(String title) {
    return 'Veure fitxa de $title';
  }

  @override
  String get chatConversationMissing => 'Aquesta conversa ja no existeix.';

  @override
  String get chatSessionExpired =>
      'La sessió ha caducat. Torna a iniciar sessió.';

  @override
  String get authProfileFormatError =>
      'El perfil rebut no té el format esperat.';

  @override
  String get authCreateAccountError => 'No s’ha pogut crear el compte.';

  @override
  String get authAccountConflict =>
      'Aquest correu electrònic o nom d’usuari ja està en ús.';

  @override
  String get authNetworkError =>
      'No s’ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.';

  @override
  String get authSignInError => 'No s’ha pogut autenticar.';

  @override
  String authUnexpectedStatus(int status) {
    return 'El servidor ha retornat una resposta inesperada ($status).';
  }

  @override
  String get authInvalidResponse =>
      'El servidor ha retornat una resposta d’autenticació no vàlida.';

  @override
  String get authLoadProfileError => 'No s’ha pogut carregar el perfil.';

  @override
  String get authUpdateProfileError => 'No s’ha pogut actualitzar el perfil.';

  @override
  String get authUsernameConflict => 'Aquest nom d’usuari ja està en ús.';

  @override
  String get authLoadPreferencesError =>
      'No s’han pogut carregar les preferències.';

  @override
  String get authSavePreferencesError =>
      'No s’han pogut desar les preferències.';

  @override
  String get authPreferencesFormatError =>
      'La resposta de categories o preferències no té el format esperat.';

  @override
  String get authLoadCategoriesError =>
      'No s’han pogut carregar les categories.';

  @override
  String get authReviewInput => 'Revisa les dades introduïdes.';

  @override
  String get authSessionInvalid =>
      'La sessió o les credencials no són vàlides. Inicia sessió de nou.';

  @override
  String get authTooManyAttempts =>
      'S’han fet massa intents. Espera una estona i torna-ho a provar.';

  @override
  String get authServerError =>
      'El servidor ha tingut un problema. Torna-ho a provar més tard.';

  @override
  String get authLogoutError => 'No s’ha pogut tancar la sessió.';

  @override
  String get authDeleteAccountError =>
      'No s’ha pogut eliminar el compte. Torna-ho a provar.';

  @override
  String get authDeleteAccountWrongPassword => 'La contrasenya no és correcta.';

  @override
  String get eventsLocationsFormatError =>
      'Resposta inesperada del catàleg de localitats';

  @override
  String eventsHttpStatus(int status) {
    return 'HTTP $status';
  }

  @override
  String get eventsUnexpectedResponse => 'Resposta inesperada';

  @override
  String get eventsListFormatError => 'Resposta inesperada de /events';

  @override
  String eventsDetailFormatError(String id) {
    return 'Resposta inesperada de /events/$id';
  }

  @override
  String get eventsCategoriesFormatError =>
      'Resposta inesperada de /events/categories';

  @override
  String eventsConnectionError(String url, String detail) {
    return 'No s\'ha pogut connectar a $url ($detail)';
  }

  @override
  String get eventsNotFound => 'Esdeveniment no trobat';

  @override
  String eventsApiError(int status, String detail) {
    return 'API $status: $detail';
  }

  @override
  String get chatRequestTimeout =>
      'L\'assistent està trigant massa a respondre. Torna-ho a provar.';

  @override
  String get chatConnectionError =>
      'No s\'ha pogut connectar amb l\'assistent. Comprova la connexió.';

  @override
  String get chatUnexpectedResponse =>
      'L\'assistent ha retornat una resposta inesperada.';

  @override
  String get chatUnavailable =>
      'L\'assistent no està disponible ara mateix. Torna-ho a provar d\'aquí a una estona.';

  @override
  String get chatResponseTimeout =>
      'L\'assistent ha tardat massa a respondre. Torna-ho a provar.';

  @override
  String get chatEventsUnavailable =>
      'Ara mateix no es poden consultar els esdeveniments. Torna-ho a provar d\'aquí a una estona.';

  @override
  String get chatSessionMissing =>
      'Aquesta conversa ja no existeix. Torna a enviar el missatge per començar-ne una de nova.';

  @override
  String get chatInvalidMessage => 'El missatge no és vàlid.';

  @override
  String get chatApiSessionExpired =>
      'La sessió ha caducat. Torna a iniciar sessió.';

  @override
  String get chatRouteUnavailable =>
      'El servidor no té el servei de xat disponible (ruta no trobada).';

  @override
  String get chatRateLimited =>
      'Has enviat massa missatges. Espera un minut i torna-ho a provar.';

  @override
  String chatHttpError(int status) {
    return 'Error inesperat de l\'assistent (HTTP $status).';
  }

  @override
  String chatMessageTooLong(int maximum) {
    final intl.NumberFormat maximumNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maximumString = maximumNumberFormat.format(maximum);

    return 'El missatge és massa llarg (màxim $maximumString caràcters).';
  }

  @override
  String get recommendationsTimeout =>
      'Les recomanacions estan trigant massa. Torna-ho a provar.';

  @override
  String get recommendationsConnectionError =>
      'No s\'han pogut carregar les recomanacions. Comprova la connexió.';

  @override
  String get recommendationsResponseError =>
      'El servidor ha retornat una resposta inesperada.';

  @override
  String get recommendationsSessionExpired =>
      'La sessió ha caducat. Torna a iniciar sessió.';

  @override
  String get recommendationsUnavailable =>
      'No s\'han pogut carregar les recomanacions ara mateix. Torna-ho a provar d\'aquí a una estona.';

  @override
  String get favoritesLoadError => 'No s\'han pogut carregar els preferits';

  @override
  String get favoritesResponseError =>
      'El servidor ha retornat una resposta inesperada';

  @override
  String get favoritesFormatError =>
      'La llista de preferits no té el format esperat';

  @override
  String get favoritesAddError => 'No s\'ha pogut afegir als preferits';

  @override
  String get favoritesEventMissing => 'Aquest esdeveniment ja no existeix';

  @override
  String get favoritesApiRemoveError => 'No s\'ha pogut treure dels preferits';

  @override
  String get favoritesApiAlertsError =>
      'No s\'han pogut actualitzar les alertes';

  @override
  String get favoritesEventNotSaved =>
      'Aquest esdeveniment ja no és als teus preferits';

  @override
  String get favoritesNetworkError =>
      'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.';

  @override
  String get favoritesSessionRequired =>
      'Cal iniciar sessió per gestionar els preferits';

  @override
  String get favoritesControllerLoadError =>
      'No s\'han pogut carregar els preferits';

  @override
  String get profilePhotoSessionRequired =>
      'Cal iniciar sessió per canviar la foto de perfil';

  @override
  String get profilePhotoNetworkError =>
      'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.';

  @override
  String get profilePhotoLoadError =>
      'No s\'ha pogut carregar la foto de perfil';

  @override
  String get profilePhotoInvalid =>
      'La imatge no és vàlida. Tria una foto JPG o PNG.';

  @override
  String get profilePhotoTooLarge =>
      'La imatge és massa gran. La mida màxima és de 2 MB.';

  @override
  String get profilePhotoUploadError => 'No s\'ha pogut pujar la foto';

  @override
  String get profilePhotoResponseError =>
      'La resposta del servidor no té el format esperat';

  @override
  String get publicSessionRequired =>
      'Cal iniciar sessió per veure perfils d\'altres usuaris';

  @override
  String get publicApiLoadError => 'No s\'ha pogut carregar el perfil';

  @override
  String get publicProfileFormatError =>
      'El perfil rebut no té el format esperat.';

  @override
  String get publicFollowSessionRequired =>
      'Cal iniciar sessió per seguir altres usuaris';

  @override
  String get publicCannotFollowSelf => 'No et pots seguir a tu mateix';

  @override
  String get publicApiFollowError => 'No s\'ha pogut actualitzar el seguiment';

  @override
  String get followListSessionRequired =>
      'Cal iniciar sessió per veure les llistes';

  @override
  String get followListApiLoadError => 'No s\'han pogut carregar les llistes';

  @override
  String get followListFormatError => 'La llista no té el format esperat.';

  @override
  String get publicOwnProfileLoadError =>
      'No s\'ha pogut carregar el teu perfil';

  @override
  String get publicApiUserMissing => 'Aquest usuari no existeix';

  @override
  String get publicSignInRequired => 'Cal iniciar sessió';

  @override
  String get publicNetworkError =>
      'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.';

  @override
  String get publicModelFormatError =>
      'El perfil rebut no té el format esperat.';

  @override
  String get achievementsSessionRequired =>
      'Cal iniciar sessió per veure els teus assoliments';

  @override
  String get achievementsNetworkError =>
      'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.';

  @override
  String get achievementsApiLoadError =>
      'No s\'han pogut carregar els assoliments';

  @override
  String get achievementsResponseError =>
      'La resposta del servidor no té el format esperat';

  @override
  String get achievementsModelFormatError =>
      'L\'assoliment rebut no té el format esperat.';

  @override
  String get activityNetworkError =>
      'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.';

  @override
  String get activityResponseError =>
      'La resposta del servidor no té el format esperat';

  @override
  String get activitySessionRequired =>
      'Cal iniciar sessió per veure la teva activitat';

  @override
  String get activityApiLoadError => 'No s\'ha pogut carregar l\'activitat';

  @override
  String get attendedSessionRequired =>
      'Cal iniciar sessió per veure el teu historial';

  @override
  String get attendedApiLoadError => 'No s\'ha pogut carregar l\'historial';

  @override
  String get passwordResetRateLimited =>
      'Massa intents. Espera uns minuts i torna-ho a provar.';

  @override
  String get passwordResetUnavailable =>
      'La recuperació de contrasenya no està disponible ara mateix. Torna-ho a provar més tard.';

  @override
  String get passwordResetReviewEmail =>
      'Revisa el correu electrònic i torna-ho a provar.';

  @override
  String get passwordResetApiSendError =>
      'No s\'ha pogut enviar el correu. Torna-ho a provar.';

  @override
  String get passwordResetInvalidCode =>
      'El codi no és vàlid o ha caducat. Demana\'n un de nou.';

  @override
  String get passwordResetApiChangeError =>
      'No s\'ha pogut canviar la contrasenya. Torna-ho a provar.';

  @override
  String get passwordResetNetworkError =>
      'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.';

  @override
  String get profilePhotoFormatInvalid =>
      'Format no permès. Tria una imatge JPG, PNG o WebP.';

  @override
  String get profilePhotoOriginalTooLarge =>
      'La imatge és massa gran. La mida màxima és de 5 MB.';

  @override
  String get eventUntitled => 'Sense títol';

  @override
  String eventDetailsLine(String date, String details) {
    return '$date · $details';
  }

  @override
  String chatHistoryDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String get profileSocialTab => 'Social';

  @override
  String get socialSearchHint => 'Cerca usuaris pel nom';

  @override
  String get socialSearchClear => 'Esborra la cerca';

  @override
  String get socialSearchIdleTitle => 'Troba altres usuaris';

  @override
  String get socialSearchIdleBody =>
      'Escriu un nom d\'usuari per veure\'n el perfil i seguir-lo.';

  @override
  String get socialSearchTooShort => 'Escriu almenys 2 caràcters';

  @override
  String get socialSearchNoResults => 'No s\'ha trobat cap usuari';

  @override
  String get socialSearchNoResultsBody =>
      'Prova amb una altra part del nom d\'usuari.';

  @override
  String get socialSearchSignInTitle => 'Inicia sessió per cercar usuaris';

  @override
  String get socialSearchLoadMoreError =>
      'No s\'han pogut carregar més resultats';

  @override
  String get socialSearchError => 'No s\'ha pogut fer la cerca';

  @override
  String get socialSearchSessionRequired =>
      'Cal iniciar sessió per cercar usuaris';

  @override
  String get socialSearchApiError =>
      'No s\'ha pogut fer la cerca. Torna-ho a provar.';

  @override
  String get socialSearchFormatError =>
      'La resposta de la cerca no té el format esperat.';

  @override
  String get followListYou => 'Tu';

  @override
  String get publicFavoritesTitle => 'Preferits';

  @override
  String get publicFavoritesEmpty => 'Encara no té cap preferit';

  @override
  String get publicFavoritesError => 'No s\'han pogut carregar els preferits';

  @override
  String get publicFavoritesApiLoadError =>
      'No s\'han pogut carregar els preferits';

  @override
  String get publicFavoritesFormatError =>
      'Els preferits no tenen el format esperat.';

  @override
  String get goingButtonInactive => 'Hi aniré';

  @override
  String get goingButtonActive => 'Hi aniràs';

  @override
  String get goingLoginDialogTitle => 'Hi aniràs?';

  @override
  String get goingLoginDialogBody =>
      'Inicia sessió per marcar «Hi aniré» i tenir els teus plans a qualsevol dispositiu.';

  @override
  String get goingLoginNotice => 'Inicia sessió per marcar «Hi aniré».';

  @override
  String get goingUpdateError => 'No s\'ha pogut actualitzar «Hi aniré»';

  @override
  String get goingSessionRequired => 'Cal iniciar sessió per marcar «Hi aniré»';

  @override
  String get goingEventMissing => 'Esdeveniment sense identificador';

  @override
  String get profileGoingTab => 'Hi aniré';

  @override
  String get goingListLoginNotice => 'Inicia sessió per veure els teus plans.';

  @override
  String get goingListLoginTitle => 'Inicia sessió per veure els teus plans';

  @override
  String get goingRemoved => 'Ja no hi aniràs';

  @override
  String get goingRemoveTooltip => 'Ja no hi aniré';

  @override
  String get goingRestoreError => 'No s\'ha pogut tornar a marcar «Hi aniré»';

  @override
  String get goingLoadError => 'No s\'han pogut carregar els teus plans';

  @override
  String get goingNetworkError =>
      'No s\'ha pogut connectar amb el servidor. Comprova la connexió i torna-ho a provar.';

  @override
  String get goingEventNotFound => 'Aquest esdeveniment ja no existeix';

  @override
  String get goingEventEnded =>
      'Aquest esdeveniment ja ha acabat o s\'ha arxivat';

  @override
  String get goingEmptyTitle => 'Encara no tens cap pla';

  @override
  String get goingEmptyBody =>
      'Toca «Hi aniré» a la fitxa d\'un esdeveniment i el trobaràs aquí per tenir els teus plans a mà.';

  @override
  String get registerTermsRequired =>
      'Has d’acceptar els termes d’ús i la política de privacitat per crear el compte.';

  @override
  String get registerTermsPrefix => 'He llegit i accepto els ';

  @override
  String get registerTermsOfUse => 'termes d’ús';

  @override
  String get registerTermsAnd => ' i la ';

  @override
  String get registerPrivacyPolicy => 'política de privacitat';

  @override
  String get registerTermsSuffix => '.';

  @override
  String get registerTermsUnavailable =>
      'No s’han pogut carregar els termes d’ús.';

  @override
  String get registerTermsOutdated =>
      'Els termes d’ús s’han actualitzat. Revisa’ls i torna’ls a acceptar per crear el compte.';

  @override
  String get registerTermsOpenError => 'No s’han pogut obrir els termes d’ús.';

  @override
  String get registerTermsRetry => 'Tornar a provar';

  @override
  String get calendarTitle => 'Calendari';

  @override
  String get calendarLogin => 'Inicia sessió per veure el teu calendari';

  @override
  String get calendarLoadError =>
      'No s’ha pogut carregar el calendari. Torna-ho a provar.';

  @override
  String get calendarEmptyMonth =>
      'Aquest mes no tens cap esdeveniment preferit ni cap pla «Hi aniré».';

  @override
  String get calendarEmptyDay => 'No tens esdeveniments per a aquest dia.';

  @override
  String get calendarEventSource => 'Preferits i «Hi aniré»';

  @override
  String calendarEventCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esdeveniments',
      one: '1 esdeveniment',
      zero: 'Cap esdeveniment',
    );
    return '$_temp0';
  }

  @override
  String get checkInButton => 'Fer check-in';

  @override
  String get checkInLoading => 'Verificant assistència…';

  @override
  String get checkInConfirmed => 'Assistència confirmada!';

  @override
  String achievementUnlockedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Has aconseguit $count medalles!',
      one: 'Has aconseguit una medalla!',
    );
    return '$_temp0';
  }

  @override
  String get achievementUnlockedView => 'Veure assoliments';

  @override
  String get achievementUnlockedClose => 'Tancar';

  @override
  String get checkInAlreadyConfirmed =>
      'La teva assistència ja estava confirmada.';

  @override
  String checkInTooFar(int meters) {
    return 'Ets massa lluny. Apropa’t a menys de $meters m de l’esdeveniment i torna-ho a provar.';
  }

  @override
  String checkInOutsideTimeWindow(int minutes) {
    return 'El check-in només està disponible durant l’esdeveniment, amb $minutes minuts de marge abans i després.';
  }

  @override
  String get checkInLowAccuracy =>
      'La ubicació no és prou precisa. Busca un lloc amb millor senyal GPS i torna-ho a provar.';

  @override
  String get checkInNoLocation =>
      'Aquest esdeveniment no té ubicació i no s’hi pot fer check-in.';

  @override
  String get checkInInvalidRequest =>
      'Les dades del check-in no són vàlides. Torna-ho a provar.';

  @override
  String get checkInSessionRequired =>
      'Inicia sessió per confirmar la teva assistència.';

  @override
  String get checkInNotFound =>
      'No s’ha trobat l’esdeveniment. Torna a obrir-ne la fitxa.';

  @override
  String get checkInNetworkError =>
      'No s’ha pogut connectar per confirmar l’assistència. Torna-ho a provar.';

  @override
  String get checkInResponseError =>
      'No s’ha pogut interpretar la resposta del check-in. Torna-ho a provar.';

  @override
  String get checkInError =>
      'No s’ha pogut confirmar l’assistència. Torna-ho a provar.';

  @override
  String get checkInLocationRequired =>
      'Cal la ubicació del dispositiu per fer check-in. Permet l’accés a la ubicació als ajustos del dispositiu i torna-ho a provar. Només s’enviarà al servidor quan confirmis l’assistència.';

  @override
  String get eventChatSessionRequired =>
      'Inicia sessió per entrar al xat de l’esdeveniment.';

  @override
  String get eventChatNotMember =>
      'Només qui ha marcat «Hi aniré» o hi ha fet check-in pot entrar al xat.';

  @override
  String get eventChatNotFound =>
      'Aquest esdeveniment o missatge ja no existeix.';

  @override
  String get eventChatInvalidText =>
      'El missatge ha de tenir entre 1 i 1.000 caràcters.';

  @override
  String get eventChatRateLimited =>
      'Has enviat massa missatges seguits. Espera un moment i torna-ho a provar.';

  @override
  String get eventChatNotOwner => 'Només pots esborrar els teus missatges.';

  @override
  String get eventChatNetworkError =>
      'No s’ha pogut connectar amb el xat. Comprova la connexió i torna-ho a provar.';

  @override
  String get eventChatResponseError =>
      'No s’ha pogut llegir la resposta del xat. Torna-ho a provar.';

  @override
  String get eventChatError =>
      'Hi ha hagut un error al xat. Torna-ho a provar.';

  @override
  String get eventChatTitle => 'Xat de l’esdeveniment';

  @override
  String eventChatMembers(int count) {
    return 'Participants: $count';
  }

  @override
  String get eventChatEmptyTitle => 'Encara no hi ha missatges';

  @override
  String get eventChatEmptyBody =>
      'Saluda i coordina’t amb la resta d’assistents abans de l’acte.';

  @override
  String get eventChatButton => 'Xat';

  @override
  String get eventChatLoginTitle => 'Vols entrar al xat?';

  @override
  String get eventChatLoginBody =>
      'Inicia sessió per parlar amb la resta d’assistents de l’esdeveniment.';

  @override
  String get eventChatMembersOnlyTitle => 'Xat només per a assistents';

  @override
  String get eventChatMembersOnlyBody =>
      'Marca «Hi aniré» per entrar al xat i coordinar-te amb la resta d’assistents.';

  @override
  String get eventChatOk => 'D’acord';

  @override
  String get eventChatDeletedUser => 'Usuari eliminat';

  @override
  String get eventChatToday => 'Avui';

  @override
  String get eventChatYesterday => 'Ahir';

  @override
  String get eventChatRetry => 'Tornar a provar';

  @override
  String eventChatSentAt(String time) {
    return 'Enviat a les $time';
  }

  @override
  String get eventChatInputHint => 'Escriu un missatge…';

  @override
  String get eventChatSend => 'Enviar';

  @override
  String get eventChatSending => 'Enviant…';

  @override
  String get eventChatNotSent => 'No enviat · Tornar a provar';

  @override
  String get eventChatGifButton => 'Enviar un GIF';

  @override
  String get eventChatGifSearchHint => 'Cerca a KLIPY';

  @override
  String get eventChatGifError => 'No s’han pogut carregar els GIFs.';

  @override
  String get eventChatGifEmpty => 'No s’ha trobat cap GIF.';

  @override
  String get eventChatGifAttribution => 'Amb la tecnologia de KLIPY';

  @override
  String get eventChatGifLabel => 'GIF';

  @override
  String get eventChatGifUnavailable => 'GIF no disponible';

  @override
  String eventChatCharacterCount(int current, int maximum) {
    return '$current/$maximum';
  }

  @override
  String get eventChatReconnecting => 'S’ha perdut la connexió. Reconnectant…';

  @override
  String get eventChatSessionExpired =>
      'La sessió ha caducat. Torna a iniciar sessió per continuar xatejant.';

  @override
  String get eventChatMessageRemoved => 'Missatge retirat per l’autor';

  @override
  String get eventChatDeleteAction => 'Esborrar el missatge';

  @override
  String get eventChatDeleteTitle => 'Vols esborrar el missatge?';

  @override
  String get eventChatDeleteBody =>
      'Tothom veurà «Missatge retirat per l’autor» al seu lloc. No es pot desfer.';

  @override
  String get eventChatDeleteConfirm => 'Esborrar';

  @override
  String get eventChatCancel => 'Cancel·lar';

  @override
  String get eventChatMessageOptions => 'opcions del missatge';

  @override
  String get pendingWarningTitle => 'Avís de l\'equip de Caliu';

  @override
  String pendingWarningCounter(int position, int total) {
    return '$position de $total';
  }

  @override
  String pendingWarningSentOn(String date) {
    return 'Enviat el $date';
  }

  @override
  String get pendingWarningAccept => 'Entesos';

  @override
  String get loginIdentifier => 'Nom d’usuari o correu';

  @override
  String get authIdentifierRequired =>
      'El nom d’usuari o correu és obligatori.';

  @override
  String get authIncorrectCredentials => 'Credencials incorrectes';

  @override
  String get adminPanelTitle => 'Panell d\'administració';

  @override
  String get adminSectionSummary => 'Resum';

  @override
  String get adminSectionUsers => 'Usuaris';

  @override
  String get adminSectionHistory => 'Historial';

  @override
  String get adminSignInTitle => 'Accés d\'administració';

  @override
  String get adminSignInMessage =>
      'Inicia sessió amb un compte d\'administrador per gestionar Caliu.';

  @override
  String get adminSignInAction => 'Inicia sessió';

  @override
  String get adminForbiddenTitle => 'Accés restringit';

  @override
  String get adminForbiddenMessage =>
      'Aquest compte no té permisos d\'administrador.';

  @override
  String get adminSwitchAccount => 'Canvia de compte';

  @override
  String get adminBack => 'Torna';

  @override
  String get adminSignOut => 'Tanca la sessió';

  @override
  String get adminAccessCheckError =>
      'No s\'ha pogut comprovar l\'accés. Torna-ho a provar.';

  @override
  String get adminRetry => 'Torna-ho a provar';

  @override
  String adminSignedInAs(String username) {
    return 'Sessió de $username';
  }

  @override
  String get adminUsersSearchHint => 'Cerca per nom d\'usuari o correu';

  @override
  String get adminUsersFilterAll => 'Tots';

  @override
  String get adminUsersFilterActive => 'Actius';

  @override
  String get adminUsersFilterBlocked => 'Bloquejats';

  @override
  String adminUsersTotal(int count) {
    return 'Resultats: $count';
  }

  @override
  String get adminUsersEmpty => 'Cap usuari coincideix amb la cerca.';

  @override
  String get adminUsersLoadError => 'No s\'han pogut carregar els usuaris.';

  @override
  String get adminLoadMore => 'Carrega\'n més';

  @override
  String get adminUserStatusActive => 'Actiu';

  @override
  String get adminUserStatusBlocked => 'Bloquejat';

  @override
  String get adminUserRoleAdmin => 'Administrador';

  @override
  String get adminUserUnnamed => 'Sense nom d\'usuari';

  @override
  String adminUserBlockedReason(String reason) {
    return 'Motiu: $reason';
  }

  @override
  String get adminUserActions => 'Accions';

  @override
  String get adminActionWarn => 'Envia un avís';

  @override
  String get adminActionBlock => 'Bloqueja';

  @override
  String get adminActionUnblock => 'Desbloqueja';

  @override
  String adminBlockTitle(String user) {
    return 'Vols bloquejar $user?';
  }

  @override
  String get adminBlockMessage =>
      'No podrà iniciar sessió i es tancaran totes les seves sessions. El podràs desbloquejar més endavant.';

  @override
  String adminUnblockTitle(String user) {
    return 'Vols desbloquejar $user?';
  }

  @override
  String get adminUnblockMessage => 'Podrà tornar a iniciar sessió.';

  @override
  String adminWarnTitle(String user) {
    return 'Avís per a $user';
  }

  @override
  String get adminWarnMessage =>
      'L\'usuari el veurà la propera vegada que obri l\'app.';

  @override
  String get adminReasonLabel => 'Motiu';

  @override
  String get adminWarningTextLabel => 'Text de l\'avís';

  @override
  String get adminFieldRequired => 'Aquest camp és obligatori.';

  @override
  String get adminCancel => 'Cancel·la';

  @override
  String get adminSend => 'Envia';

  @override
  String adminBlockedDone(String user) {
    return 'S\'ha bloquejat $user.';
  }

  @override
  String adminUnblockedDone(String user) {
    return 'S\'ha desbloquejat $user.';
  }

  @override
  String adminWarningSent(String user) {
    return 'S\'ha enviat l\'avís a $user.';
  }

  @override
  String get adminActionError =>
      'No s\'ha pogut completar l\'acció. Torna-ho a provar.';

  @override
  String get adminAlreadyBlocked => 'Aquest usuari ja estava bloquejat.';

  @override
  String get adminNotBlocked => 'Aquest usuari ja no estava bloquejat.';

  @override
  String get adminCannotBlockAdmin => 'No es pot bloquejar un administrador.';

  @override
  String get adminUserNotFound => 'Aquest usuari ja no existeix.';

  @override
  String get adminHistoryFilterAll => 'Totes';

  @override
  String get adminHistoryFilterBlock => 'Bloquejos';

  @override
  String get adminHistoryFilterUnblock => 'Desbloquejos';

  @override
  String get adminHistoryFilterWarning => 'Avisos';

  @override
  String adminHistoryBlock(String admin, String user) {
    return '$admin ha bloquejat $user';
  }

  @override
  String adminHistoryUnblock(String admin, String user) {
    return '$admin ha desbloquejat $user';
  }

  @override
  String adminHistoryWarning(String admin, String user) {
    return '$admin ha enviat un avís a $user';
  }

  @override
  String get adminHistoryDeletedUser => 'un compte eliminat';

  @override
  String adminHistoryDate(String date, String time) {
    return '$date a les $time';
  }

  @override
  String get adminHistoryEmpty => 'No hi ha cap acció de moderació.';

  @override
  String get adminHistoryLoadError => 'No s\'ha pogut carregar l\'historial.';

  @override
  String get adminActionHistory => 'Historial de moderació';

  @override
  String adminUserHistoryTitle(String user) {
    return 'Historial de $user';
  }

  @override
  String get adminSummaryTitle => 'Estat del sistema';

  @override
  String get adminSummaryRefresh => 'Actualitza';

  @override
  String get adminSummaryLoadError =>
      'No s\'han pogut carregar les dades del sistema.';

  @override
  String adminSummaryGeneratedAt(String time) {
    return 'Dades de les $time';
  }

  @override
  String get adminStatUsers => 'Usuaris registrats';

  @override
  String adminStatUsersDetail(String admins, String blocked) {
    return '$admins administradors · $blocked bloquejats';
  }

  @override
  String get adminStatEvents => 'Esdeveniments al catàleg';

  @override
  String adminStatEventsDetail(String archived) {
    return '$archived arxivats';
  }

  @override
  String get adminSyncTitle => 'Última sincronització de l\'Agenda Cultural';

  @override
  String get adminSyncNever => 'Encara no s\'ha fet cap sincronització.';

  @override
  String get adminSyncSuccess => 'Correcta';

  @override
  String get adminSyncRetryScheduled => 'Pendent de reintent';

  @override
  String get adminSyncFailed => 'Ha fallat';

  @override
  String get adminSyncUnknown => 'Estat desconegut';

  @override
  String adminSyncNextRetry(String date) {
    return 'Proper intent: $date';
  }

  @override
  String adminSyncCounts(
    String read,
    String inserted,
    String updated,
    String errors,
  ) {
    return '$read llegits · $inserted nous · $updated actualitzats · $errors errors';
  }

  @override
  String get homeSearchHint => 'Cerca esdeveniments, llocs';

  @override
  String get homeOpenProfile => 'Obrir el perfil';

  @override
  String get homeClearSearch => 'Esborrar la cerca';

  @override
  String get eventFinished => 'Finalitzat';

  @override
  String get eventFinishedNotice => 'Aquest esdeveniment ja ha acabat.';

  @override
  String get googleUsernameTitle => 'Tria el teu nom d\'usuari';

  @override
  String get googleUsernameIntro =>
      'És el primer cop que entres amb Google. Tria el nom amb què et veuran els altres usuaris i accepta els termes.';

  @override
  String get googleUsernameSubmit => 'Crea el compte';

  @override
  String get googleLinkTitle => 'Ja tens un compte amb aquest correu';

  @override
  String get googleLinkBody =>
      'Escriu la contrasenya del teu compte de Caliu per vincular-hi Google. Després podràs entrar de les dues maneres.';

  @override
  String get googleLinkSubmit => 'Vincula';

  @override
  String get googleSignInFailed =>
      'No s\'ha pogut iniciar sessió amb Google. Torna-ho a provar.';

  @override
  String get googleTokenRejected =>
      'No s\'ha pogut confirmar el compte de Google. Torna-ho a provar.';

  @override
  String get googleUnavailable =>
      'L\'accés amb Google no està disponible ara mateix.';

  @override
  String get googleLinkWrongPassword => 'La contrasenya no és correcta.';

  @override
  String get googleRegistrationRequired =>
      'Tria un nom d\'usuari per crear el compte.';

  @override
  String get authAccountBlocked =>
      'El teu compte està bloquejat. Si creus que és un error, posa\'t en contacte amb l\'equip de Caliu.';

  @override
  String get googleContinue => 'Continua amb Google';

  @override
  String get loginOr => 'o';

  @override
  String get mobilityTitle => 'COM ARRIBAR-HI';

  @override
  String get mobilityShow => 'Veure mobilitat';

  @override
  String get mobilityScreenTitle => 'Mobilitat sostenible';

  @override
  String get mobilityRoute => 'Ruta';

  @override
  String get mobilitySource => 'Dades de mobilitat de WayGo';

  @override
  String get mobilityOutOfArea =>
      'Les opcions de mobilitat sostenible (Bicing, AMBici i punts de recàrrega) de moment només estan disponibles per als esdeveniments de Barcelona.';

  @override
  String get mobilityBikeStation => 'Estació de bici';

  @override
  String get mobilityChargingPoint => 'Punt de recàrrega';

  @override
  String mobilityBikeStationsWithin(int count, int meters) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estacions de bici a menys de $meters m',
      one: '1 estació de bici a menys de $meters m',
    );
    return '$_temp0';
  }

  @override
  String mobilityFreeSlots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ancoratges lliures',
      one: '1 ancoratge lliure',
      zero: 'Cap ancoratge lliure',
    );
    return '$_temp0';
  }

  @override
  String mobilityChargingPointsWithin(int count, int meters) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punts de recàrrega a menys de $meters m',
      one: '1 punt de recàrrega a menys de $meters m',
    );
    return '$_temp0';
  }

  @override
  String mobilityNearbyPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punts de mobilitat sostenible a la zona',
      one: '1 punt de mobilitat sostenible a la zona',
    );
    return '$_temp0';
  }

  @override
  String mobilityDistance(int meters) {
    return 'a $meters m';
  }

  @override
  String mobilityBikeDetails(int electric, int mechanical, int slots) {
    return '$electric elèctriques · $mechanical mecàniques · $slots ancoratges';
  }

  @override
  String mobilityChargerDetails(int available, int total) {
    return '$available de $total connectors lliures';
  }

  @override
  String get googleSignInCancelled =>
      'Has cancel·lat l\'accés amb Google. Pots tornar-ho a provar quan vulguis.';

  @override
  String get favoritesSelect => 'Selecciona';

  @override
  String favoritesSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionats',
      one: '1 seleccionat',
      zero: 'Cap seleccionat',
    );
    return '$_temp0';
  }

  @override
  String get favoritesSelectAll => 'Selecciona-ho tot';

  @override
  String get favoritesCancelSelection => 'Cancel·la la selecció';

  @override
  String get favoritesShareSelected => 'Comparteix';

  @override
  String favoritesSelectionLimit(int max) {
    return 'Pots compartir fins a $max esdeveniments en un enllaç.';
  }

  @override
  String get shareLinkCreating => 'Creant l’enllaç…';

  @override
  String shareLinkText(int count, String url) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mira aquests $count esdeveniments a Caliu: $url',
      one: 'Mira aquest esdeveniment a Caliu: $url',
    );
    return '$_temp0';
  }

  @override
  String shareLinkDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count esdeveniments ja no existeixen i no s’han inclòs a l’enllaç.',
      one: '1 esdeveniment ja no existeix i no s’ha inclòs a l’enllaç.',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkLoginTitle => 'Comparteix els teus plans';

  @override
  String get shareLinkLoginBody =>
      'Inicia sessió per crear un enllaç amb els esdeveniments que triïs.';

  @override
  String get shareLinkSessionExpired =>
      'La sessió ha caducat. Torna a iniciar sessió per compartir.';

  @override
  String get shareLinkInvalidEvents =>
      'No s’ha pogut crear l’enllaç amb aquesta selecció. Revisa-la i torna-ho a provar.';

  @override
  String get shareLinkEventsNotFound =>
      'Els esdeveniments triats ja no existeixen.';

  @override
  String get shareLinkRateLimited =>
      'Has creat massa enllaços en poc temps. Espera un minut i torna-ho a provar.';

  @override
  String get shareLinkUnavailable =>
      'Ara mateix no es pot crear l’enllaç. Torna-ho a provar.';

  @override
  String get shareLinkNetworkError =>
      'No s’ha pogut connectar per crear l’enllaç. Revisa la connexió i torna-ho a provar.';

  @override
  String get shareLinkError =>
      'No s’ha pogut crear l’enllaç. Torna-ho a provar.';

  @override
  String get sharedPlanTitle => 'Pla compartit';

  @override
  String sharedPlanCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esdeveniments',
      one: '1 esdeveniment',
    );
    return '$_temp0';
  }

  @override
  String sharedPlanMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esdeveniments ja no existeixen.',
      one: '1 esdeveniment ja no existeix.',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanNotFound => 'Aquest enllaç no existeix';

  @override
  String get sharedPlanNotFoundBody =>
      'Comprova que l’enllaç estigui sencer o demana’n un de nou.';

  @override
  String get sharedPlanEmpty => 'Aquest pla ja no està disponible';

  @override
  String get sharedPlanError =>
      'No s’ha pogut carregar el pla. Comprova la connexió i torna-ho a provar.';

  @override
  String get achievementFirstEventTitle => 'Primeres passes';

  @override
  String achievementFirstEventDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Assisteix a $target actes culturals.',
      one: 'Assisteix al teu primer acte cultural.',
    );
    return '$_temp0';
  }

  @override
  String get achievementExplorerTitle => 'Explorador cultural';

  @override
  String achievementExplorerDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Assisteix a $target actes culturals.',
      one: 'Assisteix a $target acte cultural.',
    );
    return '$_temp0';
  }

  @override
  String get achievementMuseumsTitle => 'Amant dels museus';

  @override
  String achievementMuseumsDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Assisteix a $target exposicions.',
      one: 'Assisteix a $target exposició.',
    );
    return '$_temp0';
  }

  @override
  String get achievementFairsTitle => 'Fira rere fira';

  @override
  String achievementFairsDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Assisteix a $target fires.',
      one: 'Assisteix a $target fira.',
    );
    return '$_temp0';
  }

  @override
  String get achievementCollectorTitle => 'Col·leccionista';

  @override
  String achievementCollectorDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Desa $target esdeveniments a Preferits.',
      one: 'Desa $target esdeveniment a Preferits.',
    );
    return '$_temp0';
  }

  @override
  String get achievementSocialTitle => 'Ànima social';

  @override
  String achievementSocialDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Segueix $target persones de la comunitat.',
      one: 'Segueix $target persona de la comunitat.',
    );
    return '$_temp0';
  }

  @override
  String get eventLabelMusic => 'Música';

  @override
  String get eventLabelTheater => 'Teatre';

  @override
  String get eventLabelGastronomy => 'Gastronomia';

  @override
  String get eventLabelArts => 'Arts';

  @override
  String get eventLabelSports => 'Esports';

  @override
  String get eventLabelFoodAndDrink => 'Menjar i beguda';

  @override
  String get eventLabelNightlife => 'Nit';

  @override
  String get eventLabelWorkshops => 'Tallers';

  @override
  String get eventLabelComedy => 'Comèdia';

  @override
  String get eventLabelOutdoors => 'A l’aire lliure';

  @override
  String get eventLabelKids => 'Infantil';

  @override
  String get eventLabelConcerts => 'Concerts';

  @override
  String get eventLabelExhibitions => 'Exposicions';

  @override
  String get eventLabelChristmas => 'Nadal';

  @override
  String get eventLabelCommemorations => 'Commemoracions';

  @override
  String get eventLabelToursAndVisits => 'Rutes i visites';

  @override
  String get eventLabelDance => 'Dansa';

  @override
  String get eventLabelFestivals => 'Festivals i mostres';

  @override
  String get eventLabelTalks => 'Conferències';

  @override
  String get eventLabelFairsAndMarkets => 'Fires i mercats';

  @override
  String get eventLabelCircus => 'Circ';

  @override
  String get eventLabelGaudiYear => 'Any Gaudí';

  @override
  String get eventLabelFestivities => 'Festes';

  @override
  String get eventLabelSeries => 'Cicles';

  @override
  String get eventLabelOpera => 'Òpera';

  @override
  String get eventLabelCourses => 'Cursos';

  @override
  String get eventLabelDigitalCulture => 'Cultura digital';

  @override
  String get eventLabelMagic => 'Màgia';

  @override
  String get eventLabelGiants => 'Gegants';

  @override
  String get eventLabelSardanas => 'Sardanes';

  @override
  String get eventLabelVirtualActivities => 'Activitats virtuals';

  @override
  String get eventLabelClassicalMusic => 'Música clàssica';

  @override
  String get eventLabelJazz => 'Jazz';

  @override
  String get eventLabelCinema => 'Cinema';

  @override
  String get eventLabelPopularFestivals => 'Festes populars';

  @override
  String get eventLabelFamily => 'Família';

  @override
  String get eventLabelFolkCulture => 'Cultura popular';

  @override
  String get eventLabelLiterature => 'Literatura';

  @override
  String get eventLabelFairs => 'Fires';

  @override
  String get eventLabelShows => 'Espectacles';

  @override
  String get eventLabelOutreach => 'Divulgació';

  @override
  String get helpGuidesTitle => 'Guies d’ús';

  @override
  String get helpGuideSearchTitle => 'Trobar esdeveniments';

  @override
  String get helpGuideSearchSubtitle => 'Cerca, filtres i mapa';

  @override
  String get helpGuideSearchStep1Title => 'Cerca per paraules';

  @override
  String get helpGuideSearchStep1Body =>
      'A l’Inici, escriu al camp «Cerca esdeveniments, llocs» el nom d’un acte, d’un lloc o d’un artista.';

  @override
  String get helpGuideSearchStep2Title => 'Obre els filtres';

  @override
  String get helpGuideSearchStep2Body =>
      'Toca «Filtrar» per triar categories, preu, data i hora, comarca o municipi i un radi de distància.';

  @override
  String get helpGuideSearchStep3Title => 'Aplica els filtres';

  @override
  String get helpGuideSearchStep3Body =>
      'Toca «Aplicar filtres» per veure els resultats. Amb «Restablir tot» els treus tots alhora.';

  @override
  String get helpGuideSearchStep4Title => 'Explora el mapa';

  @override
  String get helpGuideSearchStep4Body =>
      'A la pestanya «Mapa», toca un grup de marcadors per apropar-t’hi i «Centrar a la meva ubicació» per tornar on ets.';

  @override
  String get helpGuideSearchStep5Title => 'Obre la fitxa';

  @override
  String get helpGuideSearchStep5Body =>
      'Toca un marcador o un resultat per veure’n la previsualització i, després, la fitxa completa de l’esdeveniment.';

  @override
  String get helpGuideFavoritesTitle => 'Preferits i enllaços compartits';

  @override
  String get helpGuideFavoritesSubtitle =>
      'Desa esdeveniments i comparteix-los amb un enllaç';

  @override
  String get helpGuideFavoritesStep1Title => 'Desa un esdeveniment';

  @override
  String get helpGuideFavoritesStep1Body =>
      'Toca el cor d’una targeta o de la fitxa. Si el tornes a tocar, el treus dels preferits.';

  @override
  String get helpGuideFavoritesStep2Title => 'Consulta els preferits';

  @override
  String get helpGuideFavoritesStep2Body =>
      'Ves a Perfil, pestanya «Guardats». Llisca un esdeveniment cap al costat per treure’l.';

  @override
  String get helpGuideFavoritesStep3Title => 'Tria’n uns quants';

  @override
  String helpGuideFavoritesStep3Body(int max) {
    return 'A «Guardats», toca «Selecciona» o mantén premut un esdeveniment, i marca’n fins a $max.';
  }

  @override
  String get helpGuideFavoritesStep4Title => 'Comparteix l’enllaç';

  @override
  String get helpGuideFavoritesStep4Body =>
      'Toca «Comparteix» per crear un enllaç i envia’l per l’app que vulguis.';

  @override
  String get helpGuideFavoritesStep5Title => 'Obre un pla compartit';

  @override
  String get helpGuideFavoritesStep5Body =>
      'Qui obri l’enllaç veurà el «Pla compartit» amb els esdeveniments que has triat.';

  @override
  String get helpGuideGoingTitle => '«Hi aniré» i check-in';

  @override
  String get helpGuideGoingSubtitle =>
      'Planifica els teus plans i confirma que hi has anat';

  @override
  String get helpGuideGoingStep1Title => 'Marca «Hi aniré»';

  @override
  String get helpGuideGoingStep1Body =>
      'A la fitxa de l’esdeveniment, toca «Hi aniré». El botó passa a dir «Hi aniràs».';

  @override
  String get helpGuideGoingStep2Title => 'Revisa els teus plans';

  @override
  String get helpGuideGoingStep2Body =>
      'Els trobaràs a Perfil, pestanya «Hi aniré», i al «Calendari» de la pestanya «Compte».';

  @override
  String get helpGuideGoingStep3Title => 'Fes check-in';

  @override
  String helpGuideGoingStep3Body(int meters, int minutes) {
    return 'Quan hi siguis, toca «Fer check-in» a la fitxa. Has d’estar a menys de $meters m, des de $minutes minuts abans de l’inici fins a $minutes minuts després de la fi.';
  }

  @override
  String get helpGuideGoingStep4Title => 'Consulta l’historial';

  @override
  String get helpGuideGoingStep4Body =>
      'Els esdeveniments on has fet check-in queden a Perfil, pestanya «Historial», quan s’acaben.';

  @override
  String get helpGuideEventChatTitle => 'Xat de l’esdeveniment';

  @override
  String get helpGuideEventChatSubtitle => 'Parla amb la resta d’assistents';

  @override
  String get helpGuideEventChatStep1Title => 'Qui hi pot entrar';

  @override
  String get helpGuideEventChatStep1Body =>
      'Qui ha marcat «Hi aniré» o hi ha fet check-in. S’obre amb el botó «Xat» de la fitxa.';

  @override
  String get helpGuideEventChatStep2Title => 'Missatges';

  @override
  String get helpGuideEventChatStep2Body =>
      'Escriu a «Escriu un missatge…» i toca «Enviar». Si un missatge no surt, toca «No enviat · Tornar a provar».';

  @override
  String get helpGuideEventChatStep3Title => 'Esborrar un missatge';

  @override
  String get helpGuideEventChatStep3Body =>
      'Mantén premut un missatge teu i tria «Esborrar el missatge». La resta veurà «Missatge retirat per l’autor».';

  @override
  String get helpGuideEventChatStep4Title => 'Avisos de missatges';

  @override
  String get helpGuideEventChatStep4Body =>
      'Amb «Missatges del xat» activat a les notificacions del Perfil, t’avisem dels missatges nous. Si toques l’avís, s’obre el xat.';

  @override
  String get helpGuideAssistantTitle => 'Assistent de plans';

  @override
  String get helpGuideAssistantSubtitle => 'Demana plans al xatbot de Caliu';

  @override
  String get helpGuideAssistantStep1Title => 'Preguntes';

  @override
  String get helpGuideAssistantStep1Body =>
      'A la pestanya «Xat», pregunta què fer, on i quan amb les teves paraules, per exemple «Concerts gratuïts aquesta setmana».';

  @override
  String get helpGuideAssistantStep2Title => 'Filtres entesos';

  @override
  String get helpGuideAssistantStep2Body =>
      'Sota la resposta, «He entès:» mostra la data, el preu o el públic que l’assistent ha tret de la pregunta.';

  @override
  String get helpGuideAssistantStep3Title => 'Itineraris';

  @override
  String get helpGuideAssistantStep3Body =>
      'Si demanes un pla amb diverses parades, l’assistent proposa un «Itinerari». Toca «Veure la ruta a Google Maps» per seguir-lo.';

  @override
  String get helpGuideAssistantStep4Title => 'Converses';

  @override
  String get helpGuideAssistantStep4Body =>
      'Amb «Nova conversa» en comences una altra. Les anteriors són a l’«Historial de converses».';

  @override
  String get helpGuideAchievementsTitle => 'Assoliments';

  @override
  String get helpGuideAchievementsSubtitle =>
      'Medalles per anar a esdeveniments';

  @override
  String get helpGuideAchievementsStep1Title => 'Medalles';

  @override
  String get helpGuideAchievementsStep1Body =>
      'Les trobaràs a «Assoliments», a la pestanya «Compte» del Perfil: de color les aconseguides i en gris les que encara no.';

  @override
  String get helpGuideAchievementsStep2Title => 'Progrés';

  @override
  String get helpGuideAchievementsStep2Body =>
      'Toca una medalla per veure què demana i quant et falta per aconseguir-la.';

  @override
  String get helpGuideAchievementsStep3Title => 'Com es guanyen';

  @override
  String get helpGuideAchievementsStep3Body =>
      'Només compten les assistències confirmades: cada «Fer check-in» suma al progrés de les medalles.';

  @override
  String get helpGuideAchievementsStep4Title => 'Medalla nova';

  @override
  String get helpGuideAchievementsStep4Body =>
      'Quan un check-in en desbloqueja una, surt un avís amb «Veure assoliments».';

  @override
  String get helpTitle => 'Ajuda';

  @override
  String get helpEntrySubtitle => 'Guies i preguntes';

  @override
  String get helpFaqsTitle => 'Preguntes freqüents';

  @override
  String get helpFaqSearchHint => 'Busca preguntes';

  @override
  String get helpFaqEmpty => 'No s\'ha trobat cap pregunta';

  @override
  String get helpFaqCategoryAll => 'Totes';

  @override
  String get helpFaqCategoryEvents => 'Esdeveniments';

  @override
  String get helpFaqCategoryAgenda => 'Agenda i assistència';

  @override
  String get helpFaqCategoryCommunity => 'Comunitat';

  @override
  String get helpFaqCategoryAchievements => 'Check-in i assoliments';

  @override
  String get helpFaqCategoryAccount => 'Compte i privacitat';

  @override
  String get helpFaqCategoryTechnical => 'Problemes tècnics';

  @override
  String get helpFaqFindQuestion => 'Com trobo plans que m\'interessin?';

  @override
  String get helpFaqFindAnswer =>
      'A Inici pots buscar per paraula i filtrar per data, lloc o categoria, i a «Per a tu» tens recomanacions segons els teus gustos. A Mapa veus els esdeveniments que tens a prop.';

  @override
  String get helpFaqMobilityQuestion => 'Per què no em surt «Com arribar-hi»?';

  @override
  String helpFaqMobilityAnswer(String area) {
    return 'Les opcions de mobilitat sostenible (Bicing, AMBici i punts de recàrrega) les dona el servei WayGo i de moment només estan disponibles per als esdeveniments de $area. També cal que l\'esdeveniment tingui la ubicació exacta.';
  }

  @override
  String get helpFaqFinishedQuestion => 'Què vol dir «Finalitzat»?';

  @override
  String get helpFaqFinishedAnswer =>
      'L\'esdeveniment ja s\'ha acabat. El pots continuar consultant, però ja no hi pots fer check-in.';

  @override
  String get helpFaqDataQuestion => 'D\'on surten els esdeveniments?';

  @override
  String get helpFaqDataAnswer =>
      'De l\'Agenda Cultural de les dades obertes de la Generalitat de Catalunya. Caliu l\'actualitza cada dia; si una dada no és correcta, consulta la web oficial de l\'esdeveniment.';

  @override
  String get helpFaqSaveQuestion => 'Com guardo un esdeveniment?';

  @override
  String get helpFaqSaveAnswer =>
      'A la fitxa de l\'esdeveniment, toca «Desar». El trobaràs a Perfil › Guardats.';

  @override
  String get helpFaqGoingQuestion => 'Què vol dir «Hi aniré»?';

  @override
  String get helpFaqGoingAnswer =>
      'Que penses anar-hi. L\'esdeveniment surt a Perfil › Hi aniré, pots entrar al seu xat i reps els recordatoris abans que comenci.';

  @override
  String get helpFaqRemindersQuestion => 'Quan rebré els recordatoris?';

  @override
  String helpFaqRemindersAnswer(
    int dayBeforeHour,
    int minutes,
    int allDayHour,
  ) {
    return 'Si has marcat «Hi aniré», reps un avís el dia abans a les $dayBeforeHour:00 i un altre $minutes minuts abans de començar. Si l\'esdeveniment no té hora, el segon avís arriba a les $allDayHour:00 del mateix dia.';
  }

  @override
  String get helpFaqCalendarQuestion =>
      'Com afegeixo un esdeveniment al calendari?';

  @override
  String get helpFaqCalendarAnswer =>
      'A la fitxa, toca «Afegir al calendari» per portar-lo al calendari del mòbil. A Perfil › Compte › Calendari tens també el calendari de Caliu amb els teus plans.';

  @override
  String get helpFaqShareQuestion => 'Com comparteixo plans amb algú?';

  @override
  String get helpFaqShareAnswer =>
      'Un esdeveniment sol: botó de compartir de la fitxa. Diversos: a Perfil › Guardats, toca «Selecciona», marca\'ls i toca «Comparteix». Qui obri l\'enllaç els veurà encara que no tingui Caliu.';

  @override
  String get helpFaqChatQuestion =>
      'Qui pot escriure al xat d\'un esdeveniment?';

  @override
  String get helpFaqChatAnswer =>
      'Les persones que hi han marcat «Hi aniré» o que hi han fet check-in. Pots eliminar els teus missatges mantenint-los premuts.';

  @override
  String get helpFaqFollowQuestion => 'Com segueixo altres persones?';

  @override
  String get helpFaqFollowAnswer =>
      'A Perfil › Social, busca el seu nom d\'usuari, obre el perfil i toca «Seguir».';

  @override
  String get helpFaqAssistantQuestion =>
      'Què és l\'assistent de la pestanya Xat?';

  @override
  String get helpFaqAssistantAnswer =>
      'És un assistent amb intel·ligència artificial que et proposa esdeveniments de Caliu. Demana-li el que vulguis, per exemple «un pla per dissabte a la tarda a prop de Girona».';

  @override
  String get helpFaqCheckInQuestion => 'Per què no puc fer check-in?';

  @override
  String helpFaqCheckInAnswer(int meters, int minutes) {
    return 'El check-in comprova que ets a l\'esdeveniment. Has de ser a menys de $meters m del lloc, des de $minutes minuts abans que comenci fins a $minutes minuts després que acabi, i amb la ubicació activada i prou precisa. Si ets a dins d\'un edifici, prova-ho a prop d\'una finestra o a l\'entrada.';
  }

  @override
  String get helpFaqAchievementsQuestion => 'Com aconsegueixo assoliments?';

  @override
  String get helpFaqAchievementsAnswer =>
      'Fent check-in als esdeveniments, guardant-ne als preferits i seguint altres persones. A Perfil › Compte › Assoliments veus el progrés de cadascun.';

  @override
  String get helpFaqLanguageQuestion => 'Com canvio l\'idioma?';

  @override
  String get helpFaqLanguageAnswer =>
      'A Perfil › Compte › Idioma. Pots triar català, castellà, anglès o l\'idioma del dispositiu.';

  @override
  String get helpFaqPasswordQuestion => 'He oblidat la contrasenya';

  @override
  String get helpFaqPasswordAnswer =>
      'A la pantalla d\'inici de sessió, toca «He oblidat la contrasenya». Rebràs un correu amb un codi que has d\'enganxar a l\'app abans de 30 minuts per posar-ne una de nova. No el comparteixis amb ningú.';

  @override
  String get helpFaqNotificationsQuestion =>
      'Com trio quines notificacions rebo?';

  @override
  String get helpFaqNotificationsAnswer =>
      'Amb la sessió iniciada, a Perfil › Compte › Notificacions pots activar o desactivar cada tipus d\'avís.';

  @override
  String get helpFaqDeleteQuestion => 'Com elimino el meu compte?';

  @override
  String get helpFaqDeleteAnswer =>
      'A Perfil › Compte, al final de la targeta del compte, toca «Elimina el compte». S\'esborren el perfil i les teves dades, i no es pot desfer.';

  @override
  String get helpFaqLocationQuestion => 'L\'app no troba la meva ubicació';

  @override
  String get helpFaqLocationAnswer =>
      'Comprova que la ubicació del mòbil està activada i que Caliu hi té permís (també a Perfil › Compte › Usar la meva ubicació). Des del navegador, dona permís d\'ubicació a la pàgina a la configuració del navegador i torna-la a carregar.';

  @override
  String get helpFaqPushQuestion => 'No em arriben les notificacions';

  @override
  String get helpFaqPushAnswer =>
      'De moment les notificacions només arriben a l\'app d\'Android, no a la versió web ni a l\'iPhone. Comprova que has acceptat el permís de notificacions i que no les tens desactivades a Perfil › Compte › Notificacions.';

  @override
  String get helpFaqSlowQuestion => 'L\'app tarda a carregar';

  @override
  String get helpFaqSlowAnswer =>
      'Quan fa estona que ningú la fa servir, el servidor de Caliu s\'adorm i la primera càrrega pot trigar fins a un minut. Espera uns segons i torna-ho a provar.';

  @override
  String get helpGlossaryTitle => 'Glossari';

  @override
  String get helpGlossarySearchHint => 'Busca termes';

  @override
  String get helpGlossaryEmpty => 'No s\'ha trobat cap terme';

  @override
  String get helpTermGoingName => 'Hi aniré';

  @override
  String get helpTermGoingDefinition =>
      'Botó per dir que penses anar a un esdeveniment. Activa els recordatoris i et dona accés al seu xat.';

  @override
  String get helpTermCheckInName => 'Check-in';

  @override
  String helpTermCheckInDefinition(int meters) {
    return 'Confirmació que ets a l\'esdeveniment, feta amb la teva ubicació: cal ser a menys de $meters m del lloc.';
  }

  @override
  String get helpTermAchievementName => 'Assoliment';

  @override
  String get helpTermAchievementDefinition =>
      'Insígnia que guanyes en arribar a un objectiu, com anar a diversos esdeveniments o seguir altres persones.';

  @override
  String get helpTermSavedName => 'Guardats';

  @override
  String get helpTermSavedDefinition =>
      'La teva llista d\'esdeveniments desats, a Perfil. Des d\'aquí en pots compartir diversos alhora.';

  @override
  String get helpTermSharedLinkName => 'Enllaç compartit';

  @override
  String get helpTermSharedLinkDefinition =>
      'Adreça amb un o diversos esdeveniments que pots enviar a qualsevol persona, tingui Caliu o no.';

  @override
  String get helpTermEventChatName => 'Xat de l\'esdeveniment';

  @override
  String get helpTermEventChatDefinition =>
      'Conversa entre les persones que hi aniran o que hi han fet check-in.';

  @override
  String get helpTermAssistantName => 'Assistent de plans';

  @override
  String get helpTermAssistantDefinition =>
      'Xat amb intel·ligència artificial, a la pestanya Xat, que et proposa esdeveniments a partir del que li demanes.';

  @override
  String get helpTermForYouName => 'Per a tu';

  @override
  String get helpTermForYouDefinition =>
      'Recomanacions d\'esdeveniments segons els teus gustos i la teva activitat.';

  @override
  String get helpTermReminderName => 'Recordatori';

  @override
  String helpTermReminderDefinition(int minutes) {
    return 'Notificació que reps el dia abans i $minutes minuts abans d\'un esdeveniment marcat amb «Hi aniré».';
  }

  @override
  String get helpTermCalendarName => 'Calendari';

  @override
  String get helpTermCalendarDefinition =>
      'Vista per dies dels teus plans dins de Caliu, a Perfil › Compte › Calendari.';

  @override
  String get helpTermFollowName => 'Seguir';

  @override
  String get helpTermFollowDefinition =>
      'Afegir algú a les persones que segueixes per trobar-lo fàcilment i veure quins esdeveniments teniu en comú.';

  @override
  String get helpTermGettingThereName => 'Com arribar-hi';

  @override
  String helpTermGettingThereDefinition(String area) {
    return 'Secció de la fitxa amb les estacions de bici i els punts de recàrrega propers. De moment, només per als esdeveniments de $area.';
  }

  @override
  String get helpTermFinishedName => 'Finalitzat';

  @override
  String get helpTermFinishedDefinition =>
      'Etiqueta dels esdeveniments que ja s\'han acabat.';

  @override
  String get helpTermAgendaName => 'Agenda Cultural';

  @override
  String get helpTermAgendaDefinition =>
      'Catàleg de dades obertes de la Generalitat de Catalunya d\'on surten els esdeveniments de Caliu. S\'actualitza cada dia.';

  @override
  String get helpTermMapName => 'Mapa';

  @override
  String get helpTermMapDefinition =>
      'Pestanya amb els esdeveniments situats al voltant de la teva ubicació.';

  @override
  String get helpTermFiltersName => 'Filtres';

  @override
  String get helpTermFiltersDefinition =>
      'Opcions per acotar la cerca per data, categoria o municipi.';

  @override
  String get helpTermHistoryName => 'Historial';

  @override
  String get helpTermHistoryDefinition =>
      'Pestanya del perfil amb els esdeveniments on has fet check-in.';

  @override
  String get helpTutorialTitle => 'Tutorial ràpid';

  @override
  String helpTutorialStepCounter(int current, int total) {
    return 'Pas $current de $total';
  }

  @override
  String get helpTutorialTips => 'Consells';

  @override
  String get helpTutorialPrevious => 'Anterior';

  @override
  String get helpTutorialNext => 'Següent';

  @override
  String get helpTutorialFinish => 'Acaba';

  @override
  String get helpTutorialDoneTitle => 'Tutorial completat';

  @override
  String get helpTutorialDoneBody =>
      'Ja saps el més important de Caliu. Si tens dubtes, consulta les guies i les preguntes freqüents.';

  @override
  String get helpTutorialRestart => 'Torna a veure\'l';

  @override
  String get helpTutorialWelcomeTitle => 'Benvingut a Caliu';

  @override
  String get helpTutorialWelcomeBody =>
      'Caliu t\'ajuda a trobar plans culturals arreu de Catalunya, guardar-los i compartir-los.';

  @override
  String get helpTutorialWelcomeTip1 =>
      'Pots fer servir l\'app en català, castellà o anglès.';

  @override
  String get helpTutorialWelcomeTip2 =>
      'Amb un compte, els teus plans es guarden al núvol.';

  @override
  String get helpTutorialWelcomeTip3 =>
      'Pots tornar a aquest tutorial des de Perfil › Ajuda.';

  @override
  String get helpTutorialDiscoverTitle => 'Descobreix plans';

  @override
  String get helpTutorialDiscoverBody =>
      'A Inici busques i filtres esdeveniments, i a Mapa veus els que tens a prop.';

  @override
  String get helpTutorialDiscoverTip1 =>
      '«Per a tu» et recomana plans segons els teus gustos.';

  @override
  String get helpTutorialDiscoverTip2 =>
      'Activa la ubicació per veure el que passa al teu voltant.';

  @override
  String get helpTutorialDiscoverTip3 =>
      'A la pestanya Xat, l\'assistent et proposa plans.';

  @override
  String get helpTutorialSaveTitle => 'Guarda i comparteix';

  @override
  String get helpTutorialSaveBody =>
      'Desa els esdeveniments que t\'agradin i envia\'ls a qui vulguis amb un sol enllaç.';

  @override
  String get helpTutorialSaveTip1 => 'Els trobaràs a Perfil › Guardats.';

  @override
  String get helpTutorialSaveTip2 =>
      'Afegeix-los al calendari des de la fitxa.';

  @override
  String get helpTutorialSaveTip3 =>
      'L\'enllaç s\'obre encara que no tinguin Caliu.';

  @override
  String get helpTutorialGoingTitle => 'Hi aniré i check-in';

  @override
  String get helpTutorialGoingBody =>
      'Marca «Hi aniré» per rebre recordatoris i, quan hi siguis, fes check-in.';

  @override
  String get helpTutorialGoingTip1 =>
      'Amb «Hi aniré» entres al xat de l\'esdeveniment.';

  @override
  String helpTutorialGoingTip2(int meters) {
    return 'Per fer check-in has de ser a menys de $meters m.';
  }

  @override
  String get helpTutorialGoingTip3 => 'Els check-ins queden al teu historial.';

  @override
  String get helpTutorialCommunityTitle => 'Assoliments i comunitat';

  @override
  String get helpTutorialCommunityBody =>
      'Guanya assoliments amb la teva activitat i segueix altres persones per veure què teniu en comú.';

  @override
  String get helpTutorialCommunityTip1 =>
      'Mira el progrés a Perfil › Compte › Assoliments.';

  @override
  String get helpTutorialCommunityTip2 => 'Busca persones a Perfil › Social.';

  @override
  String get helpTutorialCommunityTip3 =>
      'Tria quines notificacions vols a Perfil › Compte.';

  @override
  String get helpContactTitle => 'Contacte i suport';

  @override
  String get helpContactHeading => 'Necessites ajuda?';

  @override
  String get helpContactIntro =>
      'Si l\'ajuda no resol el teu dubte, escriu a l\'equip de Caliu.';

  @override
  String get helpContactEmailLabel => 'Correu';

  @override
  String helpContactCopied(String email) {
    return 'No s\'ha pogut obrir el correu. Hem copiat l\'adreça: $email';
  }

  @override
  String get helpContactResponse =>
      'Llegim tots els missatges i et respondrem tan aviat com puguem.';

  @override
  String get helpContactTipTitle => 'Consell';

  @override
  String get helpContactTip =>
      'Explica què volies fer i què ha passat. Si és d\'un esdeveniment, digues-ne el nom i, si pots, adjunta una captura de pantalla.';

  @override
  String get helpContactMailSubject => 'Ajuda amb Caliu';

  @override
  String get helpContactMailGreeting => 'Hola, necessito ajuda amb Caliu:';

  @override
  String helpContactMailUser(String username) {
    return 'Usuari: $username';
  }

  @override
  String helpContactMailDevice(String language, String platform) {
    return 'Idioma: $language · Plataforma: $platform';
  }
}

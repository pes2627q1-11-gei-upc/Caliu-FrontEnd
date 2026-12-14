// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get notificationSettingsTitle => 'Notificaciones';

  @override
  String get notificationSettingsNearbyEvents => 'Eventos cercanos';

  @override
  String get notificationSettingsChatMessages => 'Mensajes del chat';

  @override
  String get notificationSettingsEventReminders => 'Recordatorios de «Iré»';

  @override
  String get notificationSettingsLoadError =>
      'No se han podido cargar las preferencias de notificación. Vuelve a intentarlo.';

  @override
  String get notificationSettingsSaveError =>
      'No se ha podido guardar la preferencia de notificación. Se ha deshecho el cambio. Vuelve a intentarlo.';

  @override
  String get appTitle => 'Caliu';

  @override
  String get navHome => 'Inicio';

  @override
  String get navMap => 'Mapa';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navChat => 'Chat';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageDevice => 'Dispositivo';

  @override
  String get languageSaveError =>
      'No se ha podido guardar el idioma. Inténtalo de nuevo.';

  @override
  String get locationPrefTitle => 'Usar mi ubicación';

  @override
  String get locationPrefOnSubtitle => 'El mapa se centra donde estás.';

  @override
  String get locationPrefOffSubtitle =>
      'Desactivada: el mapa funciona sin ubicación.';

  @override
  String get locationPrefOsNote =>
      'Caliu no puede retirar el permiso del sistema. Si quieres revocarlo del todo, hazlo en los ajustes del dispositivo.';

  @override
  String get locationPrefOpenSettings => 'Abrir ajustes del sistema';

  @override
  String get locationSaveError =>
      'No se ha podido guardar la preferencia de ubicación. Inténtalo de nuevo.';

  @override
  String get mapBannerDisabledByUser =>
      'Has desactivado la ubicación. Puedes volver a activarla en Perfil.';

  @override
  String get profileSessionReadError =>
      'No se ha podido leer la sesión guardada en el dispositivo.';

  @override
  String get profileSessionExpired =>
      'La sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get profileSessionClearError =>
      'No se ha podido borrar la sesión guardada en el dispositivo.';

  @override
  String get profileUpdateError =>
      'No se ha podido actualizar el perfil. Inténtalo de nuevo.';

  @override
  String get profileUnknownError => 'Error desconocido';

  @override
  String get profileCatalan => 'Català';

  @override
  String get profileSpanish => 'Español';

  @override
  String get profileEnglish => 'English';

  @override
  String get profileOwnTitle => 'Mi perfil';

  @override
  String get profileLogoutTitle => '¿Cerrar sesión?';

  @override
  String get profileLogoutBody =>
      'Tendrás que volver a iniciar sesión para acceder a los datos de tu perfil.';

  @override
  String get profileCancel => 'Cancelar';

  @override
  String get profileLogout => 'Cerrar sesión';

  @override
  String get profileLogoutUnconfirmedTitle =>
      'No se ha podido confirmar el cierre de sesión';

  @override
  String get profileLogoutUnconfirmedBody =>
      'La sesión puede seguir activa en el servidor. Puedes reintentarlo o cerrarla solo en este dispositivo; en ese caso, el token remoto podría seguir siendo válido hasta que caduque.';

  @override
  String get profileKeepSession => 'Mantener la sesión';

  @override
  String get profileRetry => 'Reintentar';

  @override
  String get profileLogoutLocal => 'Cerrar solo aquí';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileAccountTab => 'Cuenta';

  @override
  String get profileSavedTab => 'Guardados';

  @override
  String get profileActivityTab => 'Actividad';

  @override
  String get profileHistoryTab => 'Historial';

  @override
  String get profileServerTitle => 'Estado del servidor';

  @override
  String profileServerInstructions(String url) {
    return 'Comprueba que el móvil puede acceder a la API ($url). Desliza hacia abajo para volver a comprobarlo.';
  }

  @override
  String profileChatbotServerInstructions(String url) {
    return 'Comprueba, a través de la API, que el chatbot responde ($url). Si el servicio estaba dormido, puede tardar unos segundos.';
  }

  @override
  String get profileCheckAgain => 'Volver a comprobar';

  @override
  String get profileUnnamedUser => 'Sin nombre de usuario';

  @override
  String get profileEditUsername => 'Editar el nombre de usuario';

  @override
  String get profileFollowers => 'Seguidores';

  @override
  String get profileFollowing => 'Siguiendo';

  @override
  String get profileNoPreferences =>
      'Todavía no tienes preferencias guardadas.';

  @override
  String profilePreferences(String categories) {
    return 'Preferencias: $categories';
  }

  @override
  String get profileEditPreferences => 'Editar las preferencias';

  @override
  String get profileAchievements => 'Logros';

  @override
  String get profileSigningOut => 'Cerrando sesión…';

  @override
  String get profileDeleteAccount => 'Eliminar la cuenta';

  @override
  String get profileDeletingAccount => 'Eliminando la cuenta…';

  @override
  String get profileDeleteAccountTitle => '¿Quieres eliminar la cuenta?';

  @override
  String get profileDeleteAccountBody =>
      'Se borrarán tu perfil, tus favoritos, tus planes y todo tu historial. Esta acción no se puede deshacer.';

  @override
  String get profileDeleteAccountContinue => 'Continuar';

  @override
  String get profileDeleteAccountConfirmTitle => '¿Estás seguro?';

  @override
  String get deleteAccountWithGoogle =>
      'Confirma tu identidad con la contraseña o la cuenta de Google vinculada. Pulsa el botón de eliminación para borrar definitivamente la cuenta y los datos.';

  @override
  String get profileDeleteAccountConfirmBody =>
      'Es la última confirmación. Escribe tu contraseña para eliminar la cuenta. Una vez eliminada, no podrás recuperar la cuenta ni los datos.';

  @override
  String get profileDeleteAccountConfirm => 'Eliminar definitivamente';

  @override
  String get profileAccountDeleted => 'Se ha eliminado la cuenta';

  @override
  String get profileAccessAccount => 'Accede a tu cuenta';

  @override
  String get profileSignIn => 'Iniciar sesión';

  @override
  String get profileRegisterPrompt => '¿Todavía no tienes cuenta? Regístrate';

  @override
  String get profileChangeUsername => 'Cambiar el nombre de usuario';

  @override
  String get profileUsername => 'Nombre de usuario';

  @override
  String get profileSave => 'Guardar';

  @override
  String get profileConnected => 'Conectado';

  @override
  String get profileDisconnected => 'No se puede conectar';

  @override
  String profileServerStatus(String status) {
    return 'estado: $status';
  }

  @override
  String get navForYou => 'Para ti';

  @override
  String get profileChangePhoto => 'Cambiar la foto de perfil';

  @override
  String get profileTakePhoto => 'Hacer una foto';

  @override
  String get profileChoosePhoto => 'Elegir de la galería';

  @override
  String get profilePickerError =>
      'No se ha podido abrir la cámara o la galería';

  @override
  String get profilePhotoUpdated => 'Foto de perfil actualizada';

  @override
  String get profileUploadError => 'No se ha podido subir la foto';

  @override
  String get profileCropError => 'No se ha podido recortar la imagen';

  @override
  String get profileCropTitle => 'Recortar la foto';

  @override
  String get profileCropInstructions =>
      'Mueve y amplía la foto para encuadrarla dentro del cuadrado.';

  @override
  String get profileCropCancel => 'Cancelar';

  @override
  String get profileCropping => 'Recortando…';

  @override
  String get profileCropDone => 'Listo';

  @override
  String get authUsernameRequired => 'El nombre de usuario es obligatorio.';

  @override
  String get authUsernameLength =>
      'El nombre de usuario debe tener entre 3 y 30 caracteres.';

  @override
  String get authUsernameCharacters =>
      'Usa solo letras, números, puntos, guiones o guiones bajos.';

  @override
  String get authEmailRequired => 'El correo electrónico es obligatorio.';

  @override
  String get authEmailInvalid => 'Introduce un correo electrónico válido.';

  @override
  String get authPasswordRequired => 'La contraseña es obligatoria.';

  @override
  String get authPasswordShort =>
      'La contraseña debe tener al menos 8 caracteres.';

  @override
  String get authPasswordLong =>
      'La contraseña no puede superar los 72 bytes UTF-8.';

  @override
  String get authPasswordControls =>
      'La contraseña no puede contener caracteres de control.';

  @override
  String get authPasswordMismatch => 'Las contraseñas no coinciden.';

  @override
  String get loginPasswordChanged =>
      'Contraseña cambiada. Ya puedes iniciar sesión con la nueva.';

  @override
  String get loginSessionSaveError =>
      'No se ha podido guardar la sesión de forma segura. Inténtalo de nuevo.';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginWelcome => 'Te damos la bienvenida de nuevo';

  @override
  String get loginIntro =>
      'Inicia sesión para acceder a tu perfil y tus preferencias.';

  @override
  String get loginEmail => 'Correo electrónico';

  @override
  String get loginPassword => 'Contraseña';

  @override
  String get loginShowPassword => 'Mostrar la contraseña';

  @override
  String get loginHidePassword => 'Ocultar la contraseña';

  @override
  String get loginForgotPassword => 'He olvidado mi contraseña';

  @override
  String get registerSessionSaveError =>
      'La cuenta se ha creado, pero no se ha podido guardar la sesión de forma segura. Inicia sesión para continuar.';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get registerWelcome => 'Únete a Caliu';

  @override
  String get registerIntro =>
      'Crea tu cuenta para acceder a las funciones personalizadas.';

  @override
  String get registerUsername => 'Nombre de usuario';

  @override
  String get registerEmail => 'Correo electrónico';

  @override
  String get registerPassword => 'Contraseña';

  @override
  String get registerPasswordHelp =>
      'Mínimo 8 caracteres Unicode y máximo 72 bytes UTF-8.';

  @override
  String get registerShowPassword => 'Mostrar la contraseña';

  @override
  String get registerHidePassword => 'Ocultar la contraseña';

  @override
  String get registerConfirmPassword => 'Repite la contraseña';

  @override
  String get passwordResetSendError =>
      'No se ha podido enviar el correo. Inténtalo de nuevo.';

  @override
  String get passwordResetTitle => 'He olvidado mi contraseña';

  @override
  String get passwordResetRecover => 'Recupera tu cuenta';

  @override
  String get passwordResetIntro =>
      'Escribe el correo de tu cuenta y te enviaremos un código para crear una contraseña nueva.';

  @override
  String get passwordResetEmail => 'Correo electrónico';

  @override
  String get passwordResetSend => 'Enviar instrucciones';

  @override
  String get passwordResetHaveCode => 'Ya tengo un código';

  @override
  String get passwordResetCheckEmail => 'Revisa tu correo';

  @override
  String passwordResetEmailSent(String email) {
    return 'Si $email corresponde a una cuenta de Caliu, recibirás un correo con un código para cambiar la contraseña. El código caduca al cabo de un tiempo.';
  }

  @override
  String get passwordResetEnterCode => 'Introducir el código';

  @override
  String get passwordResetResend => 'No lo he recibido: reenviar';

  @override
  String get passwordResetChangeError =>
      'No se ha podido cambiar la contraseña. Inténtalo de nuevo.';

  @override
  String get newPasswordTitle => 'Nueva contraseña';

  @override
  String get newPasswordIntro =>
      'Escribe el código que te hemos enviado por correo y tu nueva contraseña.';

  @override
  String get newPasswordCode => 'Código del correo';

  @override
  String get newPasswordCodeRequired => 'Escribe el código del correo.';

  @override
  String get newPasswordLabel => 'Contraseña nueva';

  @override
  String get newPasswordShow => 'Mostrar la contraseña';

  @override
  String get newPasswordHide => 'Ocultar la contraseña';

  @override
  String get newPasswordConfirm => 'Repite la contraseña nueva';

  @override
  String get newPasswordSave => 'Cambiar la contraseña';

  @override
  String get eventDatePending => 'Fecha por confirmar';

  @override
  String get eventToday => 'Hoy';

  @override
  String get eventTomorrow => 'Mañana';

  @override
  String eventUntil(String date) {
    return 'Hasta el $date';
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
  String get eventFree => 'Gratis';

  @override
  String get eventLoadError => 'Error al cargar el evento';

  @override
  String get eventInvalidOfficialUrl => 'El enlace oficial no es válido';

  @override
  String get eventOpenUrlError => 'No se ha podido abrir el enlace';

  @override
  String get eventLocationUnavailable =>
      'La ubicación del evento no está disponible';

  @override
  String get eventRouteError => 'No se ha podido abrir la ruta en Google Maps';

  @override
  String get eventRetry => 'Volver a intentar';

  @override
  String get eventShare => 'Compartir';

  @override
  String get eventShareDate => 'Fecha';

  @override
  String get eventSharePlace => 'Lugar';

  @override
  String get eventShareError =>
      'No se ha podido compartir el evento. Vuelve a intentarlo.';

  @override
  String get eventCalendarError => 'No se ha podido abrir Google Calendar';

  @override
  String get eventAddToCalendar => 'Añadir al calendario';

  @override
  String get eventShowOnMap => 'Ver en el mapa';

  @override
  String get eventAbout => 'SOBRE EL EVENTO';

  @override
  String get eventOfficialWebsite => 'Web oficial';

  @override
  String get eventDirections => 'Ver ruta';

  @override
  String get eventViewDetails => 'Ver detalles';

  @override
  String get mapRationaleTitle => 'Ubicación';

  @override
  String get mapRationaleBody =>
      'Caliu usa tu ubicación para centrar el mapa y mostrarte eventos cercanos. No la compartimos con terceros.';

  @override
  String get mapRationaleContinue => 'Continuar';

  @override
  String get mapRationaleNotNow => 'Ahora no';

  @override
  String get mapBannerDenied =>
      'Sin ubicación: explora Cataluña o busca por comarca y municipio.';

  @override
  String get mapBannerDeniedForever =>
      'Permiso de ubicación bloqueado. Abre los ajustes para activarlo.';

  @override
  String get mapBannerServiceOff =>
      'Los servicios de ubicación están desactivados.';

  @override
  String get mapBannerGpsFailed => 'No se ha podido obtener la ubicación GPS.';

  @override
  String get mapSettings => 'Ajustes';

  @override
  String get mapRetry => 'Reintentar';

  @override
  String get mapOpenSettingsTitle => 'Permiso de ubicación';

  @override
  String get mapOpenSettingsBody =>
      'Has bloqueado el acceso a la ubicación. Sin este permiso no podemos centrar el mapa en tu posición.\n\n¿Quieres abrir los ajustes de la app para activarlo?';

  @override
  String get mapOpenSettingsConfirm => 'Abrir ajustes';

  @override
  String get locationHelpTitle => 'Activa la ubicación en el navegador';

  @override
  String get locationHelpBody =>
      'Desde el navegador, Caliu no puede abrir los ajustes del móvil. Para activar la ubicación:\n\n• iPhone: Ajustes › Privacidad y seguridad › Localización. Actívala y, en la lista, toca el navegador (Sitios web de Safari o Chrome) y elige «Cuando se use la app». Si aún no funciona, en Safari: Ajustes › Apps › Safari › Ubicación › Preguntar.\n\nEn Safari, abre Caliu y toca Menú de página › Ajustes del sitio web › Ubicación. Elige «Preguntar» o «Permitir».\n\n• Android: toca el icono de la izquierda de la dirección › Permisos › Ubicación › Permitir.\n\n• Ordenador: haz clic en el icono de la izquierda de la dirección y permite la ubicación.\n\nDespués, vuelve a cargar la página.';

  @override
  String get locationAppTitle => 'Activa la ubicación para Caliu';

  @override
  String get locationAppBody =>
      'Android › Ajustes › Aplicaciones › Caliu › Permisos › Ubicación › Permitir solo mientras se usa la aplicación.\n\niPhone › Ajustes › Privacidad y seguridad › Localización › Caliu › Cuando se use la app.\n\nVuelve a Caliu e inténtalo de nuevo.';

  @override
  String get locationHelpOk => 'Entendido';

  @override
  String get mapComarcaLabel => 'Comarca';

  @override
  String get mapLocalityHint => 'Comarca o municipio';

  @override
  String get mapMunicipalityLabel => 'Municipio';

  @override
  String get mapAllComarques => 'Todas las comarcas';

  @override
  String get mapAllMunicipalities => 'Todos los municipios';

  @override
  String get mapLocationsLoadError =>
      'No se han podido cargar las comarcas y los municipios.';

  @override
  String get mapNoEventsForPlace => 'No hay eventos en esta localidad.';

  @override
  String get mapNoCoordinatesForPlace =>
      'Los eventos de esta localidad no tienen coordenadas para mostrarlos en el mapa.';

  @override
  String get mapEventsLoadError => 'No se han podido cargar los eventos.';

  @override
  String get mapNoEventsInRadius =>
      'No hay eventos con ubicación dentro de este radio.';

  @override
  String get mapOpenMapsError => 'No se ha podido abrir Google Maps';

  @override
  String get mapTitle => 'Mapa';

  @override
  String get mapRecenter => 'Centrar en mi ubicación';

  @override
  String get mapEnableLocation => 'Activar ubicación';

  @override
  String get mapSearch => 'Buscar';

  @override
  String get mapRefresh => 'Actualizar';

  @override
  String get mapOpenInMaps => 'Abrir en Google Maps ↗';

  @override
  String get searchLoadError => 'Error al buscar eventos';

  @override
  String get searchLocationsError =>
      'No se han podido cargar las comarcas y los municipios.';

  @override
  String get searchFilter => 'Filtrar';

  @override
  String get searchCloseFilters => 'Cerrar filtros';

  @override
  String get searchReset => 'Restablecer todo';

  @override
  String get searchHint => 'Busca eventos, lugares…';

  @override
  String get searchClear => 'Borrar búsqueda';

  @override
  String get searchCategories => 'CATEGORÍAS';

  @override
  String get searchAllCounties => 'Todas las comarcas';

  @override
  String get searchAllMunicipalities => 'Todos los municipios';

  @override
  String get searchCounty => 'Comarca';

  @override
  String get searchMunicipality => 'Municipio';

  @override
  String get searchNoLocations => 'No hay localidades disponibles.';

  @override
  String get searchReloadLocations => 'Volver a cargar localidades';

  @override
  String get searchPrice => 'PRECIO';

  @override
  String get searchAnyPrice => 'Todos';

  @override
  String get searchFree => 'Gratis';

  @override
  String get searchPaid => 'De pago';

  @override
  String get searchDateTime => 'FECHA Y HORA';

  @override
  String get searchCounting => 'Contando…';

  @override
  String get searchUnavailable => 'No disponible';

  @override
  String get searchApply => 'Aplicar filtros';

  @override
  String get searchRadius => 'RADIO DE DISTANCIA';

  @override
  String get searchLocating => 'Obteniendo ubicación…';

  @override
  String get searchRemoveRadius => 'Quitar radio';

  @override
  String get searchTitle => 'Buscar';

  @override
  String get searchFilters => 'Filtros';

  @override
  String get searchSearching => 'Buscando…';

  @override
  String get searchSubmit => 'Buscar';

  @override
  String get searchRetry => 'Volver a intentar';

  @override
  String get searchEmpty => 'No hay eventos con estos criterios';

  @override
  String searchEventCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString eventos',
      one: '$countString evento',
    );
    return '$_temp0';
  }

  @override
  String get searchToday => 'Hoy';

  @override
  String get searchTomorrow => 'Mañana';

  @override
  String get searchWeekend => 'Fin de semana';

  @override
  String get searchLocationRequired =>
      'No podemos aplicar el radio sin tu ubicación. Actívala e inténtalo de nuevo.';

  @override
  String get searchCountError => 'No se ha podido calcular el recuento.';

  @override
  String get preferencesLoadError =>
      'No se han podido cargar las categorías o preferencias. Inténtalo de nuevo.';

  @override
  String get preferencesSaveError =>
      'No se han podido guardar las preferencias. Inténtalo de nuevo.';

  @override
  String get preferencesTitle => 'Preferencias culturales';

  @override
  String get preferencesRetry => 'Inténtalo de nuevo';

  @override
  String get preferencesRadius => 'Radio de actividad';

  @override
  String preferencesRadiusDescription(String distance) {
    return 'El mapa y la búsqueda mostrarán los eventos a menos de $distance km de tu ubicación.';
  }

  @override
  String get preferencesNoDistanceLimit => 'Sin límite de distancia.';

  @override
  String get preferencesNoCategories =>
      'Ahora mismo no hay categorías disponibles.';

  @override
  String get preferencesChooseCategories =>
      'Elige las categorías que te interesan';

  @override
  String get preferencesSave => 'Guardar preferencias';

  @override
  String publicSharedEvents(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString eventos compartidos',
      one: '1 evento compartido',
      zero: 'Ningún evento compartido',
    );
    return '$_temp0';
  }

  @override
  String publicFollowersNoun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'seguidores',
      one: 'seguidor',
    );
    return '$_temp0';
  }

  @override
  String publicFollowingNoun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'siguiendo',
      one: 'siguiendo',
    );
    return '$_temp0';
  }

  @override
  String get publicLoadError => 'No se ha podido cargar el perfil';

  @override
  String get publicFollowError => 'No se ha podido actualizar el seguimiento';

  @override
  String publicUnfollowed(String username) {
    return 'Has dejado de seguir a $username';
  }

  @override
  String publicFollowed(String username) {
    return 'Ahora sigues a $username';
  }

  @override
  String get publicLoginNotice =>
      'Inicia sesión para ver los perfiles de otros usuarios.';

  @override
  String get publicLoginTitle =>
      'Inicia sesión para ver los perfiles de otros usuarios';

  @override
  String get publicSignIn => 'Iniciar sesión';

  @override
  String get publicNotFound => 'Este usuario no existe';

  @override
  String get publicNotFoundBody =>
      'Puede que haya cambiado de nombre o eliminado la cuenta. Comprueba el enlace e inténtalo de nuevo.';

  @override
  String get publicRetry => 'Volver a intentar';

  @override
  String get publicSharedEventsHelp =>
      'Eventos a los que habéis asistido ambos';

  @override
  String get publicFollowing => 'Siguiendo';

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
  String get followListLoadError => 'No se han podido cargar las listas';

  @override
  String get followListFollowers => 'Seguidores';

  @override
  String get followListFollowing => 'Siguiendo';

  @override
  String get followListRetry => 'Volver a intentar';

  @override
  String get followListNoFollowers => 'Todavía no tiene seguidores';

  @override
  String get followListNoFollowing => 'Todavía no sigue a nadie';

  @override
  String get followListYouFollow => 'Lo sigues';

  @override
  String get achievementsUnlocked => 'Conseguida';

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
  String get achievementsLoadError => 'No se han podido cargar los logros';

  @override
  String get achievementsLoginNotice => 'Inicia sesión para ver tus logros.';

  @override
  String get achievementsTitle => 'Logros';

  @override
  String get achievementsLoginTitle => 'Inicia sesión para ver tus logros';

  @override
  String get achievementsSignIn => 'Iniciar sesión';

  @override
  String get achievementsRetry => 'Volver a intentar';

  @override
  String get achievementsRefresh => 'Actualizar';

  @override
  String get achievementsEmpty => 'Todavía no hay logros disponibles';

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
      other: '$totalString medallas',
      one: '$totalString medalla',
    );
    return '$unlockedString de $_temp0';
  }

  @override
  String get achievementsComplete => '¡Has completado la colección!';

  @override
  String get achievementsKeepGoing =>
      'Sigue participando para completar la colección.';

  @override
  String get achievementsMedalUnlocked => 'Medalla conseguida';

  @override
  String get achievementsMedalLocked => 'Medalla bloqueada';

  @override
  String get achievementsUnlockedExclamation => '¡Conseguida!';

  @override
  String achievementsProgress(int progress, int target) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return 'Progreso: $progressString de $targetString';
  }

  @override
  String get activityToday => 'hoy';

  @override
  String get activityYesterday => 'ayer';

  @override
  String activityDaysAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $countString días',
      one: 'hace 1 día',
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
      other: 'Últimos $countString meses',
      one: 'Último mes',
    );
    return '$_temp0';
  }

  @override
  String get activityLoadError => 'No se ha podido cargar la actividad';

  @override
  String get activityLoginNotice => 'Inicia sesión para ver tu actividad.';

  @override
  String get activityLoginTitle => 'Inicia sesión para ver tu actividad';

  @override
  String get activitySignIn => 'Iniciar sesión';

  @override
  String get activityRetry => 'Volver a intentar';

  @override
  String get activityEmpty => 'Todavía no hay actividad';

  @override
  String get activityEmptyBody => 'Aquí verás los eventos a los que asistas.';

  @override
  String get activityNoRecent => 'Ninguna asistencia en este periodo.';

  @override
  String get activityOlder => 'Anteriores';

  @override
  String activitySectionCount(String title, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$title · $countString';
  }

  @override
  String activityAttendedWhen(String when) {
    return 'Has asistido a · $when';
  }

  @override
  String attendedYearCount(String year, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString eventos',
      one: '$countString evento',
    );
    return '$year · $_temp0';
  }

  @override
  String get attendedLoadError => 'No se ha podido cargar el historial';

  @override
  String get attendedLoginNotice => 'Inicia sesión para ver tu historial.';

  @override
  String get attendedLoginTitle => 'Inicia sesión para ver tu historial';

  @override
  String get attendedSignIn => 'Iniciar sesión';

  @override
  String get attendedRetry => 'Volver a intentar';

  @override
  String get attendedEmpty => 'Todavía no has asistido a ningún evento';

  @override
  String get attendedEmptyBody =>
      'Cuando asistas a exposiciones, ferias o conciertos, los encontrarás aquí para recordarlos.';

  @override
  String get favoritesRemoveError => 'No se ha podido quitar de favoritos';

  @override
  String get favoritesRestoreError =>
      'No se ha podido volver a añadir a favoritos';

  @override
  String favoritesRemoved(String title) {
    return '\"$title\" se ha eliminado de favoritos';
  }

  @override
  String get favoritesUndo => 'Deshacer';

  @override
  String get favoritesLoginTitle => 'Inicia sesión para ver tus favoritos';

  @override
  String get favoritesSignIn => 'Iniciar sesión';

  @override
  String get favoritesRetry => 'Volver a intentar';

  @override
  String get favoritesEmpty => 'Todavía no tienes favoritos';

  @override
  String get favoritesEmptyBody =>
      'Toca el corazón de un evento para guardarlo aquí y encontrarlo fácilmente.';

  @override
  String get favoritesRemove => 'Quitar';

  @override
  String get favoritesLoginNotice =>
      'Inicia sesión para guardar tus favoritos.';

  @override
  String get favoritesLoginDialogTitle => 'Guarda tus favoritos';

  @override
  String get favoritesLoginDialogBody =>
      'Inicia sesión para guardar eventos en Favoritos y encontrarlos desde cualquier dispositivo.';

  @override
  String get favoritesNotNow => 'Ahora no';

  @override
  String get favoritesLoginAction => 'Iniciar sesión';

  @override
  String get favoritesUpdateError =>
      'No se han podido actualizar los favoritos';

  @override
  String get favoritesSaved => 'Guardado';

  @override
  String get favoritesSave => 'Guardar';

  @override
  String get favoritesRemoveTooltip => 'Quitar de favoritos';

  @override
  String get favoritesAddTooltip => 'Añadir a favoritos';

  @override
  String get favoritesAdded => 'Añadido a favoritos';

  @override
  String get alertsUpdateError => 'No se han podido actualizar las alertas';

  @override
  String get alertsMute => 'Silenciar alertas';

  @override
  String get alertsEnable => 'Activar alertas';

  @override
  String alertsEnabledFor(String title) {
    return 'Alertas activadas para \"$title\"';
  }

  @override
  String alertsMutedFor(String title) {
    return 'Alertas silenciadas para \"$title\"';
  }

  @override
  String publicViewProfile(String username) {
    return 'Ver el perfil de $username';
  }

  @override
  String get recommendationsLoadError =>
      'No se han podido cargar las recomendaciones. Inténtalo de nuevo.';

  @override
  String get recommendationsLoginNotice =>
      'Inicia sesión para ver tus recomendaciones.';

  @override
  String get recommendationsTitle => 'Para ti';

  @override
  String get recommendationsLoading => 'Cargando recomendaciones…';

  @override
  String get recommendationsRefresh => 'Actualizar';

  @override
  String get recommendationsLoginTitle =>
      'Inicia sesión para ver recomendaciones para ti';

  @override
  String get recommendationsLoginBody =>
      'Las elaboramos a partir de tus favoritos, tus preferencias y tu ubicación.';

  @override
  String get recommendationsSignIn => 'Iniciar sesión';

  @override
  String get recommendationsRetry => 'Volver a intentar';

  @override
  String get recommendationsEmptyRadius =>
      'No hay recomendaciones dentro de tu radio de actividad';

  @override
  String get recommendationsEmpty =>
      'Todavía no tenemos recomendaciones para ti';

  @override
  String get recommendationsExpandRadius =>
      'Puedes ampliar el radio en Perfil → Preferencias.';

  @override
  String get recommendationsChoosePreferences =>
      'Guarda algunos eventos en favoritos o elige tus categorías en Perfil → Preferencias.';

  @override
  String recommendationsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString recomendaciones',
      one: '$countString recomendación',
    );
    return '$_temp0';
  }

  @override
  String get homeForYou => 'PARA TI';

  @override
  String get homeRecommendations => 'Recomendaciones';

  @override
  String get homeSeeAll => 'Ver todo';

  @override
  String get homeSeeAllRecommendations => 'Ver todas las recomendaciones';

  @override
  String get chatSuggestionToday => '¿Qué puedo hacer hoy en Barcelona?';

  @override
  String get chatSuggestionFamily => 'Planes con niños este fin de semana';

  @override
  String get chatSuggestionConcerts => 'Conciertos gratis esta semana';

  @override
  String get chatNewSaved =>
      'Nueva conversación. La anterior está en el historial.';

  @override
  String get chatNewNotSaved =>
      'Nueva conversación. No se ha podido guardar la anterior en el historial.';

  @override
  String get chatTitle => 'Asistente de Caliu';

  @override
  String get chatHistory => 'Historial de conversaciones';

  @override
  String get chatNewConversation => 'Nueva conversación';

  @override
  String get chatWelcome => '¡Hola! Soy el asistente de Caliu';

  @override
  String get chatIntro =>
      'Pregúntame qué hacer, dónde y cuándo, y te propondré planes culturales.';

  @override
  String get chatLoginTitle => 'Inicia sesión para hablar con el asistente';

  @override
  String get chatSignIn => 'Iniciar sesión';

  @override
  String get chatClose => 'Cerrar';

  @override
  String get chatInputHint => 'Pregunta qué hacer, dónde y cuándo…';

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
      'Se ha producido un error inesperado. Inténtalo de nuevo.';

  @override
  String get chatHistoryTitle => 'Historial de conversaciones';

  @override
  String get chatHistoryLoadError => 'No se ha podido cargar el historial';

  @override
  String get chatHistoryRetry => 'Inténtalo de nuevo';

  @override
  String get chatHistoryEmpty => 'Todavía no tienes conversaciones';

  @override
  String get chatHistoryEmptyBody =>
      'Cuando hagas una pregunta al asistente, la conversación aparecerá aquí para que puedas volver a abrirla.';

  @override
  String get chatHistoryCurrent => 'Conversación actual';

  @override
  String get chatDatePassed => 'Fecha ya pasada';

  @override
  String get chatWeekend => 'Fin de semana';

  @override
  String chatDateRange(String start, String end) {
    return 'Del $start al $end';
  }

  @override
  String get chatFree => 'Gratis';

  @override
  String chatPriceUpTo(String amount) {
    return 'Hasta $amount €';
  }

  @override
  String get chatMorning => 'Mañana';

  @override
  String get chatMidday => 'Mediodía';

  @override
  String get chatAfternoon => 'Tarde';

  @override
  String get chatEvening => 'Atardecer';

  @override
  String get chatNight => 'Noche';

  @override
  String get chatFamily => 'Familiar';

  @override
  String get chatChildren => 'Infantil';

  @override
  String chatInterpretedFilters(String filters) {
    return 'Filtros interpretados: $filters';
  }

  @override
  String get chatUnderstood => 'He entendido:';

  @override
  String get chatNotSent => 'No enviado · Reintentar';

  @override
  String get chatIncompleteReply =>
      'El asistente no ha podido responder por completo.';

  @override
  String get chatRetry => 'Volver a intentar';

  @override
  String chatViewEvent(String title) {
    return 'Ver detalles de $title';
  }

  @override
  String get chatTyping => 'El asistente está escribiendo';

  @override
  String chatStops(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString paradas',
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
      other: '$countString min a pie',
      one: '$countString min a pie',
    );
    return '$_temp0';
  }

  @override
  String get chatItinerary => 'Itinerario';

  @override
  String get chatOpenRoute => 'Ver la ruta en Google Maps';

  @override
  String chatViewStep(String title) {
    return 'Ver detalles de $title';
  }

  @override
  String get chatConversationMissing => 'Esta conversación ya no existe.';

  @override
  String get chatSessionExpired =>
      'La sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get authProfileFormatError =>
      'El perfil recibido no tiene el formato esperado.';

  @override
  String get authCreateAccountError => 'No se ha podido crear la cuenta.';

  @override
  String get authAccountConflict =>
      'Este correo electrónico o nombre de usuario ya está en uso.';

  @override
  String get authNetworkError =>
      'No se ha podido conectar con el servidor. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get authSignInError => 'No se ha podido iniciar sesión.';

  @override
  String authUnexpectedStatus(int status) {
    return 'El servidor ha devuelto una respuesta inesperada ($status).';
  }

  @override
  String get authInvalidResponse =>
      'El servidor ha devuelto una respuesta de autenticación no válida.';

  @override
  String get authLoadProfileError => 'No se ha podido cargar el perfil.';

  @override
  String get authUpdateProfileError => 'No se ha podido actualizar el perfil.';

  @override
  String get authUsernameConflict => 'Este nombre de usuario ya está en uso.';

  @override
  String get authLoadPreferencesError =>
      'No se han podido cargar las preferencias.';

  @override
  String get authSavePreferencesError =>
      'No se han podido guardar las preferencias.';

  @override
  String get authPreferencesFormatError =>
      'La respuesta de categorías o preferencias no tiene el formato esperado.';

  @override
  String get authLoadCategoriesError =>
      'No se han podido cargar las categorías.';

  @override
  String get authReviewInput => 'Revisa los datos introducidos.';

  @override
  String get authSessionInvalid =>
      'La sesión o las credenciales no son válidas. Vuelve a iniciar sesión.';

  @override
  String get authTooManyAttempts =>
      'Se han realizado demasiados intentos. Espera un poco e inténtalo de nuevo.';

  @override
  String get authServerError =>
      'El servidor ha tenido un problema. Inténtalo más tarde.';

  @override
  String get authLogoutError => 'No se ha podido cerrar la sesión.';

  @override
  String get authDeleteAccountError =>
      'No se ha podido eliminar la cuenta. Vuelve a intentarlo.';

  @override
  String get authDeleteAccountWrongPassword => 'La contraseña no es correcta.';

  @override
  String get eventsLocationsFormatError =>
      'Respuesta inesperada del catálogo de localidades';

  @override
  String eventsHttpStatus(int status) {
    return 'HTTP $status';
  }

  @override
  String get eventsUnexpectedResponse => 'Respuesta inesperada';

  @override
  String get eventsListFormatError => 'Respuesta inesperada de /events';

  @override
  String eventsDetailFormatError(String id) {
    return 'Respuesta inesperada de /events/$id';
  }

  @override
  String get eventsCategoriesFormatError =>
      'Respuesta inesperada de /events/categories';

  @override
  String eventsConnectionError(String url, String detail) {
    return 'No se ha podido conectar a $url ($detail)';
  }

  @override
  String get eventsNotFound => 'Evento no encontrado';

  @override
  String eventsApiError(int status, String detail) {
    return 'API $status: $detail';
  }

  @override
  String get chatRequestTimeout =>
      'El asistente está tardando demasiado en responder. Inténtalo de nuevo.';

  @override
  String get chatConnectionError =>
      'No se ha podido conectar con el asistente. Comprueba la conexión.';

  @override
  String get chatUnexpectedResponse =>
      'El asistente ha devuelto una respuesta inesperada.';

  @override
  String get chatUnavailable =>
      'El asistente no está disponible ahora mismo. Inténtalo dentro de un rato.';

  @override
  String get chatResponseTimeout =>
      'El asistente ha tardado demasiado en responder. Inténtalo de nuevo.';

  @override
  String get chatEventsUnavailable =>
      'Ahora mismo no se pueden consultar los eventos. Inténtalo dentro de un rato.';

  @override
  String get chatSessionMissing =>
      'Esta conversación ya no existe. Vuelve a enviar el mensaje para empezar una nueva.';

  @override
  String get chatInvalidMessage => 'El mensaje no es válido.';

  @override
  String get chatApiSessionExpired =>
      'La sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get chatRouteUnavailable =>
      'El servicio de chat no está disponible en el servidor (ruta no encontrada).';

  @override
  String get chatRateLimited =>
      'Has enviado demasiados mensajes. Espera un minuto e inténtalo de nuevo.';

  @override
  String chatHttpError(int status) {
    return 'Error inesperado del asistente (HTTP $status).';
  }

  @override
  String chatMessageTooLong(int maximum) {
    final intl.NumberFormat maximumNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maximumString = maximumNumberFormat.format(maximum);

    return 'El mensaje es demasiado largo (máximo $maximumString caracteres).';
  }

  @override
  String get recommendationsTimeout =>
      'Las recomendaciones están tardando demasiado. Inténtalo de nuevo.';

  @override
  String get recommendationsConnectionError =>
      'No se han podido cargar las recomendaciones. Comprueba la conexión.';

  @override
  String get recommendationsResponseError =>
      'El servidor ha devuelto una respuesta inesperada.';

  @override
  String get recommendationsSessionExpired =>
      'La sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get recommendationsUnavailable =>
      'No se han podido cargar las recomendaciones ahora mismo. Inténtalo dentro de un rato.';

  @override
  String get favoritesLoadError => 'No se han podido cargar los favoritos';

  @override
  String get favoritesResponseError =>
      'El servidor ha devuelto una respuesta inesperada';

  @override
  String get favoritesFormatError =>
      'La lista de favoritos no tiene el formato esperado';

  @override
  String get favoritesAddError => 'No se ha podido añadir a favoritos';

  @override
  String get favoritesEventMissing => 'Este evento ya no existe';

  @override
  String get favoritesApiRemoveError => 'No se ha podido quitar de favoritos';

  @override
  String get favoritesApiAlertsError =>
      'No se han podido actualizar las alertas';

  @override
  String get favoritesEventNotSaved =>
      'Este evento ya no está en tus favoritos';

  @override
  String get favoritesNetworkError =>
      'No se ha podido conectar con el servidor. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get favoritesSessionRequired =>
      'Inicia sesión para gestionar tus favoritos';

  @override
  String get favoritesControllerLoadError =>
      'No se han podido cargar los favoritos';

  @override
  String get profilePhotoSessionRequired =>
      'Inicia sesión para cambiar la foto de perfil';

  @override
  String get profilePhotoNetworkError =>
      'No se ha podido conectar con el servidor. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get profilePhotoLoadError =>
      'No se ha podido cargar la foto de perfil';

  @override
  String get profilePhotoInvalid =>
      'La imagen no es válida. Elige una foto JPG o PNG.';

  @override
  String get profilePhotoTooLarge =>
      'La imagen es demasiado grande. El tamaño máximo es de 2 MB.';

  @override
  String get profilePhotoUploadError => 'No se ha podido subir la foto';

  @override
  String get profilePhotoResponseError =>
      'La respuesta del servidor no tiene el formato esperado';

  @override
  String get publicSessionRequired =>
      'Inicia sesión para ver los perfiles de otros usuarios';

  @override
  String get publicApiLoadError => 'No se ha podido cargar el perfil';

  @override
  String get publicProfileFormatError =>
      'El perfil recibido no tiene el formato esperado.';

  @override
  String get publicFollowSessionRequired =>
      'Inicia sesión para seguir a otros usuarios';

  @override
  String get publicCannotFollowSelf => 'No puedes seguirte a ti mismo';

  @override
  String get publicApiFollowError =>
      'No se ha podido actualizar el seguimiento';

  @override
  String get followListSessionRequired => 'Inicia sesión para ver las listas';

  @override
  String get followListApiLoadError => 'No se han podido cargar las listas';

  @override
  String get followListFormatError => 'La lista no tiene el formato esperado.';

  @override
  String get publicOwnProfileLoadError => 'No se ha podido cargar tu perfil';

  @override
  String get publicApiUserMissing => 'Este usuario no existe';

  @override
  String get publicSignInRequired => 'Es necesario iniciar sesión';

  @override
  String get publicNetworkError =>
      'No se ha podido conectar con el servidor. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get publicModelFormatError =>
      'El perfil recibido no tiene el formato esperado.';

  @override
  String get achievementsSessionRequired => 'Inicia sesión para ver tus logros';

  @override
  String get achievementsNetworkError =>
      'No se ha podido conectar con el servidor. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get achievementsApiLoadError => 'No se han podido cargar los logros';

  @override
  String get achievementsResponseError =>
      'La respuesta del servidor no tiene el formato esperado';

  @override
  String get achievementsModelFormatError =>
      'El logro recibido no tiene el formato esperado.';

  @override
  String get activityNetworkError =>
      'No se ha podido conectar con el servidor. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get activityResponseError =>
      'La respuesta del servidor no tiene el formato esperado';

  @override
  String get activitySessionRequired => 'Inicia sesión para ver tu actividad';

  @override
  String get activityApiLoadError => 'No se ha podido cargar la actividad';

  @override
  String get attendedSessionRequired => 'Inicia sesión para ver tu historial';

  @override
  String get attendedApiLoadError => 'No se ha podido cargar el historial';

  @override
  String get passwordResetRateLimited =>
      'Demasiados intentos. Espera unos minutos e inténtalo de nuevo.';

  @override
  String get passwordResetUnavailable =>
      'La recuperación de contraseña no está disponible ahora mismo. Inténtalo más tarde.';

  @override
  String get passwordResetReviewEmail =>
      'Revisa el correo electrónico e inténtalo de nuevo.';

  @override
  String get passwordResetApiSendError =>
      'No se ha podido enviar el correo. Inténtalo de nuevo.';

  @override
  String get passwordResetInvalidCode =>
      'El código no es válido o ha caducado. Solicita uno nuevo.';

  @override
  String get passwordResetApiChangeError =>
      'No se ha podido cambiar la contraseña. Inténtalo de nuevo.';

  @override
  String get passwordResetNetworkError =>
      'No se ha podido conectar con el servidor. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get profilePhotoFormatInvalid =>
      'Formato no permitido. Elige una imagen JPG, PNG o WebP.';

  @override
  String get profilePhotoOriginalTooLarge =>
      'La imagen es demasiado grande. El tamaño máximo es de 5 MB.';

  @override
  String get eventUntitled => 'Sin título';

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
  String get socialSearchHint => 'Busca usuarios por nombre';

  @override
  String get socialSearchClear => 'Borrar la búsqueda';

  @override
  String get socialSearchIdleTitle => 'Encuentra a otros usuarios';

  @override
  String get socialSearchIdleBody =>
      'Escribe un nombre de usuario para ver su perfil y seguirlo.';

  @override
  String get socialSearchTooShort => 'Escribe al menos 2 caracteres';

  @override
  String get socialSearchNoResults => 'No se ha encontrado ningún usuario';

  @override
  String get socialSearchNoResultsBody =>
      'Prueba con otra parte del nombre de usuario.';

  @override
  String get socialSearchSignInTitle => 'Inicia sesión para buscar usuarios';

  @override
  String get socialSearchLoadMoreError =>
      'No se han podido cargar más resultados';

  @override
  String get socialSearchError => 'No se ha podido hacer la búsqueda';

  @override
  String get socialSearchSessionRequired =>
      'Inicia sesión para buscar usuarios';

  @override
  String get socialSearchApiError =>
      'No se ha podido hacer la búsqueda. Inténtalo de nuevo.';

  @override
  String get socialSearchFormatError =>
      'La respuesta de la búsqueda no tiene el formato esperado.';

  @override
  String get followListYou => 'Tú';

  @override
  String get publicFavoritesTitle => 'Favoritos';

  @override
  String get publicFavoritesEmpty => 'Todavía no tiene ningún favorito';

  @override
  String get publicFavoritesError => 'No se han podido cargar los favoritos';

  @override
  String get publicFavoritesApiLoadError =>
      'No se han podido cargar los favoritos';

  @override
  String get publicFavoritesFormatError =>
      'Los favoritos no tienen el formato esperado.';

  @override
  String get goingButtonInactive => 'Iré';

  @override
  String get goingButtonActive => 'Irás';

  @override
  String get goingLoginDialogTitle => '¿Irás?';

  @override
  String get goingLoginDialogBody =>
      'Inicia sesión para marcar «Iré» y tener tus planes en cualquier dispositivo.';

  @override
  String get goingLoginNotice => 'Inicia sesión para marcar «Iré».';

  @override
  String get goingUpdateError => 'No se ha podido actualizar «Iré»';

  @override
  String get goingSessionRequired => 'Debes iniciar sesión para marcar «Iré»';

  @override
  String get goingEventMissing => 'Evento sin identificador';

  @override
  String get profileGoingTab => 'Iré';

  @override
  String get goingListLoginNotice => 'Inicia sesión para ver tus planes.';

  @override
  String get goingListLoginTitle => 'Inicia sesión para ver tus planes';

  @override
  String get goingRemoved => 'Ya no irás';

  @override
  String get goingRemoveTooltip => 'Ya no iré';

  @override
  String get goingRestoreError => 'No se ha podido volver a marcar «Iré»';

  @override
  String get goingLoadError => 'No se han podido cargar tus planes';

  @override
  String get goingNetworkError =>
      'No se ha podido conectar con el servidor. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get goingEventNotFound => 'Este evento ya no existe';

  @override
  String get goingEventEnded => 'Este evento ya ha terminado o se ha archivado';

  @override
  String get goingEmptyTitle => 'Todavía no tienes ningún plan';

  @override
  String get goingEmptyBody =>
      'Toca «Iré» en la ficha de un evento y lo encontrarás aquí para tener tus planes a mano.';

  @override
  String get registerTermsRequired =>
      'Debes aceptar los términos de uso y la política de privacidad para crear la cuenta.';

  @override
  String get registerTermsPrefix => 'He leído y acepto los ';

  @override
  String get registerTermsOfUse => 'términos de uso';

  @override
  String get registerTermsAnd => ' y la ';

  @override
  String get registerPrivacyPolicy => 'política de privacidad';

  @override
  String get registerTermsSuffix => '.';

  @override
  String get registerTermsUnavailable =>
      'No se han podido cargar los términos de uso.';

  @override
  String get registerTermsOutdated =>
      'Los términos de uso se han actualizado. Revísalos y vuelve a aceptarlos para crear la cuenta.';

  @override
  String get registerTermsOpenError =>
      'No se han podido abrir los términos de uso.';

  @override
  String get registerTermsRetry => 'Volver a intentarlo';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get calendarLogin => 'Inicia sesión para ver tu calendario';

  @override
  String get calendarLoadError =>
      'No se ha podido cargar el calendario. Inténtalo de nuevo.';

  @override
  String get calendarEmptyMonth =>
      'Este mes no tienes eventos favoritos ni planes «Iré».';

  @override
  String get calendarEmptyDay => 'No tienes eventos para este día.';

  @override
  String get calendarEventSource => 'Favoritos e «Iré»';

  @override
  String calendarEventCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
      zero: 'Ningún evento',
    );
    return '$_temp0';
  }

  @override
  String get checkInButton => 'Hacer check-in';

  @override
  String get checkInLoading => 'Verificando asistencia…';

  @override
  String get checkInConfirmed => '¡Asistencia confirmada!';

  @override
  String achievementUnlockedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¡Has conseguido $count medallas!',
      one: '¡Has conseguido una medalla!',
    );
    return '$_temp0';
  }

  @override
  String get achievementUnlockedView => 'Ver logros';

  @override
  String get achievementUnlockedClose => 'Cerrar';

  @override
  String get checkInAlreadyConfirmed => 'Tu asistencia ya estaba confirmada.';

  @override
  String checkInTooFar(int meters) {
    return 'Estás demasiado lejos. Acércate a menos de $meters m del evento e inténtalo de nuevo.';
  }

  @override
  String checkInOutsideTimeWindow(int minutes) {
    return 'El check-in solo está disponible durante el evento, con $minutes minutos de margen antes y después.';
  }

  @override
  String get checkInLowAccuracy =>
      'La ubicación no es suficientemente precisa. Busca un lugar con mejor señal GPS e inténtalo de nuevo.';

  @override
  String get checkInNoLocation =>
      'Este evento no tiene ubicación y no se puede hacer check-in.';

  @override
  String get checkInInvalidRequest =>
      'Los datos del check-in no son válidos. Inténtalo de nuevo.';

  @override
  String get checkInSessionRequired =>
      'Inicia sesión para confirmar tu asistencia.';

  @override
  String get checkInNotFound =>
      'No se ha encontrado el evento. Vuelve a abrir su ficha.';

  @override
  String get checkInNetworkError =>
      'No se ha podido conectar para confirmar la asistencia. Inténtalo de nuevo.';

  @override
  String get checkInResponseError =>
      'No se ha podido interpretar la respuesta del check-in. Inténtalo de nuevo.';

  @override
  String get checkInError =>
      'No se ha podido confirmar la asistencia. Inténtalo de nuevo.';

  @override
  String get checkInLocationRequired =>
      'Necesitas la ubicación del dispositivo para hacer check-in. Permite el acceso a la ubicación en los ajustes del dispositivo e inténtalo de nuevo. Solo se enviará al servidor cuando confirmes la asistencia.';

  @override
  String get eventChatSessionRequired =>
      'Inicia sesión para entrar en el chat del evento.';

  @override
  String get eventChatNotMember =>
      'Solo quien ha marcado «Iré» o ha hecho check-in puede entrar en el chat.';

  @override
  String get eventChatNotFound => 'Este evento o mensaje ya no existe.';

  @override
  String get eventChatInvalidText =>
      'El mensaje debe tener entre 1 y 1.000 caracteres.';

  @override
  String get eventChatRateLimited =>
      'Has enviado demasiados mensajes seguidos. Espera un momento y vuelve a intentarlo.';

  @override
  String get eventChatNotOwner => 'Solo puedes borrar tus mensajes.';

  @override
  String get eventChatNetworkError =>
      'No se ha podido conectar con el chat. Comprueba la conexión y vuelve a intentarlo.';

  @override
  String get eventChatResponseError =>
      'No se ha podido leer la respuesta del chat. Vuelve a intentarlo.';

  @override
  String get eventChatError =>
      'Ha habido un error en el chat. Vuelve a intentarlo.';

  @override
  String get eventChatTitle => 'Chat del evento';

  @override
  String eventChatMembers(int count) {
    return 'Participantes: $count';
  }

  @override
  String get eventChatEmptyTitle => 'Todavía no hay mensajes';

  @override
  String get eventChatEmptyBody =>
      'Saluda y coordínate con el resto de asistentes antes del acto.';

  @override
  String get eventChatButton => 'Chat';

  @override
  String get eventChatLoginTitle => '¿Quieres entrar en el chat?';

  @override
  String get eventChatLoginBody =>
      'Inicia sesión para hablar con el resto de asistentes del evento.';

  @override
  String get eventChatMembersOnlyTitle => 'Chat solo para asistentes';

  @override
  String get eventChatMembersOnlyBody =>
      'Marca «Iré» para entrar en el chat y coordinarte con el resto de asistentes.';

  @override
  String get eventChatOk => 'De acuerdo';

  @override
  String get eventChatDeletedUser => 'Usuario eliminado';

  @override
  String get eventChatToday => 'Hoy';

  @override
  String get eventChatYesterday => 'Ayer';

  @override
  String get eventChatRetry => 'Volver a intentar';

  @override
  String eventChatSentAt(String time) {
    return 'Enviado a las $time';
  }

  @override
  String get eventChatInputHint => 'Escribe un mensaje…';

  @override
  String get eventChatSend => 'Enviar';

  @override
  String get eventChatSending => 'Enviando…';

  @override
  String get eventChatNotSent => 'No enviado · Reintentar';

  @override
  String get eventChatGifButton => 'Enviar un GIF';

  @override
  String get eventChatGifSearchHint => 'Buscar en KLIPY';

  @override
  String get eventChatGifError => 'No se han podido cargar los GIFs.';

  @override
  String get eventChatGifEmpty => 'No se ha encontrado ningún GIF.';

  @override
  String get eventChatGifAttribution => 'Con la tecnología de KLIPY';

  @override
  String get eventChatGifLabel => 'GIF';

  @override
  String get eventChatGifUnavailable => 'GIF no disponible';

  @override
  String eventChatCharacterCount(int current, int maximum) {
    return '$current/$maximum';
  }

  @override
  String get eventChatReconnecting =>
      'Se ha perdido la conexión. Reconectando…';

  @override
  String get eventChatSessionExpired =>
      'La sesión ha caducado. Vuelve a iniciar sesión para seguir chateando.';

  @override
  String get eventChatMessageRemoved => 'Mensaje retirado por el autor';

  @override
  String get eventChatDeleteAction => 'Borrar el mensaje';

  @override
  String get eventChatDeleteTitle => '¿Quieres borrar el mensaje?';

  @override
  String get eventChatDeleteBody =>
      'Todo el mundo verá «Mensaje retirado por el autor» en su lugar. No se puede deshacer.';

  @override
  String get eventChatDeleteConfirm => 'Borrar';

  @override
  String get eventChatCancel => 'Cancelar';

  @override
  String get eventChatMessageOptions => 'opciones del mensaje';

  @override
  String get pendingWarningTitle => 'Aviso del equipo de Caliu';

  @override
  String pendingWarningCounter(int position, int total) {
    return '$position de $total';
  }

  @override
  String pendingWarningSentOn(String date) {
    return 'Enviado el $date';
  }

  @override
  String get pendingWarningAccept => 'Entendido';

  @override
  String get loginIdentifier => 'Nombre de usuario o correo';

  @override
  String get authIdentifierRequired =>
      'El nombre de usuario o correo es obligatorio.';

  @override
  String get authIncorrectCredentials => 'Credenciales incorrectas';

  @override
  String get adminPanelTitle => 'Panel de administración';

  @override
  String get adminSectionSummary => 'Resumen';

  @override
  String get adminSectionUsers => 'Usuarios';

  @override
  String get adminSectionHistory => 'Historial';

  @override
  String get adminSignInTitle => 'Acceso de administración';

  @override
  String get adminSignInMessage =>
      'Inicia sesión con una cuenta de administrador para gestionar Caliu.';

  @override
  String get adminSignInAction => 'Iniciar sesión';

  @override
  String get adminForbiddenTitle => 'Acceso restringido';

  @override
  String get adminForbiddenMessage =>
      'Esta cuenta no tiene permisos de administrador.';

  @override
  String get adminSwitchAccount => 'Cambiar de cuenta';

  @override
  String get adminBack => 'Volver';

  @override
  String get adminSignOut => 'Cerrar sesión';

  @override
  String get adminAccessCheckError =>
      'No se ha podido comprobar el acceso. Vuelve a intentarlo.';

  @override
  String get adminRetry => 'Reintentar';

  @override
  String adminSignedInAs(String username) {
    return 'Sesión de $username';
  }

  @override
  String get adminUsersSearchHint => 'Busca por nombre de usuario o correo';

  @override
  String get adminUsersFilterAll => 'Todos';

  @override
  String get adminUsersFilterActive => 'Activos';

  @override
  String get adminUsersFilterBlocked => 'Bloqueados';

  @override
  String adminUsersTotal(int count) {
    return 'Resultados: $count';
  }

  @override
  String get adminUsersEmpty => 'Ningún usuario coincide con la búsqueda.';

  @override
  String get adminUsersLoadError => 'No se han podido cargar los usuarios.';

  @override
  String get adminLoadMore => 'Cargar más';

  @override
  String get adminUserStatusActive => 'Activo';

  @override
  String get adminUserStatusBlocked => 'Bloqueado';

  @override
  String get adminUserRoleAdmin => 'Administrador';

  @override
  String get adminUserUnnamed => 'Sin nombre de usuario';

  @override
  String adminUserBlockedReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get adminUserActions => 'Acciones';

  @override
  String get adminActionWarn => 'Enviar un aviso';

  @override
  String get adminActionBlock => 'Bloquear';

  @override
  String get adminActionUnblock => 'Desbloquear';

  @override
  String adminBlockTitle(String user) {
    return '¿Quieres bloquear a $user?';
  }

  @override
  String get adminBlockMessage =>
      'No podrá iniciar sesión y se cerrarán todas sus sesiones. Podrás desbloquearlo más adelante.';

  @override
  String adminUnblockTitle(String user) {
    return '¿Quieres desbloquear a $user?';
  }

  @override
  String get adminUnblockMessage => 'Podrá volver a iniciar sesión.';

  @override
  String adminWarnTitle(String user) {
    return 'Aviso para $user';
  }

  @override
  String get adminWarnMessage =>
      'El usuario lo verá la próxima vez que abra la app.';

  @override
  String get adminReasonLabel => 'Motivo';

  @override
  String get adminWarningTextLabel => 'Texto del aviso';

  @override
  String get adminFieldRequired => 'Este campo es obligatorio.';

  @override
  String get adminCancel => 'Cancelar';

  @override
  String get adminSend => 'Enviar';

  @override
  String adminBlockedDone(String user) {
    return 'Se ha bloqueado a $user.';
  }

  @override
  String adminUnblockedDone(String user) {
    return 'Se ha desbloqueado a $user.';
  }

  @override
  String adminWarningSent(String user) {
    return 'Se ha enviado el aviso a $user.';
  }

  @override
  String get adminActionError =>
      'No se ha podido completar la acción. Vuelve a intentarlo.';

  @override
  String get adminAlreadyBlocked => 'Este usuario ya estaba bloqueado.';

  @override
  String get adminNotBlocked => 'Este usuario ya no estaba bloqueado.';

  @override
  String get adminCannotBlockAdmin =>
      'No se puede bloquear a un administrador.';

  @override
  String get adminUserNotFound => 'Este usuario ya no existe.';

  @override
  String get adminHistoryFilterAll => 'Todas';

  @override
  String get adminHistoryFilterBlock => 'Bloqueos';

  @override
  String get adminHistoryFilterUnblock => 'Desbloqueos';

  @override
  String get adminHistoryFilterWarning => 'Avisos';

  @override
  String adminHistoryBlock(String admin, String user) {
    return '$admin ha bloqueado a $user';
  }

  @override
  String adminHistoryUnblock(String admin, String user) {
    return '$admin ha desbloqueado a $user';
  }

  @override
  String adminHistoryWarning(String admin, String user) {
    return '$admin ha enviado un aviso a $user';
  }

  @override
  String get adminHistoryDeletedUser => 'una cuenta eliminada';

  @override
  String adminHistoryDate(String date, String time) {
    return '$date a las $time';
  }

  @override
  String get adminHistoryEmpty => 'No hay ninguna acción de moderación.';

  @override
  String get adminHistoryLoadError => 'No se ha podido cargar el historial.';

  @override
  String get adminActionHistory => 'Historial de moderación';

  @override
  String adminUserHistoryTitle(String user) {
    return 'Historial de $user';
  }

  @override
  String get adminSummaryTitle => 'Estado del sistema';

  @override
  String get adminSummaryRefresh => 'Actualizar';

  @override
  String get adminSummaryLoadError =>
      'No se han podido cargar los datos del sistema.';

  @override
  String adminSummaryGeneratedAt(String time) {
    return 'Datos de las $time';
  }

  @override
  String get adminStatUsers => 'Usuarios registrados';

  @override
  String adminStatUsersDetail(String admins, String blocked) {
    return '$admins administradores · $blocked bloqueados';
  }

  @override
  String get adminStatEvents => 'Eventos en el catálogo';

  @override
  String adminStatEventsDetail(String archived) {
    return '$archived archivados';
  }

  @override
  String get adminSyncTitle => 'Última sincronización de la Agenda Cultural';

  @override
  String get adminSyncNever => 'Todavía no se ha hecho ninguna sincronización.';

  @override
  String get adminSyncSuccess => 'Correcta';

  @override
  String get adminSyncRetryScheduled => 'Pendiente de reintento';

  @override
  String get adminSyncFailed => 'Ha fallado';

  @override
  String get adminSyncUnknown => 'Estado desconocido';

  @override
  String adminSyncNextRetry(String date) {
    return 'Próximo intento: $date';
  }

  @override
  String adminSyncCounts(
    String read,
    String inserted,
    String updated,
    String errors,
  ) {
    return '$read leídos · $inserted nuevos · $updated actualizados · $errors errores';
  }

  @override
  String get homeSearchHint => 'Busca eventos, lugares';

  @override
  String get homeOpenProfile => 'Abrir el perfil';

  @override
  String get homeClearSearch => 'Borrar la búsqueda';

  @override
  String get eventFinished => 'Finalizado';

  @override
  String get eventFinishedNotice => 'Este evento ya ha terminado.';

  @override
  String get googleUsernameTitle => 'Elige tu nombre de usuario';

  @override
  String get googleUsernameIntro =>
      'Es la primera vez que entras con Google. Elige el nombre con el que te verán los demás usuarios y acepta los términos.';

  @override
  String get googleUsernameSubmit => 'Crear la cuenta';

  @override
  String get googleLinkTitle => 'Ya tienes una cuenta con este correo';

  @override
  String get googleLinkBody =>
      'Escribe la contraseña de tu cuenta de Caliu para vincularla con Google. Después podrás entrar de las dos maneras.';

  @override
  String get googleLinkSubmit => 'Vincular';

  @override
  String get googleSignInFailed =>
      'No se ha podido iniciar sesión con Google. Vuelve a intentarlo.';

  @override
  String get googleTokenRejected =>
      'No se ha podido confirmar la cuenta de Google. Vuelve a intentarlo.';

  @override
  String get googleUnavailable =>
      'El acceso con Google no está disponible ahora mismo.';

  @override
  String get googleLinkWrongPassword => 'La contraseña no es correcta.';

  @override
  String get googleRegistrationRequired =>
      'Elige un nombre de usuario para crear la cuenta.';

  @override
  String get authAccountBlocked =>
      'Tu cuenta está bloqueada. Si crees que es un error, ponte en contacto con el equipo de Caliu.';

  @override
  String get googleContinue => 'Continuar con Google';

  @override
  String get loginOr => 'o';

  @override
  String get mobilityTitle => 'CÓMO LLEGAR';

  @override
  String get mobilityShow => 'Ver movilidad';

  @override
  String get mobilityScreenTitle => 'Movilidad sostenible';

  @override
  String get mobilityRoute => 'Ruta';

  @override
  String get mobilitySource => 'Datos de movilidad de WayGo';

  @override
  String get mobilityOutOfArea =>
      'Las opciones de movilidad sostenible (Bicing, AMBici y puntos de recarga) de momento solo están disponibles para los eventos de Barcelona.';

  @override
  String get mobilityBikeStation => 'Estación de bici';

  @override
  String get mobilityChargingPoint => 'Punto de recarga';

  @override
  String mobilityBikeStationsWithin(int count, int meters) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estaciones de bici a menos de $meters m',
      one: '1 estación de bici a menos de $meters m',
    );
    return '$_temp0';
  }

  @override
  String mobilityFreeSlots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anclajes libres',
      one: '1 anclaje libre',
      zero: 'Ningún anclaje libre',
    );
    return '$_temp0';
  }

  @override
  String mobilityChargingPointsWithin(int count, int meters) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puntos de recarga a menos de $meters m',
      one: '1 punto de recarga a menos de $meters m',
    );
    return '$_temp0';
  }

  @override
  String mobilityNearbyPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puntos de movilidad sostenible en la zona',
      one: '1 punto de movilidad sostenible en la zona',
    );
    return '$_temp0';
  }

  @override
  String mobilityDistance(int meters) {
    return 'a $meters m';
  }

  @override
  String mobilityBikeDetails(int electric, int mechanical, int slots) {
    return '$electric eléctricas · $mechanical mecánicas · $slots anclajes';
  }

  @override
  String mobilityChargerDetails(int available, int total) {
    return '$available de $total conectores libres';
  }

  @override
  String get googleSignInCancelled =>
      'Has cancelado el acceso con Google. Puedes volver a intentarlo cuando quieras.';

  @override
  String get favoritesSelect => 'Seleccionar';

  @override
  String favoritesSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
      zero: 'Ninguno seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get favoritesSelectAll => 'Seleccionar todo';

  @override
  String get favoritesCancelSelection => 'Cancelar la selección';

  @override
  String get favoritesShareSelected => 'Compartir';

  @override
  String favoritesSelectionLimit(int max) {
    return 'Puedes compartir hasta $max eventos en un enlace.';
  }

  @override
  String get shareLinkCreating => 'Creando el enlace…';

  @override
  String shareLinkText(int count, String url) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mira estos $count eventos en Caliu: $url',
      one: 'Mira este evento en Caliu: $url',
    );
    return '$_temp0';
  }

  @override
  String shareLinkDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos ya no existen y no se han incluido en el enlace.',
      one: '1 evento ya no existe y no se ha incluido en el enlace.',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkLoginTitle => 'Comparte tus planes';

  @override
  String get shareLinkLoginBody =>
      'Inicia sesión para crear un enlace con los eventos que elijas.';

  @override
  String get shareLinkSessionExpired =>
      'La sesión ha caducado. Vuelve a iniciar sesión para compartir.';

  @override
  String get shareLinkInvalidEvents =>
      'No se ha podido crear el enlace con esta selección. Revísala e inténtalo de nuevo.';

  @override
  String get shareLinkEventsNotFound => 'Los eventos elegidos ya no existen.';

  @override
  String get shareLinkRateLimited =>
      'Has creado demasiados enlaces en poco tiempo. Espera un minuto e inténtalo de nuevo.';

  @override
  String get shareLinkUnavailable =>
      'Ahora mismo no se puede crear el enlace. Inténtalo de nuevo.';

  @override
  String get shareLinkNetworkError =>
      'No se ha podido conectar para crear el enlace. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get shareLinkError =>
      'No se ha podido crear el enlace. Inténtalo de nuevo.';

  @override
  String get sharedPlanTitle => 'Plan compartido';

  @override
  String sharedPlanCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
    );
    return '$_temp0';
  }

  @override
  String sharedPlanMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos ya no existen.',
      one: '1 evento ya no existe.',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanNotFound => 'Este enlace no existe';

  @override
  String get sharedPlanNotFoundBody =>
      'Comprueba que el enlace esté completo o pide uno nuevo.';

  @override
  String get sharedPlanEmpty => 'Este plan ya no está disponible';

  @override
  String get sharedPlanError =>
      'No se ha podido cargar el plan. Comprueba la conexión y vuelve a intentarlo.';

  @override
  String get achievementFirstEventTitle => 'Primeros pasos';

  @override
  String achievementFirstEventDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Asiste a $target actos culturales.',
      one: 'Asiste a tu primer acto cultural.',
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
      other: 'Asiste a $target actos culturales.',
      one: 'Asiste a $target acto cultural.',
    );
    return '$_temp0';
  }

  @override
  String get achievementMuseumsTitle => 'Amante de los museos';

  @override
  String achievementMuseumsDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Asiste a $target exposiciones.',
      one: 'Asiste a $target exposición.',
    );
    return '$_temp0';
  }

  @override
  String get achievementFairsTitle => 'Feria tras feria';

  @override
  String achievementFairsDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Asiste a $target ferias.',
      one: 'Asiste a $target feria.',
    );
    return '$_temp0';
  }

  @override
  String get achievementCollectorTitle => 'Coleccionista';

  @override
  String achievementCollectorDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Guarda $target eventos en Favoritos.',
      one: 'Guarda $target evento en Favoritos.',
    );
    return '$_temp0';
  }

  @override
  String get achievementSocialTitle => 'Alma social';

  @override
  String achievementSocialDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Sigue a $target personas de la comunidad.',
      one: 'Sigue a $target persona de la comunidad.',
    );
    return '$_temp0';
  }

  @override
  String get eventLabelMusic => 'Música';

  @override
  String get eventLabelTheater => 'Teatro';

  @override
  String get eventLabelGastronomy => 'Gastronomía';

  @override
  String get eventLabelArts => 'Artes';

  @override
  String get eventLabelSports => 'Deportes';

  @override
  String get eventLabelFoodAndDrink => 'Comida y bebida';

  @override
  String get eventLabelNightlife => 'Noche';

  @override
  String get eventLabelWorkshops => 'Talleres';

  @override
  String get eventLabelComedy => 'Comedia';

  @override
  String get eventLabelOutdoors => 'Al aire libre';

  @override
  String get eventLabelKids => 'Infantil';

  @override
  String get eventLabelConcerts => 'Conciertos';

  @override
  String get eventLabelExhibitions => 'Exposiciones';

  @override
  String get eventLabelChristmas => 'Navidad';

  @override
  String get eventLabelCommemorations => 'Conmemoraciones';

  @override
  String get eventLabelToursAndVisits => 'Rutas y visitas';

  @override
  String get eventLabelDance => 'Danza';

  @override
  String get eventLabelFestivals => 'Festivales y muestras';

  @override
  String get eventLabelTalks => 'Conferencias';

  @override
  String get eventLabelFairsAndMarkets => 'Ferias y mercados';

  @override
  String get eventLabelCircus => 'Circo';

  @override
  String get eventLabelGaudiYear => 'Año Gaudí';

  @override
  String get eventLabelFestivities => 'Fiestas';

  @override
  String get eventLabelSeries => 'Ciclos';

  @override
  String get eventLabelOpera => 'Ópera';

  @override
  String get eventLabelCourses => 'Cursos';

  @override
  String get eventLabelDigitalCulture => 'Cultura digital';

  @override
  String get eventLabelMagic => 'Magia';

  @override
  String get eventLabelGiants => 'Gigantes';

  @override
  String get eventLabelSardanas => 'Sardanas';

  @override
  String get eventLabelVirtualActivities => 'Actividades virtuales';

  @override
  String get eventLabelClassicalMusic => 'Música clásica';

  @override
  String get eventLabelJazz => 'Jazz';

  @override
  String get eventLabelCinema => 'Cine';

  @override
  String get eventLabelPopularFestivals => 'Fiestas populares';

  @override
  String get eventLabelFamily => 'Familia';

  @override
  String get eventLabelFolkCulture => 'Cultura popular';

  @override
  String get eventLabelLiterature => 'Literatura';

  @override
  String get eventLabelFairs => 'Ferias';

  @override
  String get eventLabelShows => 'Espectáculos';

  @override
  String get eventLabelOutreach => 'Divulgación';

  @override
  String get helpGuidesTitle => 'Guías de uso';

  @override
  String get helpGuideSearchTitle => 'Encontrar eventos';

  @override
  String get helpGuideSearchSubtitle => 'Búsqueda, filtros y mapa';

  @override
  String get helpGuideSearchStep1Title => 'Busca por palabras';

  @override
  String get helpGuideSearchStep1Body =>
      'En Inicio, escribe en el campo «Busca eventos, lugares» el nombre de un acto, un lugar o un artista.';

  @override
  String get helpGuideSearchStep2Title => 'Abre los filtros';

  @override
  String get helpGuideSearchStep2Body =>
      'Toca «Filtrar» para elegir categorías, precio, fecha y hora, comarca o municipio y un radio de distancia.';

  @override
  String get helpGuideSearchStep3Title => 'Aplica los filtros';

  @override
  String get helpGuideSearchStep3Body =>
      'Toca «Aplicar filtros» para ver los resultados. Con «Restablecer todo» los quitas todos a la vez.';

  @override
  String get helpGuideSearchStep4Title => 'Explora el mapa';

  @override
  String get helpGuideSearchStep4Body =>
      'En la pestaña «Mapa», toca un grupo de marcadores para acercarte y «Centrar en mi ubicación» para volver a donde estás.';

  @override
  String get helpGuideSearchStep5Title => 'Abre la ficha';

  @override
  String get helpGuideSearchStep5Body =>
      'Toca un marcador o un resultado para ver la vista previa y, después, la ficha completa del evento.';

  @override
  String get helpGuideFavoritesTitle => 'Favoritos y enlaces compartidos';

  @override
  String get helpGuideFavoritesSubtitle =>
      'Guarda eventos y compártelos con un enlace';

  @override
  String get helpGuideFavoritesStep1Title => 'Guarda un evento';

  @override
  String get helpGuideFavoritesStep1Body =>
      'Toca el corazón de una tarjeta o de la ficha. Si lo vuelves a tocar, lo quitas de favoritos.';

  @override
  String get helpGuideFavoritesStep2Title => 'Consulta tus favoritos';

  @override
  String get helpGuideFavoritesStep2Body =>
      'Ve a Perfil, pestaña «Guardados». Desliza un evento hacia un lado para quitarlo.';

  @override
  String get helpGuideFavoritesStep3Title => 'Elige varios';

  @override
  String helpGuideFavoritesStep3Body(int max) {
    return 'En «Guardados», toca «Seleccionar» o mantén pulsado un evento, y marca hasta $max.';
  }

  @override
  String get helpGuideFavoritesStep4Title => 'Comparte el enlace';

  @override
  String get helpGuideFavoritesStep4Body =>
      'Toca «Compartir» para crear un enlace y envíalo por la app que quieras.';

  @override
  String get helpGuideFavoritesStep5Title => 'Abre un plan compartido';

  @override
  String get helpGuideFavoritesStep5Body =>
      'Quien abra el enlace verá el «Plan compartido» con los eventos que has elegido.';

  @override
  String get helpGuideGoingTitle => '«Iré» y check-in';

  @override
  String get helpGuideGoingSubtitle =>
      'Planifica tus planes y confirma que has ido';

  @override
  String get helpGuideGoingStep1Title => 'Marca «Iré»';

  @override
  String get helpGuideGoingStep1Body =>
      'En la ficha del evento, toca «Iré». El botón pasa a decir «Irás».';

  @override
  String get helpGuideGoingStep2Title => 'Revisa tus planes';

  @override
  String get helpGuideGoingStep2Body =>
      'Los encontrarás en Perfil, pestaña «Iré», y en el «Calendario» de la pestaña «Cuenta».';

  @override
  String get helpGuideGoingStep3Title => 'Haz check-in';

  @override
  String helpGuideGoingStep3Body(int meters, int minutes) {
    return 'Cuando estés allí, toca «Hacer check-in» en la ficha. Tienes que estar a menos de $meters m, desde $minutes minutos antes del inicio hasta $minutes minutos después del final.';
  }

  @override
  String get helpGuideGoingStep4Title => 'Consulta el historial';

  @override
  String get helpGuideGoingStep4Body =>
      'Los eventos en los que has hecho check-in quedan en Perfil, pestaña «Historial», cuando terminan.';

  @override
  String get helpGuideEventChatTitle => 'Chat del evento';

  @override
  String get helpGuideEventChatSubtitle => 'Habla con el resto de asistentes';

  @override
  String get helpGuideEventChatStep1Title => 'Quién puede entrar';

  @override
  String get helpGuideEventChatStep1Body =>
      'Quien ha marcado «Iré» o ha hecho check-in. Se abre con el botón «Chat» de la ficha.';

  @override
  String get helpGuideEventChatStep2Title => 'Mensajes';

  @override
  String get helpGuideEventChatStep2Body =>
      'Escribe en «Escribe un mensaje…» y toca «Enviar». Si un mensaje no sale, toca «No enviado · Reintentar».';

  @override
  String get helpGuideEventChatStep3Title => 'Borrar un mensaje';

  @override
  String get helpGuideEventChatStep3Body =>
      'Mantén pulsado un mensaje tuyo y elige «Borrar el mensaje». El resto verá «Mensaje retirado por el autor».';

  @override
  String get helpGuideEventChatStep4Title => 'Avisos de mensajes';

  @override
  String get helpGuideEventChatStep4Body =>
      'Con «Mensajes del chat» activado en las notificaciones del Perfil, te avisamos de los mensajes nuevos. Si tocas el aviso, se abre el chat.';

  @override
  String get helpGuideAssistantTitle => 'Asistente de planes';

  @override
  String get helpGuideAssistantSubtitle => 'Pide planes al chatbot de Caliu';

  @override
  String get helpGuideAssistantStep1Title => 'Preguntas';

  @override
  String get helpGuideAssistantStep1Body =>
      'En la pestaña «Chat», pregunta qué hacer, dónde y cuándo con tus palabras, por ejemplo «Conciertos gratis esta semana».';

  @override
  String get helpGuideAssistantStep2Title => 'Filtros entendidos';

  @override
  String get helpGuideAssistantStep2Body =>
      'Bajo la respuesta, «He entendido:» muestra la fecha, el precio o el público que el asistente ha sacado de la pregunta.';

  @override
  String get helpGuideAssistantStep3Title => 'Itinerarios';

  @override
  String get helpGuideAssistantStep3Body =>
      'Si pides un plan con varias paradas, el asistente propone un «Itinerario». Toca «Ver la ruta en Google Maps» para seguirlo.';

  @override
  String get helpGuideAssistantStep4Title => 'Conversaciones';

  @override
  String get helpGuideAssistantStep4Body =>
      'Con «Nueva conversación» empiezas otra. Las anteriores están en el «Historial de conversaciones».';

  @override
  String get helpGuideAchievementsTitle => 'Logros';

  @override
  String get helpGuideAchievementsSubtitle => 'Medallas por ir a eventos';

  @override
  String get helpGuideAchievementsStep1Title => 'Medallas';

  @override
  String get helpGuideAchievementsStep1Body =>
      'Las encontrarás en «Logros», en la pestaña «Cuenta» del Perfil: en color las conseguidas y en gris las que aún no.';

  @override
  String get helpGuideAchievementsStep2Title => 'Progreso';

  @override
  String get helpGuideAchievementsStep2Body =>
      'Toca una medalla para ver qué pide y cuánto te falta para conseguirla.';

  @override
  String get helpGuideAchievementsStep3Title => 'Cómo se ganan';

  @override
  String get helpGuideAchievementsStep3Body =>
      'Solo cuentan las asistencias confirmadas: cada «Hacer check-in» suma al progreso de las medallas.';

  @override
  String get helpGuideAchievementsStep4Title => 'Medalla nueva';

  @override
  String get helpGuideAchievementsStep4Body =>
      'Cuando un check-in desbloquea una, aparece un aviso con «Ver logros».';

  @override
  String get helpTitle => 'Ayuda';

  @override
  String get helpEntrySubtitle => 'Guías y preguntas';

  @override
  String get helpFaqsTitle => 'Preguntas frecuentes';

  @override
  String get helpFaqSearchHint => 'Busca preguntas';

  @override
  String get helpFaqEmpty => 'No se ha encontrado ninguna pregunta';

  @override
  String get helpFaqCategoryAll => 'Todas';

  @override
  String get helpFaqCategoryEvents => 'Eventos';

  @override
  String get helpFaqCategoryAgenda => 'Agenda y asistencia';

  @override
  String get helpFaqCategoryCommunity => 'Comunidad';

  @override
  String get helpFaqCategoryAchievements => 'Check-in y logros';

  @override
  String get helpFaqCategoryAccount => 'Cuenta y privacidad';

  @override
  String get helpFaqCategoryTechnical => 'Problemas técnicos';

  @override
  String get helpFaqFindQuestion => '¿Cómo encuentro planes que me interesen?';

  @override
  String get helpFaqFindAnswer =>
      'En Inicio puedes buscar por palabra y filtrar por fecha, lugar o categoría, y en «Para ti» tienes recomendaciones según tus gustos. En Mapa ves los eventos que tienes cerca.';

  @override
  String get helpFaqMobilityQuestion => '¿Por qué no me aparece «Cómo llegar»?';

  @override
  String helpFaqMobilityAnswer(String area) {
    return 'Las opciones de movilidad sostenible (Bicing, AMBici y puntos de recarga) las da el servicio WayGo y de momento solo están disponibles para los eventos de $area. También hace falta que el evento tenga la ubicación exacta.';
  }

  @override
  String get helpFaqFinishedQuestion => '¿Qué significa «Finalizado»?';

  @override
  String get helpFaqFinishedAnswer =>
      'El evento ya ha terminado. Lo puedes seguir consultando, pero ya no puedes hacer check-in.';

  @override
  String get helpFaqDataQuestion => '¿De dónde salen los eventos?';

  @override
  String get helpFaqDataAnswer =>
      'De la Agenda Cultural de los datos abiertos de la Generalitat de Catalunya. Caliu la actualiza cada día; si un dato no es correcto, consulta la web oficial del evento.';

  @override
  String get helpFaqSaveQuestion => '¿Cómo guardo un evento?';

  @override
  String get helpFaqSaveAnswer =>
      'En la ficha del evento, toca «Guardar». Lo encontrarás en Perfil › Guardados.';

  @override
  String get helpFaqGoingQuestion => '¿Qué significa «Iré»?';

  @override
  String get helpFaqGoingAnswer =>
      'Que piensas ir. El evento aparece en Perfil › Iré, puedes entrar en su chat y recibes los recordatorios antes de que empiece.';

  @override
  String get helpFaqRemindersQuestion => '¿Cuándo recibiré los recordatorios?';

  @override
  String helpFaqRemindersAnswer(
    int dayBeforeHour,
    int minutes,
    int allDayHour,
  ) {
    return 'Si has marcado «Iré», recibes un aviso el día antes a las $dayBeforeHour:00 y otro $minutes minutos antes de empezar. Si el evento no tiene hora, el segundo aviso llega a las $allDayHour:00 del mismo día.';
  }

  @override
  String get helpFaqCalendarQuestion => '¿Cómo añado un evento al calendario?';

  @override
  String get helpFaqCalendarAnswer =>
      'En la ficha, toca «Añadir al calendario» para llevarlo al calendario del móvil. En Perfil › Cuenta › Calendario tienes también el calendario de Caliu con tus planes.';

  @override
  String get helpFaqShareQuestion => '¿Cómo comparto planes con alguien?';

  @override
  String get helpFaqShareAnswer =>
      'Un solo evento: botón de compartir de la ficha. Varios: en Perfil › Guardados, toca «Seleccionar», márcalos y toca «Compartir». Quien abra el enlace los verá aunque no tenga Caliu.';

  @override
  String get helpFaqChatQuestion =>
      '¿Quién puede escribir en el chat de un evento?';

  @override
  String get helpFaqChatAnswer =>
      'Las personas que han marcado «Iré» o que han hecho check-in. Puedes eliminar tus mensajes manteniéndolos pulsados.';

  @override
  String get helpFaqFollowQuestion => '¿Cómo sigo a otras personas?';

  @override
  String get helpFaqFollowAnswer =>
      'En Perfil › Social, busca su nombre de usuario, abre el perfil y toca «Seguir».';

  @override
  String get helpFaqAssistantQuestion =>
      '¿Qué es el asistente de la pestaña Chat?';

  @override
  String get helpFaqAssistantAnswer =>
      'Es un asistente con inteligencia artificial que te propone eventos de Caliu. Pídele lo que quieras, por ejemplo «un plan para el sábado por la tarde cerca de Girona».';

  @override
  String get helpFaqCheckInQuestion => '¿Por qué no puedo hacer check-in?';

  @override
  String helpFaqCheckInAnswer(int meters, int minutes) {
    return 'El check-in comprueba que estás en el evento. Tienes que estar a menos de $meters m del lugar, desde $minutes minutos antes de que empiece hasta $minutes minutos después de que acabe, y con la ubicación activada y suficientemente precisa. Si estás dentro de un edificio, pruébalo cerca de una ventana o en la entrada.';
  }

  @override
  String get helpFaqAchievementsQuestion => '¿Cómo consigo logros?';

  @override
  String get helpFaqAchievementsAnswer =>
      'Haciendo check-in en los eventos, guardándolos en favoritos y siguiendo a otras personas. En Perfil › Cuenta › Logros ves el progreso de cada uno.';

  @override
  String get helpFaqLanguageQuestion => '¿Cómo cambio el idioma?';

  @override
  String get helpFaqLanguageAnswer =>
      'En Perfil › Cuenta › Idioma. Puedes elegir catalán, castellano, inglés o el idioma del dispositivo.';

  @override
  String get helpFaqPasswordQuestion => 'He olvidado mi contraseña';

  @override
  String get helpFaqPasswordAnswer =>
      'En la pantalla de inicio de sesión, toca «He olvidado mi contraseña». Recibirás un correo con un código que tienes que pegar en la app antes de 30 minutos para poner una nueva. No lo compartas con nadie.';

  @override
  String get helpFaqNotificationsQuestion =>
      '¿Cómo elijo qué notificaciones recibo?';

  @override
  String get helpFaqNotificationsAnswer =>
      'Con la sesión iniciada, en Perfil › Cuenta › Notificaciones puedes activar o desactivar cada tipo de aviso.';

  @override
  String get helpFaqDeleteQuestion => '¿Cómo elimino mi cuenta?';

  @override
  String get helpFaqDeleteAnswer =>
      'En Perfil › Cuenta, al final de la tarjeta de la cuenta, toca «Eliminar la cuenta». Se borran el perfil y tus datos, y no se puede deshacer.';

  @override
  String get helpFaqLocationQuestion => 'La app no encuentra mi ubicación';

  @override
  String get helpFaqLocationAnswer =>
      'Comprueba que la ubicación del móvil está activada y que Caliu tiene permiso (también en Perfil › Cuenta › Usar mi ubicación). Desde el navegador, da permiso de ubicación a la página en la configuración del navegador y vuelve a cargarla.';

  @override
  String get helpFaqPushQuestion => 'No me llegan las notificaciones';

  @override
  String get helpFaqPushAnswer =>
      'De momento las notificaciones solo llegan a la app de Android, no a la versión web ni al iPhone. Comprueba que has aceptado el permiso de notificaciones y que no las tienes desactivadas en Perfil › Cuenta › Notificaciones.';

  @override
  String get helpFaqSlowQuestion => 'La app tarda en cargar';

  @override
  String get helpFaqSlowAnswer =>
      'Cuando hace rato que nadie la usa, el servidor de Caliu se duerme y la primera carga puede tardar hasta un minuto. Espera unos segundos y vuelve a probar.';

  @override
  String get helpGlossaryTitle => 'Glosario';

  @override
  String get helpGlossarySearchHint => 'Busca términos';

  @override
  String get helpGlossaryEmpty => 'No se ha encontrado ningún término';

  @override
  String get helpTermGoingName => 'Iré';

  @override
  String get helpTermGoingDefinition =>
      'Botón para decir que piensas ir a un evento. Activa los recordatorios y te da acceso a su chat.';

  @override
  String get helpTermCheckInName => 'Check-in';

  @override
  String helpTermCheckInDefinition(int meters) {
    return 'Confirmación de que estás en el evento, hecha con tu ubicación: hay que estar a menos de $meters m del lugar.';
  }

  @override
  String get helpTermAchievementName => 'Logro';

  @override
  String get helpTermAchievementDefinition =>
      'Insignia que ganas al llegar a un objetivo, como ir a varios eventos o seguir a otras personas.';

  @override
  String get helpTermSavedName => 'Guardados';

  @override
  String get helpTermSavedDefinition =>
      'Tu lista de eventos guardados, en Perfil. Desde aquí puedes compartir varios a la vez.';

  @override
  String get helpTermSharedLinkName => 'Enlace compartido';

  @override
  String get helpTermSharedLinkDefinition =>
      'Dirección con uno o varios eventos que puedes enviar a cualquier persona, tenga Caliu o no.';

  @override
  String get helpTermEventChatName => 'Chat del evento';

  @override
  String get helpTermEventChatDefinition =>
      'Conversación entre las personas que irán o que han hecho check-in.';

  @override
  String get helpTermAssistantName => 'Asistente de planes';

  @override
  String get helpTermAssistantDefinition =>
      'Chat con inteligencia artificial, en la pestaña Chat, que te propone eventos a partir de lo que le pides.';

  @override
  String get helpTermForYouName => 'Para ti';

  @override
  String get helpTermForYouDefinition =>
      'Recomendaciones de eventos según tus gustos y tu actividad.';

  @override
  String get helpTermReminderName => 'Recordatorio';

  @override
  String helpTermReminderDefinition(int minutes) {
    return 'Notificación que recibes el día antes y $minutes minutos antes de un evento marcado con «Iré».';
  }

  @override
  String get helpTermCalendarName => 'Calendario';

  @override
  String get helpTermCalendarDefinition =>
      'Vista por días de tus planes dentro de Caliu, en Perfil › Cuenta › Calendario.';

  @override
  String get helpTermFollowName => 'Seguir';

  @override
  String get helpTermFollowDefinition =>
      'Añadir a alguien a las personas que sigues para encontrarlo fácilmente y ver qué eventos tenéis en común.';

  @override
  String get helpTermGettingThereName => 'Cómo llegar';

  @override
  String helpTermGettingThereDefinition(String area) {
    return 'Sección de la ficha con las estaciones de bici y los puntos de recarga cercanos. De momento, solo para los eventos de $area.';
  }

  @override
  String get helpTermFinishedName => 'Finalizado';

  @override
  String get helpTermFinishedDefinition =>
      'Etiqueta de los eventos que ya han terminado.';

  @override
  String get helpTermAgendaName => 'Agenda Cultural';

  @override
  String get helpTermAgendaDefinition =>
      'Catálogo de datos abiertos de la Generalitat de Catalunya del que salen los eventos de Caliu. Se actualiza cada día.';

  @override
  String get helpTermMapName => 'Mapa';

  @override
  String get helpTermMapDefinition =>
      'Pestaña con los eventos situados alrededor de tu ubicación.';

  @override
  String get helpTermFiltersName => 'Filtros';

  @override
  String get helpTermFiltersDefinition =>
      'Opciones para acotar la búsqueda por fecha, categoría o municipio.';

  @override
  String get helpTermHistoryName => 'Historial';

  @override
  String get helpTermHistoryDefinition =>
      'Pestaña del perfil con los eventos en los que has hecho check-in.';

  @override
  String get helpTutorialTitle => 'Tutorial rápido';

  @override
  String helpTutorialStepCounter(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get helpTutorialTips => 'Consejos';

  @override
  String get helpTutorialPrevious => 'Anterior';

  @override
  String get helpTutorialNext => 'Siguiente';

  @override
  String get helpTutorialFinish => 'Terminar';

  @override
  String get helpTutorialDoneTitle => 'Tutorial completado';

  @override
  String get helpTutorialDoneBody =>
      'Ya sabes lo más importante de Caliu. Si tienes dudas, consulta las guías y las preguntas frecuentes.';

  @override
  String get helpTutorialRestart => 'Volver a verlo';

  @override
  String get helpTutorialWelcomeTitle => 'Bienvenido a Caliu';

  @override
  String get helpTutorialWelcomeBody =>
      'Caliu te ayuda a encontrar planes culturales por toda Cataluña, guardarlos y compartirlos.';

  @override
  String get helpTutorialWelcomeTip1 =>
      'Puedes usar la app en catalán, castellano o inglés.';

  @override
  String get helpTutorialWelcomeTip2 =>
      'Con una cuenta, tus planes se guardan en la nube.';

  @override
  String get helpTutorialWelcomeTip3 =>
      'Puedes volver a este tutorial desde Perfil › Ayuda.';

  @override
  String get helpTutorialDiscoverTitle => 'Descubre planes';

  @override
  String get helpTutorialDiscoverBody =>
      'En Inicio buscas y filtras eventos, y en Mapa ves los que tienes cerca.';

  @override
  String get helpTutorialDiscoverTip1 =>
      '«Para ti» te recomienda planes según tus gustos.';

  @override
  String get helpTutorialDiscoverTip2 =>
      'Activa la ubicación para ver lo que pasa a tu alrededor.';

  @override
  String get helpTutorialDiscoverTip3 =>
      'En la pestaña Chat, el asistente te propone planes.';

  @override
  String get helpTutorialSaveTitle => 'Guarda y comparte';

  @override
  String get helpTutorialSaveBody =>
      'Guarda los eventos que te gusten y envíalos a quien quieras con un solo enlace.';

  @override
  String get helpTutorialSaveTip1 => 'Los encontrarás en Perfil › Guardados.';

  @override
  String get helpTutorialSaveTip2 => 'Añádelos al calendario desde la ficha.';

  @override
  String get helpTutorialSaveTip3 =>
      'El enlace se abre aunque no tengan Caliu.';

  @override
  String get helpTutorialGoingTitle => 'Iré y check-in';

  @override
  String get helpTutorialGoingBody =>
      'Marca «Iré» para recibir recordatorios y, cuando estés allí, haz check-in.';

  @override
  String get helpTutorialGoingTip1 => 'Con «Iré» entras en el chat del evento.';

  @override
  String helpTutorialGoingTip2(int meters) {
    return 'Para hacer check-in tienes que estar a menos de $meters m.';
  }

  @override
  String get helpTutorialGoingTip3 => 'Los check-ins quedan en tu historial.';

  @override
  String get helpTutorialCommunityTitle => 'Logros y comunidad';

  @override
  String get helpTutorialCommunityBody =>
      'Gana logros con tu actividad y sigue a otras personas para ver qué tenéis en común.';

  @override
  String get helpTutorialCommunityTip1 =>
      'Mira el progreso en Perfil › Cuenta › Logros.';

  @override
  String get helpTutorialCommunityTip2 => 'Busca personas en Perfil › Social.';

  @override
  String get helpTutorialCommunityTip3 =>
      'Elige qué notificaciones quieres en Perfil › Cuenta.';

  @override
  String get helpContactTitle => 'Contacto y soporte';

  @override
  String get helpContactHeading => '¿Necesitas ayuda?';

  @override
  String get helpContactIntro =>
      'Si la ayuda no resuelve tu duda, escribe al equipo de Caliu.';

  @override
  String get helpContactEmailLabel => 'Correo';

  @override
  String helpContactCopied(String email) {
    return 'No se ha podido abrir el correo. Hemos copiado la dirección: $email';
  }

  @override
  String get helpContactResponse =>
      'Leemos todos los mensajes y te responderemos lo antes posible.';

  @override
  String get helpContactTipTitle => 'Consejo';

  @override
  String get helpContactTip =>
      'Explica qué querías hacer y qué ha pasado. Si es de un evento, di su nombre y, si puedes, adjunta una captura de pantalla.';

  @override
  String get helpContactMailSubject => 'Ayuda con Caliu';

  @override
  String get helpContactMailGreeting => 'Hola, necesito ayuda con Caliu:';

  @override
  String helpContactMailUser(String username) {
    return 'Usuario: $username';
  }

  @override
  String helpContactMailDevice(String language, String platform) {
    return 'Idioma: $language · Plataforma: $platform';
  }
}

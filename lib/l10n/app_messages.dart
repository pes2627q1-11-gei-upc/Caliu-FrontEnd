import 'dart:convert';

import 'app_localizations.dart';

/// Tradueix codis locals amb l’idioma actual; conserva contingut del backend.
String localizeMessage(AppLocalizations strings, String message) {
  var code = message;
  Map<String, dynamic> arguments = const {};
  if (message.startsWith('i18n:')) {
    try {
      final value = jsonDecode(message.substring(5));
      if (value is! Map<String, dynamic> ||
          value['code'] is! String ||
          value['arguments'] is! Map<String, dynamic>) {
        return message;
      }
      code = value['code'] as String;
      arguments = value['arguments'] as Map<String, dynamic>;
    } on FormatException {
      return message;
    }
  }
  try {
    return switch (code) {
      'i18n.profileSessionReadError' => strings.profileSessionReadError,
      'i18n.profileSessionExpired' => strings.profileSessionExpired,
      'i18n.profileSessionClearError' => strings.profileSessionClearError,
      'i18n.profileUpdateError' => strings.profileUpdateError,
      'i18n.profileUnknownError' => strings.profileUnknownError,
      'i18n.loginPasswordChanged' => strings.loginPasswordChanged,
      'i18n.loginSessionSaveError' => strings.loginSessionSaveError,
      'i18n.registerSessionSaveError' => strings.registerSessionSaveError,
      'i18n.registerTermsRequired' => strings.registerTermsRequired,
      'i18n.passwordResetSendError' => strings.passwordResetSendError,
      'i18n.passwordResetChangeError' => strings.passwordResetChangeError,
      'i18n.eventLoadError' => strings.eventLoadError,
      'i18n.eventShareError' => strings.eventShareError,
      'i18n.mapBannerDenied' => strings.mapBannerDenied,
      'i18n.mapBannerDeniedForever' => strings.mapBannerDeniedForever,
      'i18n.mapBannerServiceOff' => strings.mapBannerServiceOff,
      'i18n.mapBannerGpsFailed' => strings.mapBannerGpsFailed,
      'i18n.mapBannerDisabledByUser' => strings.mapBannerDisabledByUser,
      'i18n.locationSaveError' => strings.locationSaveError,
      'i18n.mapLocationsLoadError' => strings.mapLocationsLoadError,
      'i18n.mapNoEventsForPlace' => strings.mapNoEventsForPlace,
      'i18n.mapEventsLoadError' => strings.mapEventsLoadError,
      'i18n.searchLoadError' => strings.searchLoadError,
      'i18n.searchLocationsError' => strings.searchLocationsError,
      'i18n.searchLocationRequired' => strings.searchLocationRequired,
      'i18n.searchCountError' => strings.searchCountError,
      'i18n.preferencesLoadError' => strings.preferencesLoadError,
      'i18n.preferencesSaveError' => strings.preferencesSaveError,
      'i18n.publicLoadError' => strings.publicLoadError,
      'i18n.publicFollowError' => strings.publicFollowError,
      'i18n.followListLoadError' => strings.followListLoadError,
      'i18n.achievementsLoadError' => strings.achievementsLoadError,
      'i18n.activityLoadError' => strings.activityLoadError,
      'i18n.attendedLoadError' => strings.attendedLoadError,
      'i18n.favoritesRemoveError' => strings.favoritesRemoveError,
      'i18n.favoritesRestoreError' => strings.favoritesRestoreError,
      'i18n.favoritesLoginNotice' => strings.favoritesLoginNotice,
      'i18n.goingLoginNotice' => strings.goingLoginNotice,
      'i18n.goingUpdateError' => strings.goingUpdateError,
      'i18n.goingSessionRequired' => strings.goingSessionRequired,
      'i18n.goingEventMissing' => strings.goingEventMissing,
      'i18n.goingListLoginNotice' => strings.goingListLoginNotice,
      'i18n.goingRestoreError' => strings.goingRestoreError,
      'i18n.goingLoadError' => strings.goingLoadError,
      'i18n.favoritesUpdateError' => strings.favoritesUpdateError,
      'i18n.alertsUpdateError' => strings.alertsUpdateError,
      'i18n.recommendationsLoadError' => strings.recommendationsLoadError,
      'i18n.chatNewSaved' => strings.chatNewSaved,
      'i18n.chatNewNotSaved' => strings.chatNewNotSaved,
      'i18n.chatHistoryUnexpectedError' => strings.chatHistoryUnexpectedError,
      'i18n.chatConversationMissing' => strings.chatConversationMissing,
      'i18n.chatSessionExpired' => strings.chatSessionExpired,
      'i18n.authProfileFormatError' => strings.authProfileFormatError,
      'i18n.authCreateAccountError' => strings.authCreateAccountError,
      'i18n.authAccountConflict' => strings.authAccountConflict,
      'i18n.authNetworkError' => strings.authNetworkError,
      'i18n.authSignInError' => strings.authSignInError,
      'i18n.authUnexpectedStatus' => strings.authUnexpectedStatus(
        arguments['status'] as int,
      ),
      'i18n.authInvalidResponse' => strings.authInvalidResponse,
      'i18n.authLoadProfileError' => strings.authLoadProfileError,
      'i18n.authUpdateProfileError' => strings.authUpdateProfileError,
      'i18n.authUsernameConflict' => strings.authUsernameConflict,
      'i18n.authLoadPreferencesError' => strings.authLoadPreferencesError,
      'i18n.authSavePreferencesError' => strings.authSavePreferencesError,
      'i18n.authPreferencesFormatError' => strings.authPreferencesFormatError,
      'i18n.authLoadCategoriesError' => strings.authLoadCategoriesError,
      'i18n.authReviewInput' => strings.authReviewInput,
      'i18n.authSessionInvalid' => strings.authSessionInvalid,
      'i18n.authTooManyAttempts' => strings.authTooManyAttempts,
      'i18n.authServerError' => strings.authServerError,
      'i18n.authLogoutError' => strings.authLogoutError,
      'i18n.authDeleteAccountError' => strings.authDeleteAccountError,
      'i18n.authDeleteAccountWrongPassword' =>
        strings.authDeleteAccountWrongPassword,
      'i18n.eventsLocationsFormatError' => strings.eventsLocationsFormatError,
      'i18n.eventsHttpStatus' => strings.eventsHttpStatus(
        arguments['status'] as int,
      ),
      'i18n.eventsUnexpectedResponse' => strings.eventsUnexpectedResponse,
      'i18n.eventsListFormatError' => strings.eventsListFormatError,
      'i18n.eventsDetailFormatError' => strings.eventsDetailFormatError(
        arguments['id'] as String,
      ),
      'i18n.eventsCategoriesFormatError' => strings.eventsCategoriesFormatError,
      'i18n.eventsConnectionError' => strings.eventsConnectionError(
        arguments['url'] as String,
        arguments['detail'] as String,
      ),
      'i18n.eventsNotFound' => strings.eventsNotFound,
      'i18n.eventsApiError' => strings.eventsApiError(
        arguments['status'] as int,
        arguments['detail'] as String,
      ),
      'i18n.chatRequestTimeout' => strings.chatRequestTimeout,
      'i18n.chatConnectionError' => strings.chatConnectionError,
      'i18n.chatUnexpectedResponse' => strings.chatUnexpectedResponse,
      'i18n.chatUnavailable' => strings.chatUnavailable,
      'i18n.chatResponseTimeout' => strings.chatResponseTimeout,
      'i18n.chatEventsUnavailable' => strings.chatEventsUnavailable,
      'i18n.chatSessionMissing' => strings.chatSessionMissing,
      'i18n.chatInvalidMessage' => strings.chatInvalidMessage,
      'i18n.chatApiSessionExpired' => strings.chatApiSessionExpired,
      'i18n.chatRouteUnavailable' => strings.chatRouteUnavailable,
      'i18n.chatRateLimited' => strings.chatRateLimited,
      'i18n.chatHttpError' => strings.chatHttpError(arguments['status'] as int),
      'i18n.chatMessageTooLong' => strings.chatMessageTooLong(
        arguments['maximum'] as int,
      ),
      'i18n.recommendationsTimeout' => strings.recommendationsTimeout,
      'i18n.recommendationsConnectionError' =>
        strings.recommendationsConnectionError,
      'i18n.recommendationsResponseError' =>
        strings.recommendationsResponseError,
      'i18n.recommendationsSessionExpired' =>
        strings.recommendationsSessionExpired,
      'i18n.recommendationsUnavailable' => strings.recommendationsUnavailable,
      'i18n.favoritesLoadError' => strings.favoritesLoadError,
      'i18n.favoritesResponseError' => strings.favoritesResponseError,
      'i18n.favoritesFormatError' => strings.favoritesFormatError,
      'i18n.favoritesAddError' => strings.favoritesAddError,
      'i18n.favoritesEventMissing' => strings.favoritesEventMissing,
      'i18n.favoritesApiRemoveError' => strings.favoritesApiRemoveError,
      'i18n.favoritesApiAlertsError' => strings.favoritesApiAlertsError,
      'i18n.favoritesEventNotSaved' => strings.favoritesEventNotSaved,
      'i18n.favoritesNetworkError' => strings.favoritesNetworkError,
      'i18n.favoritesSessionRequired' => strings.favoritesSessionRequired,
      'i18n.favoritesControllerLoadError' =>
        strings.favoritesControllerLoadError,
      'i18n.profilePhotoSessionRequired' => strings.profilePhotoSessionRequired,
      'i18n.profilePhotoNetworkError' => strings.profilePhotoNetworkError,
      'i18n.profilePhotoLoadError' => strings.profilePhotoLoadError,
      'i18n.profilePhotoInvalid' => strings.profilePhotoInvalid,
      'i18n.profilePhotoTooLarge' => strings.profilePhotoTooLarge,
      'i18n.profilePhotoUploadError' => strings.profilePhotoUploadError,
      'i18n.profilePhotoResponseError' => strings.profilePhotoResponseError,
      'i18n.publicSessionRequired' => strings.publicSessionRequired,
      'i18n.publicApiLoadError' => strings.publicApiLoadError,
      'i18n.publicProfileFormatError' => strings.publicProfileFormatError,
      'i18n.publicFollowSessionRequired' => strings.publicFollowSessionRequired,
      'i18n.publicCannotFollowSelf' => strings.publicCannotFollowSelf,
      'i18n.publicApiFollowError' => strings.publicApiFollowError,
      'i18n.followListSessionRequired' => strings.followListSessionRequired,
      'i18n.followListApiLoadError' => strings.followListApiLoadError,
      'i18n.followListFormatError' => strings.followListFormatError,
      'i18n.publicOwnProfileLoadError' => strings.publicOwnProfileLoadError,
      'i18n.publicApiUserMissing' => strings.publicApiUserMissing,
      'i18n.publicSignInRequired' => strings.publicSignInRequired,
      'i18n.publicNetworkError' => strings.publicNetworkError,
      'i18n.publicModelFormatError' => strings.publicModelFormatError,
      'i18n.socialSearchSessionRequired' => strings.socialSearchSessionRequired,
      'i18n.socialSearchApiError' => strings.socialSearchApiError,
      'i18n.socialSearchFormatError' => strings.socialSearchFormatError,
      'i18n.publicFavoritesApiLoadError' => strings.publicFavoritesApiLoadError,
      'i18n.publicFavoritesFormatError' => strings.publicFavoritesFormatError,
      'i18n.achievementsSessionRequired' => strings.achievementsSessionRequired,
      'i18n.achievementsNetworkError' => strings.achievementsNetworkError,
      'i18n.achievementsApiLoadError' => strings.achievementsApiLoadError,
      'i18n.achievementsResponseError' => strings.achievementsResponseError,
      'i18n.achievementsModelFormatError' =>
        strings.achievementsModelFormatError,
      'i18n.activityNetworkError' => strings.activityNetworkError,
      'i18n.activityResponseError' => strings.activityResponseError,
      'i18n.activitySessionRequired' => strings.activitySessionRequired,
      'i18n.activityApiLoadError' => strings.activityApiLoadError,
      'i18n.attendedSessionRequired' => strings.attendedSessionRequired,
      'i18n.attendedApiLoadError' => strings.attendedApiLoadError,
      'i18n.passwordResetRateLimited' => strings.passwordResetRateLimited,
      'i18n.passwordResetUnavailable' => strings.passwordResetUnavailable,
      'i18n.passwordResetReviewEmail' => strings.passwordResetReviewEmail,
      'i18n.passwordResetApiSendError' => strings.passwordResetApiSendError,
      'i18n.passwordResetInvalidCode' => strings.passwordResetInvalidCode,
      'i18n.passwordResetApiChangeError' => strings.passwordResetApiChangeError,
      'i18n.passwordResetNetworkError' => strings.passwordResetNetworkError,
      'i18n.eventUntitled' => strings.eventUntitled,
      'i18n.languageSaveError' => strings.languageSaveError,
      _ => message,
    };
  } on TypeError {
    return message;
  }
}

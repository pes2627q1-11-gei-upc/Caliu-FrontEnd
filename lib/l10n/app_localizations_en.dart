// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notificationSettingsTitle => 'Notifications';

  @override
  String get notificationSettingsNearbyEvents => 'Nearby events';

  @override
  String get notificationSettingsChatMessages => 'Chat messages';

  @override
  String get notificationSettingsEventReminders =>
      'Reminders for events I’m going to';

  @override
  String get notificationSettingsLoadError =>
      'Notification preferences could not be loaded. Please try again.';

  @override
  String get notificationSettingsSaveError =>
      'The notification preference could not be saved. The change has been undone. Please try again.';

  @override
  String get appTitle => 'Caliu';

  @override
  String get navHome => 'Home';

  @override
  String get navMap => 'Map';

  @override
  String get navProfile => 'Profile';

  @override
  String get navChat => 'Chat';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageDevice => 'Device';

  @override
  String get languageSaveError =>
      'Could not save the language. Please try again.';

  @override
  String get locationPrefTitle => 'Use my location';

  @override
  String get locationPrefOnSubtitle => 'The map centers on where you are.';

  @override
  String get locationPrefOffSubtitle => 'Off: the map works without location.';

  @override
  String get locationPrefOsNote =>
      'Caliu cannot remove the system permission. To revoke it completely, do it in your device settings.';

  @override
  String get locationPrefOpenSettings => 'Open system settings';

  @override
  String get locationSaveError =>
      'Could not save the location preference. Please try again.';

  @override
  String get mapBannerDisabledByUser =>
      'You turned location off. You can turn it back on in Profile.';

  @override
  String get profileSessionReadError =>
      'Could not read the session saved on this device.';

  @override
  String get profileSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get profileSessionClearError =>
      'Could not remove the session saved on this device.';

  @override
  String get profileUpdateError =>
      'Could not update your profile. Please try again.';

  @override
  String get profileUnknownError => 'Unknown error';

  @override
  String get profileCatalan => 'Català';

  @override
  String get profileSpanish => 'Español';

  @override
  String get profileEnglish => 'English';

  @override
  String get profileOwnTitle => 'My profile';

  @override
  String get profileLogoutTitle => 'Sign out?';

  @override
  String get profileLogoutBody =>
      'You will need to sign in again to access your profile.';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileLogout => 'Sign out';

  @override
  String get profileLogoutUnconfirmedTitle => 'Could not confirm sign-out';

  @override
  String get profileLogoutUnconfirmedBody =>
      'The session may still be active on the server. You can try again or sign out on this device only; the remote token may remain valid until it expires.';

  @override
  String get profileKeepSession => 'Stay signed in';

  @override
  String get profileRetry => 'Try again';

  @override
  String get profileLogoutLocal => 'Sign out on this device';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileAccountTab => 'Account';

  @override
  String get profileSavedTab => 'Saved';

  @override
  String get profileActivityTab => 'Activity';

  @override
  String get profileHistoryTab => 'History';

  @override
  String get profileServerTitle => 'Server status';

  @override
  String profileServerInstructions(String url) {
    return 'Check that your phone can reach the API ($url). Pull down to check again.';
  }

  @override
  String profileChatbotServerInstructions(String url) {
    return 'Checks, through the API, that the chatbot is responding ($url). If the service was asleep, it may take a few seconds.';
  }

  @override
  String get profileCheckAgain => 'Check again';

  @override
  String get profileUnnamedUser => 'No username';

  @override
  String get profileEditUsername => 'Edit username';

  @override
  String get profileFollowers => 'Followers';

  @override
  String get profileFollowing => 'Following';

  @override
  String get profileNoPreferences => 'You have no saved preferences yet.';

  @override
  String profilePreferences(String categories) {
    return 'Preferences: $categories';
  }

  @override
  String get profileEditPreferences => 'Edit preferences';

  @override
  String get profileAchievements => 'Achievements';

  @override
  String get profileSigningOut => 'Signing out…';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeletingAccount => 'Deleting account…';

  @override
  String get profileDeleteAccountTitle => 'Delete your account?';

  @override
  String get profileDeleteAccountBody =>
      'Your profile, favourites, plans and all your history will be deleted. This cannot be undone.';

  @override
  String get profileDeleteAccountContinue => 'Continue';

  @override
  String get profileDeleteAccountConfirmTitle => 'Are you sure?';

  @override
  String get deleteAccountWithGoogle =>
      'Confirm your identity with your password or linked Google account. Press the delete button to permanently delete your account and data.';

  @override
  String get profileDeleteAccountConfirmBody =>
      'This is the last confirmation. Enter your password to delete your account. Once deleted, you won’t be able to recover your account or your data.';

  @override
  String get profileDeleteAccountConfirm => 'Delete permanently';

  @override
  String get profileAccountDeleted => 'Your account has been deleted';

  @override
  String get profileAccessAccount => 'Access your account';

  @override
  String get profileSignIn => 'Sign in';

  @override
  String get profileRegisterPrompt => 'No account yet? Sign up';

  @override
  String get profileChangeUsername => 'Change username';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileSave => 'Save';

  @override
  String get profileConnected => 'Connected';

  @override
  String get profileDisconnected => 'Unable to connect';

  @override
  String profileServerStatus(String status) {
    return 'status: $status';
  }

  @override
  String get navForYou => 'For you';

  @override
  String get profileChangePhoto => 'Change profile photo';

  @override
  String get profileTakePhoto => 'Take a photo';

  @override
  String get profileChoosePhoto => 'Choose from gallery';

  @override
  String get profilePickerError => 'Could not open the camera or gallery';

  @override
  String get profilePhotoUpdated => 'Profile photo updated';

  @override
  String get profileUploadError => 'Could not upload the photo';

  @override
  String get profileCropError => 'Could not crop the image';

  @override
  String get profileCropTitle => 'Crop photo';

  @override
  String get profileCropInstructions =>
      'Move and zoom the photo to fit it inside the square.';

  @override
  String get profileCropCancel => 'Cancel';

  @override
  String get profileCropping => 'Cropping…';

  @override
  String get profileCropDone => 'Done';

  @override
  String get authUsernameRequired => 'Enter your username.';

  @override
  String get authUsernameLength =>
      'Your username must be between 3 and 30 characters.';

  @override
  String get authUsernameCharacters =>
      'Use only letters, numbers, periods, hyphens or underscores.';

  @override
  String get authEmailRequired => 'Enter your email address.';

  @override
  String get authEmailInvalid => 'Enter a valid email address.';

  @override
  String get authPasswordRequired => 'Enter your password.';

  @override
  String get authPasswordShort =>
      'Your password must be at least 8 characters long.';

  @override
  String get authPasswordLong =>
      'Your password must not exceed 72 UTF-8 bytes.';

  @override
  String get authPasswordControls =>
      'Your password must not contain control characters.';

  @override
  String get authPasswordMismatch => 'The passwords do not match.';

  @override
  String get loginPasswordChanged =>
      'Password changed. You can now sign in with your new password.';

  @override
  String get loginSessionSaveError =>
      'Could not save your session securely. Please try again.';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginIntro => 'Sign in to access your profile and preferences.';

  @override
  String get loginEmail => 'Email address';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginForgotPassword => 'Forgot password';

  @override
  String get registerSessionSaveError =>
      'Your account was created, but your session could not be saved securely. Sign in to continue.';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerWelcome => 'Join Caliu';

  @override
  String get registerIntro =>
      'Create an account to access personalised features.';

  @override
  String get registerUsername => 'Username';

  @override
  String get registerEmail => 'Email address';

  @override
  String get registerPassword => 'Password';

  @override
  String get registerPasswordHelp =>
      'At least 8 Unicode characters and no more than 72 UTF-8 bytes.';

  @override
  String get registerShowPassword => 'Show password';

  @override
  String get registerHidePassword => 'Hide password';

  @override
  String get registerConfirmPassword => 'Confirm password';

  @override
  String get passwordResetSendError =>
      'Could not send the email. Please try again.';

  @override
  String get passwordResetTitle => 'Forgot password';

  @override
  String get passwordResetRecover => 'Recover your account';

  @override
  String get passwordResetIntro =>
      'Enter your account email and we will send you a code to set a new password.';

  @override
  String get passwordResetEmail => 'Email address';

  @override
  String get passwordResetSend => 'Send instructions';

  @override
  String get passwordResetHaveCode => 'I already have a code';

  @override
  String get passwordResetCheckEmail => 'Check your email';

  @override
  String passwordResetEmailSent(String email) {
    return 'If $email is linked to a Caliu account, you will receive an email with a code to change your password. The code will expire shortly.';
  }

  @override
  String get passwordResetEnterCode => 'Enter code';

  @override
  String get passwordResetResend => 'No email yet? Send again';

  @override
  String get passwordResetChangeError =>
      'Could not change your password. Please try again.';

  @override
  String get newPasswordTitle => 'New password';

  @override
  String get newPasswordIntro =>
      'Enter the code we emailed you and your new password.';

  @override
  String get newPasswordCode => 'Email code';

  @override
  String get newPasswordCodeRequired => 'Enter the code from your email.';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get newPasswordShow => 'Show password';

  @override
  String get newPasswordHide => 'Hide password';

  @override
  String get newPasswordConfirm => 'Confirm new password';

  @override
  String get newPasswordSave => 'Change password';

  @override
  String get eventDatePending => 'Date to be confirmed';

  @override
  String get eventToday => 'Today';

  @override
  String get eventTomorrow => 'Tomorrow';

  @override
  String eventUntil(String date) {
    return 'Until $date';
  }

  @override
  String eventDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String eventKilometers(String distance) {
    return '$distance km';
  }

  @override
  String get eventFree => 'Free';

  @override
  String get eventLoadError => 'Could not load the event';

  @override
  String get eventInvalidOfficialUrl => 'The official link is invalid';

  @override
  String get eventOpenUrlError => 'Could not open the link';

  @override
  String get eventLocationUnavailable => 'The event location is unavailable';

  @override
  String get eventRouteError => 'Could not open directions in Google Maps';

  @override
  String get eventRetry => 'Try again';

  @override
  String get eventShare => 'Share';

  @override
  String get eventShareDate => 'Date';

  @override
  String get eventSharePlace => 'Location';

  @override
  String get eventShareError => 'Could not share the event. Please try again.';

  @override
  String get eventCalendarError => 'Could not open Google Calendar';

  @override
  String get eventAddToCalendar => 'Add to calendar';

  @override
  String get eventShowOnMap => 'Show on map';

  @override
  String get eventAbout => 'ABOUT THE EVENT';

  @override
  String get eventOfficialWebsite => 'Official website';

  @override
  String get eventDirections => 'Get directions';

  @override
  String get eventViewDetails => 'View details';

  @override
  String get mapRationaleTitle => 'Location';

  @override
  String get mapRationaleBody =>
      'Caliu uses your location to centre the map and show nearby events. We do not share it with third parties.';

  @override
  String get mapRationaleContinue => 'Continue';

  @override
  String get mapRationaleNotNow => 'Not now';

  @override
  String get mapBannerDenied =>
      'Location unavailable: explore Catalonia or search by county and municipality.';

  @override
  String get mapBannerDeniedForever =>
      'Location permission is blocked. Open settings to enable it.';

  @override
  String get mapBannerServiceOff => 'Location services are turned off.';

  @override
  String get mapBannerGpsFailed => 'Could not get your GPS location.';

  @override
  String get mapSettings => 'Settings';

  @override
  String get mapRetry => 'Try again';

  @override
  String get mapOpenSettingsTitle => 'Location permission';

  @override
  String get mapOpenSettingsBody =>
      'You have blocked location access. Without this permission we cannot centre the map on your position.\n\nWould you like to open app settings to enable it?';

  @override
  String get mapOpenSettingsConfirm => 'Open settings';

  @override
  String get locationHelpTitle => 'Turn on location in your browser';

  @override
  String get locationHelpBody =>
      'From the browser, Caliu can\'t open your phone\'s settings. To turn on location:\n\n• iPhone: Settings › Privacy & Security › Location Services. Turn it on and, in the list, tap your browser (Safari Websites or Chrome) and choose “While Using the App”. If it still doesn\'t work, in Safari: Settings › Apps › Safari › Location › Ask.\n\nIn Safari, open Caliu and tap Page Menu › Website Settings › Location. Choose “Ask” or “Allow”.\n\n• Android: tap the icon to the left of the address › Permissions › Location › Allow.\n\n• Computer: click the icon to the left of the address and allow location.\n\nThen reload the page.';

  @override
  String get locationAppTitle => 'Enable location for Caliu';

  @override
  String get locationAppBody =>
      'Android › Settings › Apps › Caliu › Permissions › Location › Allow only while using the app.\n\niPhone › Settings › Privacy & Security › Location Services › Caliu › While Using the App.\n\nReturn to Caliu and try again.';

  @override
  String get locationHelpOk => 'Got it';

  @override
  String get mapComarcaLabel => 'County';

  @override
  String get mapLocalityHint => 'County or municipality';

  @override
  String get mapMunicipalityLabel => 'Municipality';

  @override
  String get mapAllComarques => 'All counties';

  @override
  String get mapAllMunicipalities => 'All municipalities';

  @override
  String get mapLocationsLoadError =>
      'Could not load counties and municipalities.';

  @override
  String get mapNoEventsForPlace => 'There are no events in this locality.';

  @override
  String get mapNoCoordinatesForPlace =>
      'Events in this locality have no coordinates to display on the map.';

  @override
  String get mapEventsLoadError => 'Could not load events.';

  @override
  String get mapNoEventsInRadius =>
      'No events with a location were found within this radius.';

  @override
  String get mapOpenMapsError => 'Could not open Google Maps';

  @override
  String get mapTitle => 'Map';

  @override
  String get mapRecenter => 'Centre on my location';

  @override
  String get mapEnableLocation => 'Enable location';

  @override
  String get mapSearch => 'Search';

  @override
  String get mapRefresh => 'Refresh';

  @override
  String get mapOpenInMaps => 'Open in Google Maps ↗';

  @override
  String get searchLoadError => 'Could not search for events';

  @override
  String get searchLocationsError =>
      'Could not load counties and municipalities.';

  @override
  String get searchFilter => 'Filter';

  @override
  String get searchCloseFilters => 'Close filters';

  @override
  String get searchReset => 'Reset all';

  @override
  String get searchHint => 'Search events, places…';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchCategories => 'CATEGORIES';

  @override
  String get searchAllCounties => 'All counties';

  @override
  String get searchAllMunicipalities => 'All municipalities';

  @override
  String get searchCounty => 'County';

  @override
  String get searchMunicipality => 'Municipality';

  @override
  String get searchNoLocations => 'No locations are available.';

  @override
  String get searchReloadLocations => 'Reload locations';

  @override
  String get searchPrice => 'PRICE';

  @override
  String get searchAnyPrice => 'All';

  @override
  String get searchFree => 'Free';

  @override
  String get searchPaid => 'Paid';

  @override
  String get searchDateTime => 'DATE AND TIME';

  @override
  String get searchCounting => 'Counting…';

  @override
  String get searchUnavailable => 'Unavailable';

  @override
  String get searchApply => 'Apply filters';

  @override
  String get searchRadius => 'DISTANCE RADIUS';

  @override
  String get searchLocating => 'Getting your location…';

  @override
  String get searchRemoveRadius => 'Remove radius';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchFilters => 'Filters';

  @override
  String get searchSearching => 'Searching…';

  @override
  String get searchSubmit => 'Search';

  @override
  String get searchRetry => 'Try again';

  @override
  String get searchEmpty => 'No events match these criteria';

  @override
  String searchEventCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString events',
      one: '$countString event',
    );
    return '$_temp0';
  }

  @override
  String get searchToday => 'Today';

  @override
  String get searchTomorrow => 'Tomorrow';

  @override
  String get searchWeekend => 'Weekend';

  @override
  String get searchLocationRequired =>
      'We need your location to apply a radius. Enable location and try again.';

  @override
  String get searchCountError => 'Could not count matching events.';

  @override
  String get preferencesLoadError =>
      'Could not load categories or preferences. Please try again.';

  @override
  String get preferencesSaveError =>
      'Could not save your preferences. Please try again.';

  @override
  String get preferencesTitle => 'Cultural preferences';

  @override
  String get preferencesRetry => 'Try again';

  @override
  String get preferencesRadius => 'Activity radius';

  @override
  String preferencesRadiusDescription(String distance) {
    return 'The map and search will show events within $distance km of your location.';
  }

  @override
  String get preferencesNoDistanceLimit => 'No distance limit.';

  @override
  String get preferencesNoCategories =>
      'No categories are available right now.';

  @override
  String get preferencesChooseCategories =>
      'Choose the categories you are interested in';

  @override
  String get preferencesSave => 'Save preferences';

  @override
  String publicSharedEvents(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString shared events',
      one: '1 shared event',
      zero: 'No shared events',
    );
    return '$_temp0';
  }

  @override
  String publicFollowersNoun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'followers',
      one: 'follower',
    );
    return '$_temp0';
  }

  @override
  String publicFollowingNoun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'following',
      one: 'following',
    );
    return '$_temp0';
  }

  @override
  String get publicLoadError => 'Could not load the profile';

  @override
  String get publicFollowError => 'Could not update following';

  @override
  String publicUnfollowed(String username) {
    return 'You unfollowed $username';
  }

  @override
  String publicFollowed(String username) {
    return 'You are now following $username';
  }

  @override
  String get publicLoginNotice => 'Sign in to view other users’ profiles.';

  @override
  String get publicLoginTitle => 'Sign in to view other users’ profiles';

  @override
  String get publicSignIn => 'Sign in';

  @override
  String get publicNotFound => 'This user does not exist';

  @override
  String get publicNotFoundBody =>
      'They may have changed their username or deleted their account. Check the link and try again.';

  @override
  String get publicRetry => 'Try again';

  @override
  String get publicSharedEventsHelp => 'Events you have both attended';

  @override
  String get publicFollowing => 'Following';

  @override
  String get publicFollow => 'Follow';

  @override
  String followListCount(String label, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$label · $countString';
  }

  @override
  String get followListLoadError => 'Could not load the lists';

  @override
  String get followListFollowers => 'Followers';

  @override
  String get followListFollowing => 'Following';

  @override
  String get followListRetry => 'Try again';

  @override
  String get followListNoFollowers => 'No followers yet';

  @override
  String get followListNoFollowing => 'Not following anyone yet';

  @override
  String get followListYouFollow => 'You follow them';

  @override
  String get achievementsUnlocked => 'Unlocked';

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
  String get achievementsLoadError => 'Could not load achievements';

  @override
  String get achievementsLoginNotice => 'Sign in to view your achievements.';

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get achievementsLoginTitle => 'Sign in to view your achievements';

  @override
  String get achievementsSignIn => 'Sign in';

  @override
  String get achievementsRetry => 'Try again';

  @override
  String get achievementsRefresh => 'Refresh';

  @override
  String get achievementsEmpty => 'No achievements are available yet';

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
      other: '$totalString medals',
      one: '$totalString medal',
    );
    return '$unlockedString of $_temp0';
  }

  @override
  String get achievementsComplete => 'You completed the collection!';

  @override
  String get achievementsKeepGoing =>
      'Keep taking part to complete the collection.';

  @override
  String get achievementsMedalUnlocked => 'Medal unlocked';

  @override
  String get achievementsMedalLocked => 'Medal locked';

  @override
  String get achievementsUnlockedExclamation => 'Unlocked!';

  @override
  String achievementsProgress(int progress, int target) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return 'Progress: $progressString of $targetString';
  }

  @override
  String get activityToday => 'today';

  @override
  String get activityYesterday => 'yesterday';

  @override
  String activityDaysAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days ago',
      one: '1 day ago',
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
      other: 'Last $countString months',
      one: 'Last month',
    );
    return '$_temp0';
  }

  @override
  String get activityLoadError => 'Could not load activity';

  @override
  String get activityLoginNotice => 'Sign in to view your activity.';

  @override
  String get activityLoginTitle => 'Sign in to view your activity';

  @override
  String get activitySignIn => 'Sign in';

  @override
  String get activityRetry => 'Try again';

  @override
  String get activityEmpty => 'No activity yet';

  @override
  String get activityEmptyBody => 'Events you attend will appear here.';

  @override
  String get activityNoRecent => 'No events attended during this period.';

  @override
  String get activityOlder => 'Earlier';

  @override
  String activitySectionCount(String title, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$title · $countString';
  }

  @override
  String activityAttendedWhen(String when) {
    return 'Attended · $when';
  }

  @override
  String attendedYearCount(String year, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString events',
      one: '$countString event',
    );
    return '$year · $_temp0';
  }

  @override
  String get attendedLoadError => 'Could not load history';

  @override
  String get attendedLoginNotice => 'Sign in to view your history.';

  @override
  String get attendedLoginTitle => 'Sign in to view your history';

  @override
  String get attendedSignIn => 'Sign in';

  @override
  String get attendedRetry => 'Try again';

  @override
  String get attendedEmpty => 'You have not attended any events yet';

  @override
  String get attendedEmptyBody =>
      'Exhibitions, fairs and concerts you attend will appear here so you can look back on them.';

  @override
  String get favoritesRemoveError => 'Could not remove from saved events';

  @override
  String get favoritesRestoreError => 'Could not restore the saved event';

  @override
  String favoritesRemoved(String title) {
    return '\"$title\" removed from saved events';
  }

  @override
  String get favoritesUndo => 'Undo';

  @override
  String get favoritesLoginTitle => 'Sign in to view your saved events';

  @override
  String get favoritesSignIn => 'Sign in';

  @override
  String get favoritesRetry => 'Try again';

  @override
  String get favoritesEmpty => 'You have no saved events yet';

  @override
  String get favoritesEmptyBody =>
      'Tap the heart on an event to save it here and find it easily.';

  @override
  String get favoritesRemove => 'Remove';

  @override
  String get favoritesLoginNotice => 'Sign in to save your favourite events.';

  @override
  String get favoritesLoginDialogTitle => 'Save your favourite events';

  @override
  String get favoritesLoginDialogBody =>
      'Sign in to save events and access them from any device.';

  @override
  String get favoritesNotNow => 'Not now';

  @override
  String get favoritesLoginAction => 'Sign in';

  @override
  String get favoritesUpdateError => 'Could not update saved events';

  @override
  String get favoritesSaved => 'Saved';

  @override
  String get favoritesSave => 'Save';

  @override
  String get favoritesRemoveTooltip => 'Remove from saved events';

  @override
  String get favoritesAddTooltip => 'Save event';

  @override
  String get favoritesAdded => 'Event saved';

  @override
  String get alertsUpdateError => 'Could not update alerts';

  @override
  String get alertsMute => 'Mute alerts';

  @override
  String get alertsEnable => 'Enable alerts';

  @override
  String alertsEnabledFor(String title) {
    return 'Alerts enabled for \"$title\"';
  }

  @override
  String alertsMutedFor(String title) {
    return 'Alerts muted for \"$title\"';
  }

  @override
  String publicViewProfile(String username) {
    return 'View $username’s profile';
  }

  @override
  String get recommendationsLoadError =>
      'Could not load recommendations. Please try again.';

  @override
  String get recommendationsLoginNotice =>
      'Sign in to view your recommendations.';

  @override
  String get recommendationsTitle => 'For you';

  @override
  String get recommendationsLoading => 'Loading recommendations…';

  @override
  String get recommendationsRefresh => 'Refresh';

  @override
  String get recommendationsLoginTitle =>
      'Sign in to see recommendations for you';

  @override
  String get recommendationsLoginBody =>
      'They are based on your saved events, preferences and location.';

  @override
  String get recommendationsSignIn => 'Sign in';

  @override
  String get recommendationsRetry => 'Try again';

  @override
  String get recommendationsEmptyRadius =>
      'No recommendations within your activity radius';

  @override
  String get recommendationsEmpty =>
      'We do not have recommendations for you yet';

  @override
  String get recommendationsExpandRadius =>
      'You can increase your radius in Profile → Preferences.';

  @override
  String get recommendationsChoosePreferences =>
      'Save some events or choose your categories in Profile → Preferences.';

  @override
  String recommendationsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString recommendations',
      one: '$countString recommendation',
    );
    return '$_temp0';
  }

  @override
  String get homeForYou => 'FOR YOU';

  @override
  String get homeRecommendations => 'Recommendations';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeSeeAllRecommendations => 'See all recommendations';

  @override
  String get chatSuggestionToday => 'What can I do in Barcelona today?';

  @override
  String get chatSuggestionFamily => 'Things to do with kids this weekend';

  @override
  String get chatSuggestionConcerts => 'Free concerts this week';

  @override
  String get chatNewSaved =>
      'New conversation. The previous one is in your history.';

  @override
  String get chatNewNotSaved =>
      'New conversation. The previous one could not be saved to your history.';

  @override
  String get chatTitle => 'Caliu assistant';

  @override
  String get chatHistory => 'Conversation history';

  @override
  String get chatNewConversation => 'New conversation';

  @override
  String get chatWelcome => 'Hi! I’m the Caliu assistant';

  @override
  String get chatIntro =>
      'Ask me what to do, where and when, and I will suggest cultural activities.';

  @override
  String get chatLoginTitle => 'Sign in to chat with the assistant';

  @override
  String get chatSignIn => 'Sign in';

  @override
  String get chatClose => 'Close';

  @override
  String get chatInputHint => 'Ask what to do, where and when…';

  @override
  String get chatSend => 'Send';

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
      'Something went wrong. Please try again.';

  @override
  String get chatHistoryTitle => 'Conversation history';

  @override
  String get chatHistoryLoadError => 'Could not load conversation history';

  @override
  String get chatHistoryRetry => 'Try again';

  @override
  String get chatHistoryEmpty => 'No conversations yet';

  @override
  String get chatHistoryEmptyBody =>
      'When you ask the assistant a question, the conversation will appear here so you can open it again.';

  @override
  String get chatHistoryCurrent => 'Current conversation';

  @override
  String get chatDatePassed => 'Past date';

  @override
  String get chatWeekend => 'Weekend';

  @override
  String chatDateRange(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String get chatFree => 'Free';

  @override
  String chatPriceUpTo(String amount) {
    return 'Up to €$amount';
  }

  @override
  String get chatMorning => 'Morning';

  @override
  String get chatMidday => 'Midday';

  @override
  String get chatAfternoon => 'Afternoon';

  @override
  String get chatEvening => 'Evening';

  @override
  String get chatNight => 'Night';

  @override
  String get chatFamily => 'Family-friendly';

  @override
  String get chatChildren => 'For children';

  @override
  String chatInterpretedFilters(String filters) {
    return 'Interpreted filters: $filters';
  }

  @override
  String get chatUnderstood => 'I understood:';

  @override
  String get chatNotSent => 'Not sent · Try again';

  @override
  String get chatIncompleteReply =>
      'The assistant could not complete its response.';

  @override
  String get chatRetry => 'Try again';

  @override
  String chatViewEvent(String title) {
    return 'View details for $title';
  }

  @override
  String get chatTyping => 'The assistant is typing';

  @override
  String chatStops(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString stops',
      one: '$countString stop',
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
      other: '$countString min walk',
      one: '$countString min walk',
    );
    return '$_temp0';
  }

  @override
  String get chatItinerary => 'Itinerary';

  @override
  String get chatOpenRoute => 'Open route in Google Maps';

  @override
  String chatViewStep(String title) {
    return 'View details for $title';
  }

  @override
  String get chatConversationMissing => 'This conversation no longer exists.';

  @override
  String get chatSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get authProfileFormatError =>
      'The profile response has an unexpected format.';

  @override
  String get authCreateAccountError => 'Could not create your account.';

  @override
  String get authAccountConflict =>
      'This email address or username is already in use.';

  @override
  String get authNetworkError =>
      'Could not connect to the server. Check your connection and try again.';

  @override
  String get authSignInError => 'Could not sign in.';

  @override
  String authUnexpectedStatus(int status) {
    return 'The server returned an unexpected response ($status).';
  }

  @override
  String get authInvalidResponse =>
      'The server returned an invalid authentication response.';

  @override
  String get authLoadProfileError => 'Could not load your profile.';

  @override
  String get authUpdateProfileError => 'Could not update your profile.';

  @override
  String get authUsernameConflict => 'This username is already in use.';

  @override
  String get authLoadPreferencesError => 'Could not load your preferences.';

  @override
  String get authSavePreferencesError => 'Could not save your preferences.';

  @override
  String get authPreferencesFormatError =>
      'The categories or preferences response has an unexpected format.';

  @override
  String get authLoadCategoriesError => 'Could not load categories.';

  @override
  String get authReviewInput => 'Check the details you entered.';

  @override
  String get authSessionInvalid =>
      'Your session or credentials are invalid. Please sign in again.';

  @override
  String get authTooManyAttempts =>
      'Too many attempts. Wait a little and try again.';

  @override
  String get authServerError =>
      'The server encountered a problem. Please try again later.';

  @override
  String get authLogoutError => 'Could not sign out.';

  @override
  String get authDeleteAccountError =>
      'Could not delete the account. Please try again.';

  @override
  String get authDeleteAccountWrongPassword => 'The password is incorrect.';

  @override
  String get eventsLocationsFormatError =>
      'Unexpected location catalogue response';

  @override
  String eventsHttpStatus(int status) {
    return 'HTTP $status';
  }

  @override
  String get eventsUnexpectedResponse => 'Unexpected response';

  @override
  String get eventsListFormatError => 'Unexpected response from /events';

  @override
  String eventsDetailFormatError(String id) {
    return 'Unexpected response from /events/$id';
  }

  @override
  String get eventsCategoriesFormatError =>
      'Unexpected response from /events/categories';

  @override
  String eventsConnectionError(String url, String detail) {
    return 'Could not connect to $url ($detail)';
  }

  @override
  String get eventsNotFound => 'Event not found';

  @override
  String eventsApiError(int status, String detail) {
    return 'API $status: $detail';
  }

  @override
  String get chatRequestTimeout =>
      'The assistant is taking too long to respond. Please try again.';

  @override
  String get chatConnectionError =>
      'Could not connect to the assistant. Check your connection.';

  @override
  String get chatUnexpectedResponse =>
      'The assistant returned an unexpected response.';

  @override
  String get chatUnavailable =>
      'The assistant is unavailable right now. Please try again later.';

  @override
  String get chatResponseTimeout =>
      'The assistant took too long to respond. Please try again.';

  @override
  String get chatEventsUnavailable =>
      'Events cannot be retrieved right now. Please try again later.';

  @override
  String get chatSessionMissing =>
      'This conversation no longer exists. Send your message again to start a new one.';

  @override
  String get chatInvalidMessage => 'The message is invalid.';

  @override
  String get chatApiSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get chatRouteUnavailable =>
      'The chat service is unavailable on the server (route not found).';

  @override
  String get chatRateLimited =>
      'You have sent too many messages. Wait a minute and try again.';

  @override
  String chatHttpError(int status) {
    return 'Unexpected assistant error (HTTP $status).';
  }

  @override
  String chatMessageTooLong(int maximum) {
    final intl.NumberFormat maximumNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maximumString = maximumNumberFormat.format(maximum);

    return 'The message is too long (maximum $maximumString characters).';
  }

  @override
  String get recommendationsTimeout =>
      'Recommendations are taking too long. Please try again.';

  @override
  String get recommendationsConnectionError =>
      'Could not load recommendations. Check your connection.';

  @override
  String get recommendationsResponseError =>
      'The server returned an unexpected response.';

  @override
  String get recommendationsSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get recommendationsUnavailable =>
      'Recommendations could not be loaded right now. Please try again later.';

  @override
  String get favoritesLoadError => 'Could not load saved events';

  @override
  String get favoritesResponseError =>
      'The server returned an unexpected response';

  @override
  String get favoritesFormatError =>
      'The saved events list has an unexpected format';

  @override
  String get favoritesAddError => 'Could not save the event';

  @override
  String get favoritesEventMissing => 'This event no longer exists';

  @override
  String get favoritesApiRemoveError => 'Could not remove the saved event';

  @override
  String get favoritesApiAlertsError => 'Could not update alerts';

  @override
  String get favoritesEventNotSaved => 'This event is no longer saved';

  @override
  String get favoritesNetworkError =>
      'Could not connect to the server. Check your connection and try again.';

  @override
  String get favoritesSessionRequired => 'Sign in to manage saved events';

  @override
  String get favoritesControllerLoadError => 'Could not load saved events';

  @override
  String get profilePhotoSessionRequired =>
      'Sign in to change your profile photo';

  @override
  String get profilePhotoNetworkError =>
      'Could not connect to the server. Check your connection and try again.';

  @override
  String get profilePhotoLoadError => 'Could not load the profile photo';

  @override
  String get profilePhotoInvalid =>
      'The image is invalid. Choose a JPG or PNG photo.';

  @override
  String get profilePhotoTooLarge =>
      'The image is too large. The maximum size is 2 MB.';

  @override
  String get profilePhotoUploadError => 'Could not upload the photo';

  @override
  String get profilePhotoResponseError =>
      'The server response has an unexpected format';

  @override
  String get publicSessionRequired => 'Sign in to view other users’ profiles';

  @override
  String get publicApiLoadError => 'Could not load the profile';

  @override
  String get publicProfileFormatError =>
      'The profile response has an unexpected format.';

  @override
  String get publicFollowSessionRequired => 'Sign in to follow other users';

  @override
  String get publicCannotFollowSelf => 'You cannot follow yourself';

  @override
  String get publicApiFollowError => 'Could not update following';

  @override
  String get followListSessionRequired => 'Sign in to view these lists';

  @override
  String get followListApiLoadError => 'Could not load the lists';

  @override
  String get followListFormatError => 'The list has an unexpected format.';

  @override
  String get publicOwnProfileLoadError => 'Could not load your profile';

  @override
  String get publicApiUserMissing => 'This user does not exist';

  @override
  String get publicSignInRequired => 'Please sign in';

  @override
  String get publicNetworkError =>
      'Could not connect to the server. Check your connection and try again.';

  @override
  String get publicModelFormatError =>
      'The profile response has an unexpected format.';

  @override
  String get achievementsSessionRequired => 'Sign in to view your achievements';

  @override
  String get achievementsNetworkError =>
      'Could not connect to the server. Check your connection and try again.';

  @override
  String get achievementsApiLoadError => 'Could not load achievements';

  @override
  String get achievementsResponseError =>
      'The server response has an unexpected format';

  @override
  String get achievementsModelFormatError =>
      'The achievement response has an unexpected format.';

  @override
  String get activityNetworkError =>
      'Could not connect to the server. Check your connection and try again.';

  @override
  String get activityResponseError =>
      'The server response has an unexpected format';

  @override
  String get activitySessionRequired => 'Sign in to view your activity';

  @override
  String get activityApiLoadError => 'Could not load activity';

  @override
  String get attendedSessionRequired => 'Sign in to view your history';

  @override
  String get attendedApiLoadError => 'Could not load history';

  @override
  String get passwordResetRateLimited =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get passwordResetUnavailable =>
      'Password recovery is unavailable right now. Please try again later.';

  @override
  String get passwordResetReviewEmail =>
      'Check your email address and try again.';

  @override
  String get passwordResetApiSendError =>
      'Could not send the email. Please try again.';

  @override
  String get passwordResetInvalidCode =>
      'The code is invalid or has expired. Request a new one.';

  @override
  String get passwordResetApiChangeError =>
      'Could not change your password. Please try again.';

  @override
  String get passwordResetNetworkError =>
      'Could not connect to the server. Check your connection and try again.';

  @override
  String get profilePhotoFormatInvalid =>
      'Unsupported format. Choose a JPG, PNG or WebP image.';

  @override
  String get profilePhotoOriginalTooLarge =>
      'The image is too large. The maximum size is 5 MB.';

  @override
  String get eventUntitled => 'Untitled';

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
  String get socialSearchHint => 'Search users by username';

  @override
  String get socialSearchClear => 'Clear search';

  @override
  String get socialSearchIdleTitle => 'Find other users';

  @override
  String get socialSearchIdleBody =>
      'Type a username to see their profile and follow them.';

  @override
  String get socialSearchTooShort => 'Type at least 2 characters';

  @override
  String get socialSearchNoResults => 'No users found';

  @override
  String get socialSearchNoResultsBody => 'Try another part of the username.';

  @override
  String get socialSearchSignInTitle => 'Sign in to search for users';

  @override
  String get socialSearchLoadMoreError => 'Could not load more results';

  @override
  String get socialSearchError => 'The search could not be completed';

  @override
  String get socialSearchSessionRequired => 'Sign in to search for users';

  @override
  String get socialSearchApiError =>
      'The search could not be completed. Please try again.';

  @override
  String get socialSearchFormatError =>
      'The search response does not have the expected format.';

  @override
  String get followListYou => 'You';

  @override
  String get publicFavoritesTitle => 'Favorites';

  @override
  String get publicFavoritesEmpty => 'No favorites yet';

  @override
  String get publicFavoritesError => 'Could not load the favorites';

  @override
  String get publicFavoritesApiLoadError => 'Could not load the favorites';

  @override
  String get publicFavoritesFormatError =>
      'The favorites do not have the expected format.';

  @override
  String get goingButtonInactive => 'I\'m going';

  @override
  String get goingButtonActive => 'You\'re going';

  @override
  String get goingLoginDialogTitle => 'Are you going?';

  @override
  String get goingLoginDialogBody =>
      'Sign in to mark “I\'m going” and have your plans on any device.';

  @override
  String get goingLoginNotice => 'Sign in to mark “I\'m going”.';

  @override
  String get goingUpdateError => 'Could not update “I\'m going”';

  @override
  String get goingSessionRequired => 'You need to sign in to mark “I\'m going”';

  @override
  String get goingEventMissing => 'Event without an identifier';

  @override
  String get profileGoingTab => 'I\'m going';

  @override
  String get goingListLoginNotice => 'Sign in to see your plans.';

  @override
  String get goingListLoginTitle => 'Sign in to see your plans';

  @override
  String get goingRemoved => 'You\'re no longer going';

  @override
  String get goingRemoveTooltip => 'I\'m not going anymore';

  @override
  String get goingRestoreError => 'Could not mark “I\'m going” again';

  @override
  String get goingLoadError => 'Could not load your plans';

  @override
  String get goingNetworkError =>
      'Could not connect to the server. Check your connection and try again.';

  @override
  String get goingEventNotFound => 'This event no longer exists';

  @override
  String get goingEventEnded => 'This event has already ended or been archived';

  @override
  String get goingEmptyTitle => 'You don\'t have any plans yet';

  @override
  String get goingEmptyBody =>
      'Tap “I\'m going” on an event and you\'ll find it here, with all your plans at hand.';

  @override
  String get registerTermsRequired =>
      'You must accept the terms of use and the privacy policy to create the account.';

  @override
  String get registerTermsPrefix => 'I have read and accept the ';

  @override
  String get registerTermsOfUse => 'terms of use';

  @override
  String get registerTermsAnd => ' and the ';

  @override
  String get registerPrivacyPolicy => 'privacy policy';

  @override
  String get registerTermsSuffix => '.';

  @override
  String get registerTermsUnavailable =>
      'The terms of use could not be loaded.';

  @override
  String get registerTermsOutdated =>
      'The terms of use have been updated. Review them and accept them again to create the account.';

  @override
  String get registerTermsOpenError => 'The terms of use could not be opened.';

  @override
  String get registerTermsRetry => 'Try again';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarLogin => 'Sign in to see your calendar';

  @override
  String get calendarLoadError =>
      'Could not load the calendar. Please try again.';

  @override
  String get calendarEmptyMonth =>
      'You have no favorite events or plans marked as going this month.';

  @override
  String get calendarEmptyDay => 'You have no events for this day.';

  @override
  String get calendarEventSource => 'Favorites and going';

  @override
  String calendarEventCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
      zero: 'No events',
    );
    return '$_temp0';
  }

  @override
  String get checkInButton => 'Check in';

  @override
  String get checkInLoading => 'Verifying attendance…';

  @override
  String get checkInConfirmed => 'Attendance confirmed!';

  @override
  String achievementUnlockedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You earned $count medals!',
      one: 'You earned a medal!',
    );
    return '$_temp0';
  }

  @override
  String get achievementUnlockedView => 'View achievements';

  @override
  String get achievementUnlockedClose => 'Close';

  @override
  String get checkInAlreadyConfirmed =>
      'Your attendance was already confirmed.';

  @override
  String checkInTooFar(int meters) {
    return 'You are too far away. Move within $meters m of the event and try again.';
  }

  @override
  String checkInOutsideTimeWindow(int minutes) {
    return 'Check-in is only available during the event, with a $minutes-minute margin before and after.';
  }

  @override
  String get checkInLowAccuracy =>
      'Your location is not accurate enough. Find a place with a better GPS signal and try again.';

  @override
  String get checkInNoLocation =>
      'This event has no location, so check-in is unavailable.';

  @override
  String get checkInInvalidRequest =>
      'The check-in data is invalid. Please try again.';

  @override
  String get checkInSessionRequired => 'Sign in to confirm your attendance.';

  @override
  String get checkInNotFound =>
      'The event was not found. Open its details again.';

  @override
  String get checkInNetworkError =>
      'Could not connect to confirm attendance. Please try again.';

  @override
  String get checkInResponseError =>
      'Could not read the check-in response. Please try again.';

  @override
  String get checkInError => 'Could not confirm attendance. Please try again.';

  @override
  String get checkInLocationRequired =>
      'Check-in requires your device location. Allow location access in your device settings and try again. It will only be sent to the server when you confirm attendance.';

  @override
  String get eventChatSessionRequired => 'Sign in to join the event chat.';

  @override
  String get eventChatNotMember =>
      'Only people who marked “I\'m going” or checked in can join the chat.';

  @override
  String get eventChatNotFound => 'This event or message no longer exists.';

  @override
  String get eventChatInvalidText =>
      'Messages must be between 1 and 1,000 characters long.';

  @override
  String get eventChatRateLimited =>
      'You\'ve sent too many messages in a row. Wait a moment and try again.';

  @override
  String get eventChatNotOwner => 'You can only delete your own messages.';

  @override
  String get eventChatNetworkError =>
      'Couldn\'t connect to the chat. Check your connection and try again.';

  @override
  String get eventChatResponseError =>
      'Couldn\'t read the chat response. Please try again.';

  @override
  String get eventChatError =>
      'Something went wrong in the chat. Please try again.';

  @override
  String get eventChatTitle => 'Event chat';

  @override
  String eventChatMembers(int count) {
    return 'Participants: $count';
  }

  @override
  String get eventChatEmptyTitle => 'No messages yet';

  @override
  String get eventChatEmptyBody =>
      'Say hi and coordinate with other attendees before the event.';

  @override
  String get eventChatButton => 'Chat';

  @override
  String get eventChatLoginTitle => 'Join the chat?';

  @override
  String get eventChatLoginBody =>
      'Sign in to talk with other people going to the event.';

  @override
  String get eventChatMembersOnlyTitle => 'Chat for attendees only';

  @override
  String get eventChatMembersOnlyBody =>
      'Mark “I\'m going” to join the chat and coordinate with other attendees.';

  @override
  String get eventChatOk => 'OK';

  @override
  String get eventChatDeletedUser => 'Deleted user';

  @override
  String get eventChatToday => 'Today';

  @override
  String get eventChatYesterday => 'Yesterday';

  @override
  String get eventChatRetry => 'Try again';

  @override
  String eventChatSentAt(String time) {
    return 'Sent at $time';
  }

  @override
  String get eventChatInputHint => 'Write a message…';

  @override
  String get eventChatSend => 'Send';

  @override
  String get eventChatSending => 'Sending…';

  @override
  String get eventChatNotSent => 'Not sent · Try again';

  @override
  String get eventChatGifButton => 'Send a GIF';

  @override
  String get eventChatGifSearchHint => 'Search KLIPY';

  @override
  String get eventChatGifError => 'Couldn’t load the GIFs.';

  @override
  String get eventChatGifEmpty => 'No GIFs found.';

  @override
  String get eventChatGifAttribution => 'Powered by KLIPY';

  @override
  String get eventChatGifLabel => 'GIF';

  @override
  String get eventChatGifUnavailable => 'GIF unavailable';

  @override
  String eventChatCharacterCount(int current, int maximum) {
    return '$current/$maximum';
  }

  @override
  String get eventChatReconnecting => 'Connection lost. Reconnecting…';

  @override
  String get eventChatSessionExpired =>
      'Your session has expired. Sign in again to keep chatting.';

  @override
  String get eventChatMessageRemoved => 'Message removed by the author';

  @override
  String get eventChatDeleteAction => 'Delete message';

  @override
  String get eventChatDeleteTitle => 'Delete this message?';

  @override
  String get eventChatDeleteBody =>
      'Everyone will see “Message removed by the author” instead. This can\'t be undone.';

  @override
  String get eventChatDeleteConfirm => 'Delete';

  @override
  String get eventChatCancel => 'Cancel';

  @override
  String get eventChatMessageOptions => 'message options';

  @override
  String get pendingWarningTitle => 'Notice from the Caliu team';

  @override
  String pendingWarningCounter(int position, int total) {
    return '$position of $total';
  }

  @override
  String pendingWarningSentOn(String date) {
    return 'Sent on $date';
  }

  @override
  String get pendingWarningAccept => 'Got it';

  @override
  String get loginIdentifier => 'Username or email';

  @override
  String get authIdentifierRequired => 'Enter your username or email.';

  @override
  String get authIncorrectCredentials => 'Incorrect credentials';

  @override
  String get adminPanelTitle => 'Admin panel';

  @override
  String get adminSectionSummary => 'Overview';

  @override
  String get adminSectionUsers => 'Users';

  @override
  String get adminSectionHistory => 'History';

  @override
  String get adminSignInTitle => 'Admin access';

  @override
  String get adminSignInMessage =>
      'Sign in with an admin account to manage Caliu.';

  @override
  String get adminSignInAction => 'Sign in';

  @override
  String get adminForbiddenTitle => 'Restricted access';

  @override
  String get adminForbiddenMessage =>
      'This account doesn\'t have admin permissions.';

  @override
  String get adminSwitchAccount => 'Switch account';

  @override
  String get adminBack => 'Back';

  @override
  String get adminSignOut => 'Sign out';

  @override
  String get adminAccessCheckError =>
      'Couldn\'t check your access. Please try again.';

  @override
  String get adminRetry => 'Try again';

  @override
  String adminSignedInAs(String username) {
    return 'Signed in as $username';
  }

  @override
  String get adminUsersSearchHint => 'Search by username or email';

  @override
  String get adminUsersFilterAll => 'All';

  @override
  String get adminUsersFilterActive => 'Active';

  @override
  String get adminUsersFilterBlocked => 'Blocked';

  @override
  String adminUsersTotal(int count) {
    return 'Results: $count';
  }

  @override
  String get adminUsersEmpty => 'No users match your search.';

  @override
  String get adminUsersLoadError => 'Couldn\'t load the users.';

  @override
  String get adminLoadMore => 'Load more';

  @override
  String get adminUserStatusActive => 'Active';

  @override
  String get adminUserStatusBlocked => 'Blocked';

  @override
  String get adminUserRoleAdmin => 'Admin';

  @override
  String get adminUserUnnamed => 'No username';

  @override
  String adminUserBlockedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get adminUserActions => 'Actions';

  @override
  String get adminActionWarn => 'Send a warning';

  @override
  String get adminActionBlock => 'Block';

  @override
  String get adminActionUnblock => 'Unblock';

  @override
  String adminBlockTitle(String user) {
    return 'Block $user?';
  }

  @override
  String get adminBlockMessage =>
      'They won\'t be able to sign in and all their sessions will be closed. You can unblock them later.';

  @override
  String adminUnblockTitle(String user) {
    return 'Unblock $user?';
  }

  @override
  String get adminUnblockMessage => 'They\'ll be able to sign in again.';

  @override
  String adminWarnTitle(String user) {
    return 'Warning for $user';
  }

  @override
  String get adminWarnMessage =>
      'They\'ll see it the next time they open the app.';

  @override
  String get adminReasonLabel => 'Reason';

  @override
  String get adminWarningTextLabel => 'Warning text';

  @override
  String get adminFieldRequired => 'This field is required.';

  @override
  String get adminCancel => 'Cancel';

  @override
  String get adminSend => 'Send';

  @override
  String adminBlockedDone(String user) {
    return '$user has been blocked.';
  }

  @override
  String adminUnblockedDone(String user) {
    return '$user has been unblocked.';
  }

  @override
  String adminWarningSent(String user) {
    return 'Warning sent to $user.';
  }

  @override
  String get adminActionError =>
      'Couldn\'t complete the action. Please try again.';

  @override
  String get adminAlreadyBlocked => 'This user was already blocked.';

  @override
  String get adminNotBlocked => 'This user wasn\'t blocked anymore.';

  @override
  String get adminCannotBlockAdmin => 'Admins can\'t be blocked.';

  @override
  String get adminUserNotFound => 'This user no longer exists.';

  @override
  String get adminHistoryFilterAll => 'All';

  @override
  String get adminHistoryFilterBlock => 'Blocks';

  @override
  String get adminHistoryFilterUnblock => 'Unblocks';

  @override
  String get adminHistoryFilterWarning => 'Warnings';

  @override
  String adminHistoryBlock(String admin, String user) {
    return '$admin blocked $user';
  }

  @override
  String adminHistoryUnblock(String admin, String user) {
    return '$admin unblocked $user';
  }

  @override
  String adminHistoryWarning(String admin, String user) {
    return '$admin sent a warning to $user';
  }

  @override
  String get adminHistoryDeletedUser => 'a deleted account';

  @override
  String adminHistoryDate(String date, String time) {
    return '$date at $time';
  }

  @override
  String get adminHistoryEmpty => 'There are no moderation actions.';

  @override
  String get adminHistoryLoadError => 'Couldn\'t load the history.';

  @override
  String get adminActionHistory => 'Moderation history';

  @override
  String adminUserHistoryTitle(String user) {
    return '$user\'s history';
  }

  @override
  String get adminSummaryTitle => 'System status';

  @override
  String get adminSummaryRefresh => 'Refresh';

  @override
  String get adminSummaryLoadError => 'Couldn\'t load the system data.';

  @override
  String adminSummaryGeneratedAt(String time) {
    return 'Data as of $time';
  }

  @override
  String get adminStatUsers => 'Registered users';

  @override
  String adminStatUsersDetail(String admins, String blocked) {
    return '$admins admins · $blocked blocked';
  }

  @override
  String get adminStatEvents => 'Events in the catalog';

  @override
  String adminStatEventsDetail(String archived) {
    return '$archived archived';
  }

  @override
  String get adminSyncTitle => 'Last Agenda Cultural sync';

  @override
  String get adminSyncNever => 'No sync has run yet.';

  @override
  String get adminSyncSuccess => 'Succeeded';

  @override
  String get adminSyncRetryScheduled => 'Retry scheduled';

  @override
  String get adminSyncFailed => 'Failed';

  @override
  String get adminSyncUnknown => 'Unknown status';

  @override
  String adminSyncNextRetry(String date) {
    return 'Next attempt: $date';
  }

  @override
  String adminSyncCounts(
    String read,
    String inserted,
    String updated,
    String errors,
  ) {
    return '$read read · $inserted new · $updated updated · $errors errors';
  }

  @override
  String get homeSearchHint => 'Search events, places';

  @override
  String get homeOpenProfile => 'Open profile';

  @override
  String get homeClearSearch => 'Clear search';

  @override
  String get eventFinished => 'Finished';

  @override
  String get eventFinishedNotice => 'This event has already ended.';

  @override
  String get googleUsernameTitle => 'Choose your username';

  @override
  String get googleUsernameIntro =>
      'This is your first time signing in with Google. Choose the name other users will see and accept the terms.';

  @override
  String get googleUsernameSubmit => 'Create account';

  @override
  String get googleLinkTitle => 'You already have an account with this email';

  @override
  String get googleLinkBody =>
      'Enter your Caliu password to link it with Google. You\'ll then be able to sign in either way.';

  @override
  String get googleLinkSubmit => 'Link';

  @override
  String get googleSignInFailed =>
      'Couldn\'t sign in with Google. Please try again.';

  @override
  String get googleTokenRejected =>
      'Your Google account couldn\'t be confirmed. Please try again.';

  @override
  String get googleUnavailable =>
      'Signing in with Google isn\'t available right now.';

  @override
  String get googleLinkWrongPassword => 'The password is incorrect.';

  @override
  String get googleRegistrationRequired =>
      'Choose a username to create your account.';

  @override
  String get authAccountBlocked =>
      'Your account has been blocked. If you think this is a mistake, please contact the Caliu team.';

  @override
  String get googleContinue => 'Continue with Google';

  @override
  String get loginOr => 'or';

  @override
  String get mobilityTitle => 'GETTING THERE';

  @override
  String get mobilityShow => 'See mobility options';

  @override
  String get mobilityScreenTitle => 'Sustainable mobility';

  @override
  String get mobilityRoute => 'Route';

  @override
  String get mobilitySource => 'Mobility data from WayGo';

  @override
  String get mobilityOutOfArea =>
      'Sustainable mobility options (Bicing, AMBici and charging points) are currently only available for events in Barcelona.';

  @override
  String get mobilityBikeStation => 'Bike station';

  @override
  String get mobilityChargingPoint => 'Charging point';

  @override
  String mobilityBikeStationsWithin(int count, int meters) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bike stations within $meters m',
      one: '1 bike station within $meters m',
    );
    return '$_temp0';
  }

  @override
  String mobilityFreeSlots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count free docks',
      one: '1 free dock',
      zero: 'No free docks',
    );
    return '$_temp0';
  }

  @override
  String mobilityChargingPointsWithin(int count, int meters) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count charging points within $meters m',
      one: '1 charging point within $meters m',
    );
    return '$_temp0';
  }

  @override
  String mobilityNearbyPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sustainable mobility points nearby',
      one: '1 sustainable mobility point nearby',
    );
    return '$_temp0';
  }

  @override
  String mobilityDistance(int meters) {
    return '$meters m away';
  }

  @override
  String mobilityBikeDetails(int electric, int mechanical, int slots) {
    return '$electric e-bikes · $mechanical bikes · $slots docks';
  }

  @override
  String mobilityChargerDetails(int available, int total) {
    return '$available of $total connectors free';
  }

  @override
  String get googleSignInCancelled =>
      'You cancelled signing in with Google. You can try again whenever you like.';

  @override
  String get favoritesSelect => 'Select';

  @override
  String favoritesSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
      zero: 'None selected',
    );
    return '$_temp0';
  }

  @override
  String get favoritesSelectAll => 'Select all';

  @override
  String get favoritesCancelSelection => 'Cancel selection';

  @override
  String get favoritesShareSelected => 'Share';

  @override
  String favoritesSelectionLimit(int max) {
    return 'You can share up to $max events in one link.';
  }

  @override
  String get shareLinkCreating => 'Creating the link…';

  @override
  String shareLinkText(int count, String url) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Check out these $count events on Caliu: $url',
      one: 'Check out this event on Caliu: $url',
    );
    return '$_temp0';
  }

  @override
  String shareLinkDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events no longer exist and were left out of the link.',
      one: '1 event no longer exists and was left out of the link.',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkLoginTitle => 'Share your plans';

  @override
  String get shareLinkLoginBody =>
      'Sign in to create a link with the events you choose.';

  @override
  String get shareLinkSessionExpired =>
      'Your session has expired. Sign in again to share.';

  @override
  String get shareLinkInvalidEvents =>
      'Could not create a link with this selection. Check it and try again.';

  @override
  String get shareLinkEventsNotFound => 'The chosen events no longer exist.';

  @override
  String get shareLinkRateLimited =>
      'You have created too many links in a short time. Wait a minute and try again.';

  @override
  String get shareLinkUnavailable =>
      'The link cannot be created right now. Please try again.';

  @override
  String get shareLinkNetworkError =>
      'Could not connect to create the link. Check your connection and try again.';

  @override
  String get shareLinkError => 'Could not create the link. Please try again.';

  @override
  String get sharedPlanTitle => 'Shared plan';

  @override
  String sharedPlanCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String sharedPlanMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events no longer exist.',
      one: '1 event no longer exists.',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanNotFound => 'This link does not exist';

  @override
  String get sharedPlanNotFoundBody =>
      'Check that the link is complete or ask for a new one.';

  @override
  String get sharedPlanEmpty => 'This plan is no longer available';

  @override
  String get sharedPlanError =>
      'Could not load the plan. Check your connection and try again.';

  @override
  String get achievementFirstEventTitle => 'First steps';

  @override
  String achievementFirstEventDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Attend $target cultural events.',
      one: 'Attend your first cultural event.',
    );
    return '$_temp0';
  }

  @override
  String get achievementExplorerTitle => 'Cultural explorer';

  @override
  String achievementExplorerDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Attend $target cultural events.',
      one: 'Attend $target cultural event.',
    );
    return '$_temp0';
  }

  @override
  String get achievementMuseumsTitle => 'Museum lover';

  @override
  String achievementMuseumsDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Attend $target exhibitions.',
      one: 'Attend $target exhibition.',
    );
    return '$_temp0';
  }

  @override
  String get achievementFairsTitle => 'Fair after fair';

  @override
  String achievementFairsDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Attend $target fairs.',
      one: 'Attend $target fair.',
    );
    return '$_temp0';
  }

  @override
  String get achievementCollectorTitle => 'Collector';

  @override
  String achievementCollectorDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Save $target events to Favorites.',
      one: 'Save $target event to Favorites.',
    );
    return '$_temp0';
  }

  @override
  String get achievementSocialTitle => 'Social butterfly';

  @override
  String achievementSocialDescription(int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: 'Follow $target people in the community.',
      one: 'Follow $target person in the community.',
    );
    return '$_temp0';
  }

  @override
  String get eventLabelMusic => 'Music';

  @override
  String get eventLabelTheater => 'Theater';

  @override
  String get eventLabelGastronomy => 'Gastronomy';

  @override
  String get eventLabelArts => 'Arts';

  @override
  String get eventLabelSports => 'Sports';

  @override
  String get eventLabelFoodAndDrink => 'Food & drink';

  @override
  String get eventLabelNightlife => 'Nightlife';

  @override
  String get eventLabelWorkshops => 'Workshops';

  @override
  String get eventLabelComedy => 'Comedy';

  @override
  String get eventLabelOutdoors => 'Outdoors';

  @override
  String get eventLabelKids => 'Kids';

  @override
  String get eventLabelConcerts => 'Concerts';

  @override
  String get eventLabelExhibitions => 'Exhibitions';

  @override
  String get eventLabelChristmas => 'Christmas';

  @override
  String get eventLabelCommemorations => 'Commemorations';

  @override
  String get eventLabelToursAndVisits => 'Tours and visits';

  @override
  String get eventLabelDance => 'Dance';

  @override
  String get eventLabelFestivals => 'Festivals and showcases';

  @override
  String get eventLabelTalks => 'Talks';

  @override
  String get eventLabelFairsAndMarkets => 'Fairs and markets';

  @override
  String get eventLabelCircus => 'Circus';

  @override
  String get eventLabelGaudiYear => 'Gaudí Year';

  @override
  String get eventLabelFestivities => 'Festivities';

  @override
  String get eventLabelSeries => 'Series';

  @override
  String get eventLabelOpera => 'Opera';

  @override
  String get eventLabelCourses => 'Courses';

  @override
  String get eventLabelDigitalCulture => 'Digital culture';

  @override
  String get eventLabelMagic => 'Magic';

  @override
  String get eventLabelGiants => 'Giant figures';

  @override
  String get eventLabelSardanas => 'Sardanas';

  @override
  String get eventLabelVirtualActivities => 'Virtual activities';

  @override
  String get eventLabelClassicalMusic => 'Classical music';

  @override
  String get eventLabelJazz => 'Jazz';

  @override
  String get eventLabelCinema => 'Cinema';

  @override
  String get eventLabelPopularFestivals => 'Local festivals';

  @override
  String get eventLabelFamily => 'Family';

  @override
  String get eventLabelFolkCulture => 'Folk culture';

  @override
  String get eventLabelLiterature => 'Literature';

  @override
  String get eventLabelFairs => 'Fairs';

  @override
  String get eventLabelShows => 'Shows';

  @override
  String get eventLabelOutreach => 'Outreach';

  @override
  String get helpGuidesTitle => 'User guides';

  @override
  String get helpGuideSearchTitle => 'Finding events';

  @override
  String get helpGuideSearchSubtitle => 'Search, filters and map';

  @override
  String get helpGuideSearchStep1Title => 'Search by keyword';

  @override
  String get helpGuideSearchStep1Body =>
      'On Home, type the name of an event, a place or an artist in the “Search events, places” field.';

  @override
  String get helpGuideSearchStep2Title => 'Open the filters';

  @override
  String get helpGuideSearchStep2Body =>
      'Tap “Filter” to choose categories, price, date and time, county or municipality and a distance radius.';

  @override
  String get helpGuideSearchStep3Title => 'Apply the filters';

  @override
  String get helpGuideSearchStep3Body =>
      'Tap “Apply filters” to see the results. “Reset all” clears them all at once.';

  @override
  String get helpGuideSearchStep4Title => 'Explore the map';

  @override
  String get helpGuideSearchStep4Body =>
      'On the “Map” tab, tap a group of markers to zoom in and “Centre on my location” to go back to where you are.';

  @override
  String get helpGuideSearchStep5Title => 'Open the details';

  @override
  String get helpGuideSearchStep5Body =>
      'Tap a marker or a result to see its preview and then the event’s full details.';

  @override
  String get helpGuideFavoritesTitle => 'Saved events and shared links';

  @override
  String get helpGuideFavoritesSubtitle =>
      'Save events and share them with a link';

  @override
  String get helpGuideFavoritesStep1Title => 'Save an event';

  @override
  String get helpGuideFavoritesStep1Body =>
      'Tap the heart on a card or on the event details. Tap it again to remove it.';

  @override
  String get helpGuideFavoritesStep2Title => 'Check your saved events';

  @override
  String get helpGuideFavoritesStep2Body =>
      'Go to Profile, “Saved” tab. Swipe an event sideways to remove it.';

  @override
  String get helpGuideFavoritesStep3Title => 'Pick a few';

  @override
  String helpGuideFavoritesStep3Body(int max) {
    return 'In “Saved”, tap “Select” or press and hold an event, and pick up to $max.';
  }

  @override
  String get helpGuideFavoritesStep4Title => 'Share the link';

  @override
  String get helpGuideFavoritesStep4Body =>
      'Tap “Share” to create a link and send it with any app you like.';

  @override
  String get helpGuideFavoritesStep5Title => 'Open a shared plan';

  @override
  String get helpGuideFavoritesStep5Body =>
      'Whoever opens the link will see the “Shared plan” with the events you picked.';

  @override
  String get helpGuideGoingTitle => '“I\'m going” and check-in';

  @override
  String get helpGuideGoingSubtitle => 'Plan your outings and confirm you went';

  @override
  String get helpGuideGoingStep1Title => 'Tap “I\'m going”';

  @override
  String get helpGuideGoingStep1Body =>
      'On the event details, tap “I\'m going”. The button changes to “You\'re going”.';

  @override
  String get helpGuideGoingStep2Title => 'Review your plans';

  @override
  String get helpGuideGoingStep2Body =>
      'You\'ll find them in Profile, “I\'m going” tab, and in the “Calendar” on the “Account” tab.';

  @override
  String get helpGuideGoingStep3Title => 'Check in';

  @override
  String helpGuideGoingStep3Body(int meters, int minutes) {
    return 'When you\'re there, tap “Check in” on the event details. You must be within $meters m, from $minutes minutes before it starts until $minutes minutes after it ends.';
  }

  @override
  String get helpGuideGoingStep4Title => 'Check your history';

  @override
  String get helpGuideGoingStep4Body =>
      'Events you checked in to appear in Profile, “History” tab, once they end.';

  @override
  String get helpGuideEventChatTitle => 'Event chat';

  @override
  String get helpGuideEventChatSubtitle => 'Talk to other attendees';

  @override
  String get helpGuideEventChatStep1Title => 'Who can join';

  @override
  String get helpGuideEventChatStep1Body =>
      'Anyone who tapped “I\'m going” or checked in. Open it with the “Chat” button on the event details.';

  @override
  String get helpGuideEventChatStep2Title => 'Messages';

  @override
  String get helpGuideEventChatStep2Body =>
      'Type in “Write a message…” and tap “Send”. If a message doesn\'t go through, tap “Not sent · Try again”.';

  @override
  String get helpGuideEventChatStep3Title => 'Deleting a message';

  @override
  String get helpGuideEventChatStep3Body =>
      'Press and hold one of your messages and choose “Delete message”. Others will see “Message removed by the author”.';

  @override
  String get helpGuideEventChatStep4Title => 'Message notifications';

  @override
  String get helpGuideEventChatStep4Body =>
      'With “Chat messages” turned on in your Profile notifications, we\'ll let you know about new messages. Tap the notification to open the chat.';

  @override
  String get helpGuideAssistantTitle => 'Plans assistant';

  @override
  String get helpGuideAssistantSubtitle => 'Ask Caliu\'s chatbot for plans';

  @override
  String get helpGuideAssistantStep1Title => 'Questions';

  @override
  String get helpGuideAssistantStep1Body =>
      'On the “Chat” tab, ask what to do, where and when in your own words, for example “Free concerts this week”.';

  @override
  String get helpGuideAssistantStep2Title => 'Understood filters';

  @override
  String get helpGuideAssistantStep2Body =>
      'Below the answer, “I understood:” shows the date, price or audience the assistant took from your question.';

  @override
  String get helpGuideAssistantStep3Title => 'Itineraries';

  @override
  String get helpGuideAssistantStep3Body =>
      'If you ask for a plan with several stops, the assistant suggests an “Itinerary”. Tap “Open route in Google Maps” to follow it.';

  @override
  String get helpGuideAssistantStep4Title => 'Conversations';

  @override
  String get helpGuideAssistantStep4Body =>
      '“New conversation” starts a new one. Earlier ones are in the “Conversation history”.';

  @override
  String get helpGuideAchievementsTitle => 'Achievements';

  @override
  String get helpGuideAchievementsSubtitle => 'Medals for going to events';

  @override
  String get helpGuideAchievementsStep1Title => 'Medals';

  @override
  String get helpGuideAchievementsStep1Body =>
      'You\'ll find them under “Achievements” on the Profile\'s “Account” tab: in colour the ones you have, in grey the rest.';

  @override
  String get helpGuideAchievementsStep2Title => 'Progress';

  @override
  String get helpGuideAchievementsStep2Body =>
      'Tap a medal to see what it takes and how far you are from getting it.';

  @override
  String get helpGuideAchievementsStep3Title => 'How to earn them';

  @override
  String get helpGuideAchievementsStep3Body =>
      'Only confirmed attendance counts: every “Check in” adds to your medal progress.';

  @override
  String get helpGuideAchievementsStep4Title => 'New medal';

  @override
  String get helpGuideAchievementsStep4Body =>
      'When a check-in unlocks one, a message pops up with “View achievements”.';

  @override
  String get helpTitle => 'Help';

  @override
  String get helpEntrySubtitle => 'Guides and questions';

  @override
  String get helpFaqsTitle => 'Frequently asked questions';

  @override
  String get helpFaqSearchHint => 'Search questions';

  @override
  String get helpFaqEmpty => 'No questions found';

  @override
  String get helpFaqCategoryAll => 'All';

  @override
  String get helpFaqCategoryEvents => 'Events';

  @override
  String get helpFaqCategoryAgenda => 'Plans and attendance';

  @override
  String get helpFaqCategoryCommunity => 'Community';

  @override
  String get helpFaqCategoryAchievements => 'Check-in and achievements';

  @override
  String get helpFaqCategoryAccount => 'Account and privacy';

  @override
  String get helpFaqCategoryTechnical => 'Technical issues';

  @override
  String get helpFaqFindQuestion => 'How do I find plans I like?';

  @override
  String get helpFaqFindAnswer =>
      'On Home you can search by keyword and filter by date, place or category, and «For you» has recommendations based on your tastes. Map shows the events near you.';

  @override
  String get helpFaqMobilityQuestion => 'Why don\'t I see «Getting there»?';

  @override
  String helpFaqMobilityAnswer(String area) {
    return 'Sustainable mobility options (Bicing, AMBici and charging points) come from the WayGo service and are currently only available for events in $area. The event also needs an exact location.';
  }

  @override
  String get helpFaqFinishedQuestion => 'What does «Finished» mean?';

  @override
  String get helpFaqFinishedAnswer =>
      'The event is over. You can still look at it, but you can no longer check in.';

  @override
  String get helpFaqDataQuestion => 'Where do the events come from?';

  @override
  String get helpFaqDataAnswer =>
      'From the Cultural Agenda in the Government of Catalonia\'s open data. Caliu updates it every day; if something looks wrong, check the event\'s official website.';

  @override
  String get helpFaqSaveQuestion => 'How do I save an event?';

  @override
  String get helpFaqSaveAnswer =>
      'On the event page, tap «Save». You will find it in Profile › Saved.';

  @override
  String get helpFaqGoingQuestion => 'What does «I\'m going» mean?';

  @override
  String get helpFaqGoingAnswer =>
      'That you plan to attend. The event appears in Profile › Going, you can join its chat and you get reminders before it starts.';

  @override
  String get helpFaqRemindersQuestion => 'When will I get reminders?';

  @override
  String helpFaqRemindersAnswer(
    int dayBeforeHour,
    int minutes,
    int allDayHour,
  ) {
    return 'If you marked «I\'m going», you get a notice the day before at $dayBeforeHour:00 and another one $minutes minutes before it starts. If the event has no start time, the second notice arrives at $allDayHour:00 that day.';
  }

  @override
  String get helpFaqCalendarQuestion => 'How do I add an event to my calendar?';

  @override
  String get helpFaqCalendarAnswer =>
      'On the event page, tap «Add to calendar» to add it to your phone\'s calendar. Profile › Account › Calendar also shows Caliu\'s calendar with your plans.';

  @override
  String get helpFaqShareQuestion => 'How do I share plans with someone?';

  @override
  String get helpFaqShareAnswer =>
      'One event: use the share button on its page. Several: in Profile › Saved, tap «Select», tick them and tap «Share». Anyone who opens the link will see them even without Caliu.';

  @override
  String get helpFaqChatQuestion => 'Who can write in an event\'s chat?';

  @override
  String get helpFaqChatAnswer =>
      'People who marked «I\'m going» or who checked in. You can delete your own messages by long-pressing them.';

  @override
  String get helpFaqFollowQuestion => 'How do I follow other people?';

  @override
  String get helpFaqFollowAnswer =>
      'In Profile › Social, search for their username, open the profile and tap «Follow».';

  @override
  String get helpFaqAssistantQuestion =>
      'What is the assistant in the Chat tab?';

  @override
  String get helpFaqAssistantAnswer =>
      'It is an AI assistant that suggests Caliu events. Ask it anything, for example «a plan for Saturday afternoon near Girona».';

  @override
  String get helpFaqCheckInQuestion => 'Why can\'t I check in?';

  @override
  String helpFaqCheckInAnswer(int meters, int minutes) {
    return 'Check-in confirms that you are at the event. You must be less than $meters m away, from $minutes minutes before it starts until $minutes minutes after it ends, with location turned on and accurate enough. If you are indoors, try near a window or at the entrance.';
  }

  @override
  String get helpFaqAchievementsQuestion => 'How do I earn achievements?';

  @override
  String get helpFaqAchievementsAnswer =>
      'By checking in at events, saving them to your favourites and following other people. Profile › Account › Achievements shows your progress on each one.';

  @override
  String get helpFaqLanguageQuestion => 'How do I change the language?';

  @override
  String get helpFaqLanguageAnswer =>
      'In Profile › Account › Language. You can choose Catalan, Spanish, English or the device language.';

  @override
  String get helpFaqPasswordQuestion => 'I forgot my password';

  @override
  String get helpFaqPasswordAnswer =>
      'On the sign-in screen, tap «Forgot password». You will get an email with a code to paste into the app within 30 minutes to set a new one. Don\'t share it with anyone.';

  @override
  String get helpFaqNotificationsQuestion =>
      'How do I choose which notifications I get?';

  @override
  String get helpFaqNotificationsAnswer =>
      'When signed in, Profile › Account › Notifications lets you turn each kind of notice on or off.';

  @override
  String get helpFaqDeleteQuestion => 'How do I delete my account?';

  @override
  String get helpFaqDeleteAnswer =>
      'In Profile › Account, at the bottom of the account card, tap «Delete account». Your profile and data are erased and it can\'t be undone.';

  @override
  String get helpFaqLocationQuestion => 'The app can\'t find my location';

  @override
  String get helpFaqLocationAnswer =>
      'Check that your phone\'s location is on and that Caliu has permission (also in Profile › Account › Use my location). In a browser, allow location for the page in the browser settings and reload it.';

  @override
  String get helpFaqPushQuestion => 'I\'m not getting notifications';

  @override
  String get helpFaqPushAnswer =>
      'For now notifications only reach the Android app, not the web version or iPhone. Check that you allowed notifications and that they aren\'t turned off in Profile › Account › Notifications.';

  @override
  String get helpFaqSlowQuestion => 'The app is slow to load';

  @override
  String get helpFaqSlowAnswer =>
      'When nobody has used it for a while, Caliu\'s server goes to sleep and the first load can take up to a minute. Wait a few seconds and try again.';

  @override
  String get helpGlossaryTitle => 'Glossary';

  @override
  String get helpGlossarySearchHint => 'Search terms';

  @override
  String get helpGlossaryEmpty => 'No terms found';

  @override
  String get helpTermGoingName => 'I\'m going';

  @override
  String get helpTermGoingDefinition =>
      'Button to say you plan to attend an event. It turns on reminders and gives you access to its chat.';

  @override
  String get helpTermCheckInName => 'Check-in';

  @override
  String helpTermCheckInDefinition(int meters) {
    return 'Confirmation that you are at the event, using your location: you must be less than $meters m away.';
  }

  @override
  String get helpTermAchievementName => 'Achievement';

  @override
  String get helpTermAchievementDefinition =>
      'Badge you earn by reaching a goal, like going to several events or following other people.';

  @override
  String get helpTermSavedName => 'Saved';

  @override
  String get helpTermSavedDefinition =>
      'Your list of saved events, in Profile. From here you can share several at once.';

  @override
  String get helpTermSharedLinkName => 'Shared link';

  @override
  String get helpTermSharedLinkDefinition =>
      'Link with one or more events that you can send to anyone, whether or not they have Caliu.';

  @override
  String get helpTermEventChatName => 'Event chat';

  @override
  String get helpTermEventChatDefinition =>
      'Conversation between the people who are going or who checked in.';

  @override
  String get helpTermAssistantName => 'Plan assistant';

  @override
  String get helpTermAssistantDefinition =>
      'AI chat in the Chat tab that suggests events based on what you ask.';

  @override
  String get helpTermForYouName => 'For you';

  @override
  String get helpTermForYouDefinition =>
      'Event recommendations based on your tastes and activity.';

  @override
  String get helpTermReminderName => 'Reminder';

  @override
  String helpTermReminderDefinition(int minutes) {
    return 'Notification you get the day before and $minutes minutes before an event marked «I\'m going».';
  }

  @override
  String get helpTermCalendarName => 'Calendar';

  @override
  String get helpTermCalendarDefinition =>
      'Day-by-day view of your plans in Caliu, in Profile › Account › Calendar.';

  @override
  String get helpTermFollowName => 'Follow';

  @override
  String get helpTermFollowDefinition =>
      'Add someone to the people you follow to find them easily and see which events you share.';

  @override
  String get helpTermGettingThereName => 'Getting there';

  @override
  String helpTermGettingThereDefinition(String area) {
    return 'Section of the event page with nearby bike stations and charging points. For now, only for events in $area.';
  }

  @override
  String get helpTermFinishedName => 'Finished';

  @override
  String get helpTermFinishedDefinition =>
      'Label for events that are already over.';

  @override
  String get helpTermAgendaName => 'Cultural Agenda';

  @override
  String get helpTermAgendaDefinition =>
      'Open data catalogue from the Government of Catalonia that Caliu\'s events come from. It is updated every day.';

  @override
  String get helpTermMapName => 'Map';

  @override
  String get helpTermMapDefinition =>
      'Tab showing the events around your location.';

  @override
  String get helpTermFiltersName => 'Filters';

  @override
  String get helpTermFiltersDefinition =>
      'Options to narrow your search by date, category or town.';

  @override
  String get helpTermHistoryName => 'History';

  @override
  String get helpTermHistoryDefinition =>
      'Profile tab with the events where you checked in.';

  @override
  String get helpTutorialTitle => 'Quick tutorial';

  @override
  String helpTutorialStepCounter(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get helpTutorialTips => 'Tips';

  @override
  String get helpTutorialPrevious => 'Previous';

  @override
  String get helpTutorialNext => 'Next';

  @override
  String get helpTutorialFinish => 'Finish';

  @override
  String get helpTutorialDoneTitle => 'Tutorial completed';

  @override
  String get helpTutorialDoneBody =>
      'You now know the essentials of Caliu. If you have questions, check the guides and FAQ.';

  @override
  String get helpTutorialRestart => 'Watch again';

  @override
  String get helpTutorialWelcomeTitle => 'Welcome to Caliu';

  @override
  String get helpTutorialWelcomeBody =>
      'Caliu helps you find cultural plans all over Catalonia, save them and share them.';

  @override
  String get helpTutorialWelcomeTip1 =>
      'You can use the app in Catalan, Spanish or English.';

  @override
  String get helpTutorialWelcomeTip2 =>
      'With an account, your plans are saved in the cloud.';

  @override
  String get helpTutorialWelcomeTip3 =>
      'You can come back to this tutorial from Profile › Help.';

  @override
  String get helpTutorialDiscoverTitle => 'Discover plans';

  @override
  String get helpTutorialDiscoverBody =>
      'On Home you search and filter events, and Map shows the ones near you.';

  @override
  String get helpTutorialDiscoverTip1 =>
      '«For you» recommends plans based on your tastes.';

  @override
  String get helpTutorialDiscoverTip2 =>
      'Turn on location to see what\'s happening around you.';

  @override
  String get helpTutorialDiscoverTip3 =>
      'In the Chat tab, the assistant suggests plans.';

  @override
  String get helpTutorialSaveTitle => 'Save and share';

  @override
  String get helpTutorialSaveBody =>
      'Save the events you like and send them to anyone with a single link.';

  @override
  String get helpTutorialSaveTip1 => 'You\'ll find them in Profile › Saved.';

  @override
  String get helpTutorialSaveTip2 =>
      'Add them to your calendar from the event page.';

  @override
  String get helpTutorialSaveTip3 => 'The link opens even without Caliu.';

  @override
  String get helpTutorialGoingTitle => 'Going and check-in';

  @override
  String get helpTutorialGoingBody =>
      'Tap «I\'m going» to get reminders and, once you\'re there, check in.';

  @override
  String get helpTutorialGoingTip1 =>
      '«I\'m going» lets you join the event chat.';

  @override
  String helpTutorialGoingTip2(int meters) {
    return 'To check in you must be less than $meters m away.';
  }

  @override
  String get helpTutorialGoingTip3 => 'Check-ins stay in your history.';

  @override
  String get helpTutorialCommunityTitle => 'Achievements and community';

  @override
  String get helpTutorialCommunityBody =>
      'Earn achievements through your activity and follow people to see what you share.';

  @override
  String get helpTutorialCommunityTip1 =>
      'See your progress in Profile › Account › Achievements.';

  @override
  String get helpTutorialCommunityTip2 => 'Find people in Profile › Social.';

  @override
  String get helpTutorialCommunityTip3 =>
      'Choose your notifications in Profile › Account.';

  @override
  String get helpContactTitle => 'Contact and support';

  @override
  String get helpContactHeading => 'Need help?';

  @override
  String get helpContactIntro =>
      'If the help section doesn\'t answer your question, write to the Caliu team.';

  @override
  String get helpContactEmailLabel => 'Email';

  @override
  String helpContactCopied(String email) {
    return 'Couldn\'t open your email app. We copied the address: $email';
  }

  @override
  String get helpContactResponse =>
      'We read every message and will reply as soon as we can.';

  @override
  String get helpContactTipTitle => 'Tip';

  @override
  String get helpContactTip =>
      'Tell us what you were trying to do and what happened. If it\'s about an event, include its name and, if you can, a screenshot.';

  @override
  String get helpContactMailSubject => 'Help with Caliu';

  @override
  String get helpContactMailGreeting => 'Hi, I need help with Caliu:';

  @override
  String helpContactMailUser(String username) {
    return 'User: $username';
  }

  @override
  String helpContactMailDevice(String language, String platform) {
    return 'Language: $language · Platform: $platform';
  }
}

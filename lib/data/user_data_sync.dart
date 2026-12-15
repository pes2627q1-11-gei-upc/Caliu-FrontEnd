import 'package:flutter/foundation.dart';

import 'avatar_controller.dart';
import 'favorite_alerts_controller.dart';
import 'favorites_controller.dart';
import 'going_controller.dart';
import 'nearby_location_sync.dart';
import 'preferred_radius.dart';
import 'push_notifications.dart';
import 'warnings_controller.dart';

/// Account data stored on the server and not on the device (H.U #27):
/// favorites, favorites' alerts, «Hi aniré», preferences radius
/// and photo. Also the pending moderation warnings (task #327), the
/// registration of the device for push notifications (H.U #20, task #272) and
/// the approximate location for nearby event notifications (#401).
///
/// They are loaded when opening the app and every time the user signs in or
/// creates an account, whatever the screen it is entered from (task #291), and
/// forgotten on sign-out or session expiry.
class UserDataSync {
  UserDataSync({
    this.favorites,
    this.alerts,
    this.preferredRadius,
    this.avatar,
    this.going,
    this.warnings,
    this.push,
    this.nearby,
  });

  /// App instance, with the shared controllers.
  static final UserDataSync shared = UserDataSync(
    favorites: FavoritesController.shared,
    alerts: favoriteAlertsAvailable ? FavoriteAlertsController.shared : null,
    preferredRadius: PreferredRadius.shared,
    avatar: AvatarController.shared,
    going: GoingController.shared,
    warnings: WarningsController.shared,
    push: PushNotificationService.shared,
    nearby: NearbyLocationSync.shared,
  );

  /// Synchronizer for a screen that receives injected controllers (tests).
  /// If all are the app's ones, it returns [shared] so the loads
  /// launched by the login and those of the screen are shared.
  /// Otherwise, it does not register the device for push, nor load the
  /// warnings, nor send the location: screens with injected controllers must
  /// not initialize Firebase or read the GPS.
  static UserDataSync of({
    FavoritesController? favorites,
    FavoriteAlertsController? alerts,
    PreferredRadius? preferredRadius,
    AvatarController? avatar,
    GoingController? going,
  }) {
    final s = shared;
    if ((favorites == null || identical(favorites, s.favorites)) &&
        (alerts == null || identical(alerts, s.alerts)) &&
        (preferredRadius == null ||
            identical(preferredRadius, s.preferredRadius)) &&
        (avatar == null || identical(avatar, s.avatar)) &&
        (going == null || identical(going, s.going))) {
      return s;
    }
    return UserDataSync(
      favorites: favorites ?? s.favorites,
      alerts: alerts ?? s.alerts,
      preferredRadius: preferredRadius ?? s.preferredRadius,
      avatar: avatar ?? s.avatar,
      going: going ?? s.going,
    );
  }

  /// For screens that, after opening the login, must wait for
  /// the favorites: if they are the app's ones, it waits for the full load
  /// the login has already launched (without repeating the request).
  static Future<void> reloadFavorites(FavoritesController favorites) =>
      identical(favorites, shared.favorites) ? shared.load() : favorites.load();

  /// Like [reloadFavorites], for «Hi aniré» (H.U #17).
  static Future<void> reloadGoing(GoingController going) =>
      identical(going, shared.going) ? shared.load() : going.load();

  /// Controllers that are null are neither loaded nor cleared.
  final FavoritesController? favorites;
  final FavoriteAlertsController? alerts;
  final PreferredRadius? preferredRadius;
  final AvatarController? avatar;
  final GoingController? going;
  final WarningsController? warnings;

  /// Push notifications. Not part of the awaited load: it may stay
  /// pending on the permission dialog, and screens must not depend on it.
  final PushNotificationService? push;

  /// Approximate location (#401). Like [push], not part of the awaited
  /// load: reading the GPS may take a few seconds.
  final NearbyLocationSync? nearby;

  Future<void>? _loading;

  /// Changes every time the user signs in ([reload]) or out ([clear]).
  /// Screens that show account data and have no
  /// controller of their own, like the check-in button, can listen to it
  /// (follow-up of #434).
  final ValueNotifier<int> sessionVersion = ValueNotifier(0);

  /// Loads all the data from the server. Each controller handles its own
  /// errors, so it never throws. Repeated calls while a
  /// load is in progress (e.g. the login and the screen that opened it)
  /// share it instead of repeating the requests.
  Future<void> load() {
    final current = _loading;
    if (current != null) return current;
    // Never throws; it is not awaited (see [push]).
    push?.load().ignore();
    nearby?.load().ignore();
    late final Future<void> loading;
    loading =
        Future.wait<void>([
          ?favorites?.load(),
          ?alerts?.load(),
          ?preferredRadius?.load(),
          ?avatar?.load(),
          ?going?.load(),
          ?warnings?.load(),
        ]).whenComplete(() {
          if (identical(_loading, loading)) _loading = null;
        });
    return _loading = loading;
  }

  /// Reloads everything with the current token (login or sign-up).
  /// It does not reuse any ongoing load, which could have started without a
  /// session or with the previous account: the controllers discard its result.
  Future<void> reload() {
    _loading = null;
    final loading = load();
    sessionVersion.value++;
    return loading;
  }

  /// Forgets the account data (on sign-out or session expiry).
  /// Loads still in progress will no longer write anything.
  void clear() {
    _loading = null;
    favorites?.clear();
    alerts?.clear();
    preferredRadius?.clear();
    avatar?.clear();
    going?.clear();
    warnings?.clear();
    push?.clear();
    nearby?.clear();
    sessionVersion.value++;
  }
}

import 'package:flutter/foundation.dart';

import 'avatar_controller.dart';
import 'favorite_alerts_controller.dart';
import 'favorites_controller.dart';
import 'going_controller.dart';
import 'nearby_location_sync.dart';
import 'preferred_radius.dart';
import 'push_notifications.dart';
import 'warnings_controller.dart';

/// Dades del compte que es guarden al servidor i no al dispositiu (H.U #27):
/// preferits, alertes dels preferits, «Hi aniré», radi de les preferències
/// i foto. També els avisos de moderació pendents (tasca #327), el registre
/// del dispositiu per a les notificacions push (H.U #20, tasca #272) i la
/// ubicació aproximada per als avisos d'esdeveniments propers (#401).
///
/// Es carreguen en obrir l'app i cada cop que s'inicia sessió o es crea un
/// compte, sigui quina sigui la pantalla des d'on s'entra (tasca #291), i
/// s'obliden en tancar o caducar la sessió.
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

  /// Instància de l'app, amb els controladors compartits.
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

  /// Sincronitzador per a una pantalla que rep controladors injectats (tests).
  /// Si tots són els de l'app, retorna [shared] perquè les càrregues que
  /// llança el login i les de la pantalla es comparteixin.
  /// Si no, no registra el dispositiu per a push, ni carrega els avisos, ni
  /// envia la ubicació: les pantalles amb controladors injectats no han
  /// d'inicialitzar Firebase ni llegir el GPS.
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

  /// Per a les pantalles que, després d'obrir el login, han d'esperar que hi
  /// hagi els preferits: si són els de l'app, s'espera la càrrega completa
  /// que ja ha llançat el login (sense repetir la petició).
  static Future<void> reloadFavorites(FavoritesController favorites) =>
      identical(favorites, shared.favorites) ? shared.load() : favorites.load();

  /// Com [reloadFavorites], per a «Hi aniré» (H.U #17).
  static Future<void> reloadGoing(GoingController going) =>
      identical(going, shared.going) ? shared.load() : going.load();

  /// Els controladors que són null no es carreguen ni es netegen.
  final FavoritesController? favorites;
  final FavoriteAlertsController? alerts;
  final PreferredRadius? preferredRadius;
  final AvatarController? avatar;
  final GoingController? going;
  final WarningsController? warnings;

  /// Notificacions push. No forma part de la càrrega que s'espera: pot quedar
  /// pendent del diàleg de permís, i les pantalles no n'han de dependre.
  final PushNotificationService? push;

  /// Ubicació aproximada (#401). Com [push], no forma part de la càrrega que
  /// s'espera: llegir el GPS pot trigar uns segons.
  final NearbyLocationSync? nearby;

  Future<void>? _loading;

  /// Canvia cada cop que s'inicia sessió ([reload]) o es tanca ([clear]).
  /// Hi poden escoltar les pantalles que mostren dades del compte i no tenen
  /// controlador propi, com el botó de check-in (seguiment de #434).
  final ValueNotifier<int> sessionVersion = ValueNotifier(0);

  /// Carrega totes les dades del servidor. Cada controlador gestiona els seus
  /// errors, així que no llança mai. Les crides repetides mentre hi ha una
  /// càrrega en curs (p. ex. el login i la pantalla que l'ha obert) la
  /// comparteixen en lloc de repetir les peticions.
  Future<void> load() {
    final current = _loading;
    if (current != null) return current;
    // Mai llança; no s'espera (vegeu [push]).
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

  /// Torna a carregar-ho tot amb el token que hi ha ara (login o registre).
  /// No aprofita cap càrrega en curs, que podria haver sortit sense sessió o
  /// amb el compte anterior: els controladors en descarten el resultat.
  Future<void> reload() {
    _loading = null;
    final loading = load();
    sessionVersion.value++;
    return loading;
  }

  /// Oblida les dades del compte (en tancar o caducar la sessió). Les
  /// càrregues que encara són en curs ja no escriuran res.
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

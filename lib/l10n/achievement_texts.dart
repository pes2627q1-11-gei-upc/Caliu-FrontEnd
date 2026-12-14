import '../data/achievements_api.dart';
import 'app_localizations.dart';

/// Nom de la medalla en l'idioma de l'app.
///
/// El backend envia el catàleg en català; les medalles conegudes es
/// tradueixen pel seu `id`. Si n'arriba una de nova, es mostra el text del
/// servidor tal com ve.
String achievementTitle(Achievement achievement, AppLocalizations strings) =>
    switch (achievement.id) {
      'first-event' => strings.achievementFirstEventTitle,
      'explorer' => strings.achievementExplorerTitle,
      'museums' => strings.achievementMuseumsTitle,
      'fairs' => strings.achievementFairsTitle,
      'collector' => strings.achievementCollectorTitle,
      'social' => strings.achievementSocialTitle,
      _ => achievement.title,
    };

/// Regla per aconseguir la medalla en l'idioma de l'app, amb el límit
/// ([Achievement.target]) que envia el backend.
String achievementDescription(
  Achievement achievement,
  AppLocalizations strings,
) {
  final target = achievement.target;
  return switch (achievement.id) {
    'first-event' => strings.achievementFirstEventDescription(target),
    'explorer' => strings.achievementExplorerDescription(target),
    'museums' => strings.achievementMuseumsDescription(target),
    'fairs' => strings.achievementFairsDescription(target),
    'collector' => strings.achievementCollectorDescription(target),
    'social' => strings.achievementSocialDescription(target),
    _ => achievement.description,
  };
}

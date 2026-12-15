import '../data/achievements_api.dart';
import 'app_localizations.dart';

/// Medal name in the app language.
///
/// The backend sends the catalog in Catalan; known medals are
/// translated by their `id`. If a new one arrives, the server text
/// is shown as it comes.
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

/// Rule to get the medal in the app language, with the limit
/// ([Achievement.target]) sent by the backend.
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

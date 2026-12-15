import 'achievements_api.dart';

/// Medals that were locked in [before] and are already unlocked in
/// [after] (H.U #18, task #250).
///
/// The backend does not say which medals a check-in unlocks, but
/// `GET /achievements` computes the progress on the fly: it is enough to
/// compare the catalog before and after. Medals missing from
/// [before] do not count, because their previous state is unknown.
List<Achievement> newlyUnlocked(
  List<Achievement> before,
  List<Achievement> after,
) {
  final lockedBefore = {
    for (final achievement in before)
      if (!achievement.unlocked) achievement.id,
  };
  return [
    for (final achievement in after)
      if (achievement.unlocked && lockedBefore.contains(achievement.id))
        achievement,
  ];
}

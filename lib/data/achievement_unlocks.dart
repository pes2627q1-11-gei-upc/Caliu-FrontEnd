import 'achievements_api.dart';

/// Medalles que eren bloquejades a [before] i ja estan desbloquejades a
/// [after] (H.U #18, tasca #250).
///
/// El backend no diu quines medalles desbloqueja un check-in, però
/// `GET /achievements` calcula el progrés en el moment: n'hi ha prou de
/// comparar el catàleg d'abans i el de després. Les medalles que no surten a
/// [before] no compten, perquè no se'n coneix l'estat anterior.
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

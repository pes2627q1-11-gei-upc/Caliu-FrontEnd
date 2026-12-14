import 'package:flutter/material.dart';

import '../achievements_screen.dart';
import '../data/achievements_api.dart';
import '../l10n/achievement_texts.dart';
import '../l10n/app_localizations.dart';
import '../theme/caliu_colors.dart';

/// Mostra l'avís de medalles desbloquejades (H.U #18, tasca #250) i, si
/// l'usuari vol, obre la pantalla d'Assoliments.
Future<void> showAchievementsUnlocked(
  BuildContext context,
  List<Achievement> unlocked, {
  WidgetBuilder? achievementsBuilder,
}) async {
  final open = await showDialog<bool>(
    context: context,
    builder: (_) => AchievementUnlockedDialog(achievements: unlocked),
  );
  if (open == true && context.mounted) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: achievementsBuilder ?? (_) => const AchievementsScreen(),
      ),
    );
  }
}

/// Diàleg amb les medalles que s'acaben de desbloquejar. Retorna `true` si
/// l'usuari vol veure els assoliments.
class AchievementUnlockedDialog extends StatelessWidget {
  const AchievementUnlockedDialog({super.key, required this.achievements});

  final List<Achievement> achievements;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AlertDialog(
      key: const ValueKey('achievement-unlocked'),
      icon: const Icon(Icons.emoji_events, color: CaliuColors.red, size: 40),
      title: Text(strings.achievementUnlockedTitle(achievements.length)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final achievement in achievements)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Medal(achievement: achievement, radius: 22),
                title: Text(achievementTitle(achievement, strings)),
                subtitle: achievementDescription(achievement, strings).isEmpty
                    ? null
                    : Text(achievementDescription(achievement, strings)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('achievement-unlocked-close'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(strings.achievementUnlockedClose),
        ),
        FilledButton(
          key: const ValueKey('achievement-unlocked-view'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(strings.achievementUnlockedView),
        ),
      ],
    );
  }
}

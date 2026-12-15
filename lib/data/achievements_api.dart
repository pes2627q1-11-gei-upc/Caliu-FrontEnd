import 'achievements_http_api.dart';
import 'auth_session.dart';

class AchievementsApiException implements Exception {
  const AchievementsApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// A catalog medal with the user's progress (H.U #59).
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    this.progress = 0,
    this.icon = 'medal',
    this.unlockedByServer,
  });

  final String id;
  final String title;

  /// Rule to get it, e.g. "Assisteix a 5 actes".
  final String description;

  /// Limit defined in the rules.
  final int target;

  /// The user's accumulated progress.
  final int progress;

  /// Icon key (see `achievementIcon` in the screen).
  final String icon;

  /// State sent by the backend (`unlocked`), if any. It overrides the
  /// local calculation, in case the server applies other rules.
  final bool? unlockedByServer;

  /// Unlocked when reaching the limit (or according to the backend).
  bool get unlocked => unlockedByServer ?? progress >= target;

  /// Fraction from 0 to 1 for the progress bar.
  double get fraction => target <= 0 ? 1 : (progress / target).clamp(0, 1);

  factory Achievement.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final target = json['target'];
    if (id is! String || title is! String || target is! num) {
      throw const AchievementsApiException('i18n.achievementsModelFormatError');
    }
    final progress = json['progress'];
    return Achievement(
      id: id,
      title: title,
      description: json['description']?.toString() ?? '',
      target: target.toInt(),
      progress: progress is num ? progress.toInt() : 0,
      icon: json['icon']?.toString() ?? 'medal',
      unlockedByServer: json['unlocked'] is bool
          ? json['unlocked'] as bool
          : null,
    );
  }
}

/// Achievement catalog with the authenticated user's progress.
///
/// Backend endpoint (OpenAPI), see [HttpAchievementsApi]:
/// - `GET /achievements` → `{ "items": [{ "id", "title", "description",
///   "icon", "target", "progress", "unlocked" }] }`; 401 without a valid JWT
abstract interface class AchievementsApi {
  Future<List<Achievement>> fetchAchievements();
}

/// Instance used by the app: the real backend (task #230).
AchievementsApi createAchievementsApi({AuthSessionStore? session}) =>
    HttpAchievementsApi(session: session);

/// Implementation with mocked data, for tests.
class MockAchievementsApi implements AchievementsApi {
  MockAchievementsApi({
    this.session,
    List<Achievement>? seed,
    this.latency = const Duration(milliseconds: 300),
  }) : _achievements = List.unmodifiable(seed ?? sampleAchievements);

  /// If null, the session is not checked.
  final AuthSessionStore? session;

  /// Artificial delay to simulate the network (zero in tests).
  final Duration latency;

  final List<Achievement> _achievements;

  @override
  Future<List<Achievement>> fetchAchievements() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final session = this.session;
    if (session != null) {
      final token = await session.readToken();
      if (token == null || token.isEmpty) {
        throw const AchievementsApiException(
          'Cal iniciar sessió per veure els teus assoliments',
          statusCode: 401,
        );
      }
    }
    return _achievements;
  }
}

/// Mocked catalog. The real number and rules must be defined by the team.
const sampleAchievements = [
  Achievement(
    id: 'first-event',
    title: 'Primeres passes',
    description: 'Assisteix al teu primer acte cultural.',
    target: 1,
    progress: 1,
    icon: 'steps',
  ),
  Achievement(
    id: 'explorer',
    title: 'Explorador cultural',
    description: 'Assisteix a 5 actes culturals.',
    target: 5,
    progress: 3,
    icon: 'explore',
  ),
  Achievement(
    id: 'museums',
    title: 'Amant dels museus',
    description: 'Assisteix a 3 exposicions.',
    target: 3,
    progress: 3,
    icon: 'museum',
  ),
  Achievement(
    id: 'fairs',
    title: 'Fira rere fira',
    description: 'Assisteix a 3 fires.',
    target: 3,
    progress: 1,
    icon: 'fair',
  ),
  Achievement(
    id: 'collector',
    title: 'Col·leccionista',
    description: 'Desa 10 esdeveniments a Preferits.',
    target: 10,
    progress: 4,
    icon: 'favorite',
  ),
  Achievement(
    id: 'social',
    title: 'Ànima social',
    description: 'Segueix 5 persones de la comunitat.',
    target: 5,
    icon: 'people',
  ),
];

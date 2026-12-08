import 'package:digital_filipino_storybook/core/database/app_database.dart';
import 'package:digital_filipino_storybook/core/database/daos/progress_dao.dart';

/// A rule the app can grant locally.
class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.emoji,
    required this.threshold,
  });

  final int id;
  final String code;
  final String name;
  final String description;
  final String emoji;
  final int threshold;
}

/// An achievement as shown in the UI.
class AchievementSummary {
  const AchievementSummary({
    required this.code,
    required this.name,
    required this.description,
    required this.emoji,
    required this.threshold,
    required this.isUnlocked,
    this.unlockedAt,
  });

  final String code;
  final String name;
  final String description;
  final String emoji;
  final int threshold;

  /// Awards are stored as rows in `user_achievements`.
  final bool isUnlocked;
  final DateTime? unlockedAt;

  int get target => switch (code) {
        'unang_kuwento' => 1,
        'tatlong_kuwento' => 3,
        'limang_kuwento' => 5,
        'eksplorer' => 10,
        _ => threshold,
      };

  int currentFor(int completedStories, {int quizAttempts = 0}) =>
      code == 'pambasa' ? quizAttempts : completedStories;

  /// Uses the same activity and target as the unlocking rule.
  double progressFor(int completedStories, {int quizAttempts = 0}) {
    if (isUnlocked) return 1;
    if (target <= 0 ||
        !const {
          'unang_kuwento',
          'tatlong_kuwento',
          'limang_kuwento',
          'eksplorer',
          'pambasa'
        }.contains(code)) return 0;
    return (currentFor(completedStories, quizAttempts: quizAttempts) / target)
        .clamp(0.0, 1.0);
  }
}

/// Reads the local activity an achievement rule depends on.
///
/// Behind an interface so the rule engine can be tested without SQLite.
abstract class AchievementRepository {
  Future<int> completedStoryCount();

  Future<int> quizAttemptCount();

  Future<List<AchievementDefinition>> definitions();

  Future<Set<String>> unlockedCodes();

  /// Grants an achievement. Implementations must be idempotent.
  Future<void> unlock(int achievementId);
}

/// SQLite-backed implementation of [AchievementRepository].
class LocalAchievementRepository implements AchievementRepository {
  LocalAchievementRepository(this._database);

  final AppDatabase _database;

  ProgressDao get _progressDao => ProgressDao(_database);

  @override
  Future<int> completedStoryCount() async {
    final expression = _database.storyProgress.completedAtMillis.isNotNull();
    final query = _database.selectOnly(_database.storyProgress)
      ..addColumns([_database.storyProgress.id])
      ..where(expression);
    return (await query.get()).length;
  }

  @override
  Future<int> quizAttemptCount() async {
    final query = _database.selectOnly(_database.quizAttempts)
      ..addColumns([_database.quizAttempts.id]);
    return (await query.get()).length;
  }

  @override
  Future<List<AchievementDefinition>> definitions() async {
    final rows = await _database.select(_database.achievements).get();
    return [
      for (final row in rows)
        AchievementDefinition(
          id: row.id,
          code: row.code,
          name: row.name,
          description: row.description,
          emoji: row.emoji,
          threshold: row.threshold,
        ),
    ];
  }

  @override
  Future<Set<String>> unlockedCodes() =>
      _progressDao.unlockedAchievementCodes();

  @override
  Future<void> unlock(int achievementId) =>
      _progressDao.unlockAchievement(achievementId);
}

/// Grants achievements from local reading activity.
///
/// Rules are evaluated after each meaningful action (finishing a story,
/// answering a quiz) so badges appear without a background job. Unlocking is
/// idempotent, so re-evaluating never changes an award's original date.
class AchievementService {
  AchievementService(this._repository);

  final AchievementRepository _repository;

  /// Grants anything the child has just earned.
  ///
  /// Returns only the newly unlocked achievements so the UI can celebrate
  /// exactly what was new.
  Future<List<AchievementSummary>> evaluate() async {
    final completedCount = await _repository.completedStoryCount();
    final attemptCount = await _repository.quizAttemptCount();
    final unlocked = await _repository.unlockedCodes();

    final newlyUnlocked = <AchievementSummary>[];

    for (final definition in await _repository.definitions()) {
      if (unlocked.contains(definition.code)) continue;
      if (!_isEarned(definition, completedCount, attemptCount)) continue;

      await _repository.unlock(definition.id);
      newlyUnlocked.add(
        AchievementSummary(
          code: definition.code,
          name: definition.name,
          description: definition.description,
          emoji: definition.emoji,
          threshold: definition.threshold,
          isUnlocked: true,
          unlockedAt: DateTime.now(),
        ),
      );
    }

    return newlyUnlocked;
  }

  /// Every achievement with its current unlock state.
  Future<List<AchievementSummary>> all() async {
    final unlocked = await _repository.unlockedCodes();
    return [
      for (final definition in await _repository.definitions())
        AchievementSummary(
          code: definition.code,
          name: definition.name,
          description: definition.description,
          emoji: definition.emoji,
          threshold: definition.threshold,
          isUnlocked: unlocked.contains(definition.code),
        ),
    ];
  }

  /// Each code maps to one simple local rule.
  ///
  /// `*_kuwento` codes count finished stories; `pambasa` counts quiz attempts.
  bool _isEarned(
    AchievementDefinition definition,
    int completedCount,
    int attemptCount,
  ) {
    switch (definition.code) {
      case 'unang_kuwento':
        return completedCount >= 1;
      case 'tatlong_kuwento':
        return completedCount >= 3;
      case 'limang_kuwento':
        return completedCount >= 5;
      case 'eksplorer':
        return completedCount >= 10;
      case 'pambasa':
        return attemptCount >= definition.threshold;
      default:
        // Unknown codes from a future content version stay locked rather than
        // being granted by accident.
        return false;
    }
  }
}

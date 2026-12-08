import 'package:drift/drift.dart';

import '../../database/app_database.dart';

part 'progress_dao.g.dart';

/// Local reading progress, bookmarks, collections and achievements.
///
/// All state a child accumulates lives here, so nothing depends on a
/// server and reinstall-safe behavior is a database concern, not a network one.
@DriftAccessor(tables: [
  StoryProgress,
  Bookmarks,
  Collections,
  CollectionStories,
  Achievements,
  UserAchievements,
  QuizAttempts,
])
class ProgressDao extends DatabaseAccessor<AppDatabase>
    with _$ProgressDaoMixin {
  ProgressDao(super.db);

  Future<List<StoryProgressData>> allProgress() async {
    final query = select(storyProgress);
    return query.get();
  }

  Future<StoryProgressData?> progressForStory(int storyId) async {
    final query = select(storyProgress)
      ..where((row) => row.storyId.equals(storyId));
    return query.getSingleOrNull();
  }

  /// Stories with recorded progress, most recently read first.
  ///
  /// Row id breaks ties so the order stays stable when two saves land in the
  /// same millisecond.
  Future<List<int>> recentlyReadStoryIds({int limit = 10}) async {
    final query = selectOnly(storyProgress)
      ..addColumns([storyProgress.storyId])
      ..orderBy([
        OrderingTerm.desc(storyProgress.lastReadAtMillis),
        OrderingTerm.desc(storyProgress.id),
      ])
      ..limit(limit);
    final rows = await query.get();
    return rows.map((row) => row.read(storyProgress.storyId)!).toList();
  }

  /// Upserts progress and stamps [completedAt] the first time a story is
  /// finished. Re-reading a completed story keeps the original completion
  /// date so achievements are not awarded twice.
  Future<void> saveProgress({
    required int storyId,
    required int currentPage,
    required int totalPages,
    required int totalReadingSeconds,
    double percentage = 0,
    bool markCompleted = false,
  }) async {
    return transaction(() async {
      final existing = await progressForStory(storyId);
      final nowMillis = DateTime.now().millisecondsSinceEpoch;
      // Viewing the last page restores position, but only an explicit finish
      // action earns completion. Existing completion dates remain intact.
      final isFinished =
          markCompleted && currentPage >= totalPages && totalPages > 0;

      // Updated explicitly rather than with `insertOnConflictUpdate`, which
      // resolves conflicts against the primary key rather than `storyId`.
      if (existing != null) {
        await (update(storyProgress)
              ..where((row) => row.storyId.equals(storyId)))
            .write(
          StoryProgressCompanion(
            currentPage: Value(currentPage),
            totalPages: Value(totalPages),
            percentage: Value(percentage),
            totalReadingSeconds: Value(
              existing.totalReadingSeconds + totalReadingSeconds,
            ),
            lastReadAtMillis: Value(nowMillis),
            completedAtMillis: Value(
              existing.completedAtMillis ?? (isFinished ? nowMillis : null),
            ),
          ),
        );
        return;
      }

      await into(storyProgress).insert(
        StoryProgressCompanion.insert(
          storyId: storyId,
          currentPage: Value(currentPage),
          totalPages: Value(totalPages),
          percentage: Value(percentage),
          totalReadingSeconds: Value(totalReadingSeconds),
          startedAtMillis: Value(nowMillis),
          lastReadAtMillis: Value(nowMillis),
          completedAtMillis: Value(isFinished ? nowMillis : null),
        ),
      );
    });
  }

  Future<void> toggleBookmark(int storyId) async {
    return transaction(() async {
      final existing = await (select(bookmarks)
            ..where((row) => row.storyId.equals(storyId)))
          .getSingleOrNull();

      if (existing != null) {
        await (delete(bookmarks)..where((row) => row.storyId.equals(storyId)))
            .go();
      } else {
        await into(bookmarks)
            .insert(BookmarksCompanion.insert(storyId: storyId));
      }
    });
  }

  Future<Set<int>> bookmarkedStoryIds() async {
    final rows = await select(bookmarks).get();
    return rows.map((row) => row.storyId).toSet();
  }

  Future<Collection> createCollection({
    required String name,
    String description = '',
    String emoji = '📚',
  }) async {
    return into(collections).insertReturning(
      CollectionsCompanion.insert(
        name: name,
        description: Value(description),
        emoji: Value(emoji),
      ),
    );
  }

  Future<void> deleteCollection(int collectionId) async {
    await (delete(collections)..where((row) => row.id.equals(collectionId)))
        .go();
  }

  Future<List<Collection>> listCollections() async {
    final query = select(collections)
      ..orderBy([(row) => OrderingTerm.desc(row.isSystem)]);
    return query.get();
  }

  Future<List<int>> storiesInCollection(int collectionId) async {
    final query = select(collectionStories)
      ..where((row) => row.collectionId.equals(collectionId))
      ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]);
    final rows = await query.get();
    return rows.map((row) => row.storyId).toList();
  }

  /// Adding a story twice is a no-op: the `(collection, story)` pair is unique.
  Future<void> addStoryToCollection({
    required int collectionId,
    required int storyId,
  }) async {
    final existing = await (select(collectionStories)
          ..where(
            (row) =>
                row.collectionId.equals(collectionId) &
                row.storyId.equals(storyId),
          ))
        .getSingleOrNull();
    if (existing != null) return;

    await into(collectionStories).insert(
      CollectionStoriesCompanion.insert(
        collectionId: collectionId,
        storyId: storyId,
      ),
    );
  }

  Future<void> removeStoryFromCollection({
    required int collectionId,
    required int storyId,
  }) async {
    await (delete(collectionStories)
          ..where(
            (row) =>
                row.collectionId.equals(collectionId) &
                row.storyId.equals(storyId),
          ))
        .go();
  }

  Future<void> recordQuizAttempt({
    required int storyId,
    required int score,
    required int totalQuestions,
  }) async {
    await into(quizAttempts).insert(
      QuizAttemptsCompanion.insert(
        storyId: storyId,
        score: score,
        totalQuestions: totalQuestions,
      ),
    );
  }

  Future<List<QuizAttempt>> quizAttemptsForStory(int storyId) async {
    final query = select(quizAttempts)
      ..where((row) => row.storyId.equals(storyId))
      ..orderBy([(row) => OrderingTerm.desc(row.attemptedAt)]);
    return query.get();
  }

  /// Aggregate reading activity used by the Profile stats.
  ///
  /// Returned as one record so the screen never has to count rows itself.
  Future<ReadingStatsRow> readingStats() async {
    final progressRows = await select(storyProgress).get();
    final attemptRows = await select(quizAttempts).get();

    final completed =
        progressRows.where((row) => row.completedAtMillis != null).length;
    final started = progressRows.length;
    final seconds = progressRows.fold<int>(
      0,
      (total, row) => total + row.totalReadingSeconds,
    );

    var scoreSum = 0;
    var questionTotal = 0;
    var best = 0.0;
    for (final attempt in attemptRows) {
      scoreSum += attempt.score;
      questionTotal += attempt.totalQuestions;
      if (attempt.totalQuestions > 0) {
        final fraction = attempt.score / attempt.totalQuestions;
        if (fraction > best) best = fraction;
      }
    }

    return ReadingStatsRow(
      completedStories: completed,
      startedStories: started,
      inProgressStories: started - completed,
      totalReadingSeconds: seconds,
      quizAttempts: attemptRows.length,
      averageQuizScore: questionTotal == 0 ? 0 : scoreSum / questionTotal,
      bestQuizScore: best,
    );
  }

  /// Achievements the child has already earned.
  Future<Set<String>> unlockedAchievementCodes() async {
    final query = select(userAchievements).join([
      innerJoin(achievements,
          achievements.id.equalsExp(userAchievements.achievementId)),
    ]);
    final rows = await query.get();
    return rows.map((row) => row.readTable(achievements).code).toSet();
  }

  /// Unlocking is idempotent: an earned achievement keeps its original date
  /// and is never granted twice.
  Future<void> unlockAchievement(int achievementId) async {
    final existing = await (select(userAchievements)
          ..where((row) => row.achievementId.equals(achievementId)))
        .getSingleOrNull();
    if (existing != null) return;

    await into(userAchievements).insert(
      UserAchievementsCompanion.insert(
        achievementId: achievementId,
        unlockedAt: Value(DateTime.now()),
      ),
    );
  }
}

/// Aggregate reading activity for the Profile tab.
class ReadingStatsRow {
  const ReadingStatsRow({
    required this.completedStories,
    required this.startedStories,
    required this.inProgressStories,
    required this.totalReadingSeconds,
    required this.quizAttempts,
    required this.averageQuizScore,
    required this.bestQuizScore,
  });

  final int completedStories;
  final int startedStories;
  final int inProgressStories;
  final int totalReadingSeconds;
  final int quizAttempts;

  /// Average of `score / totalQuestions` as a 0..1 fraction.
  final double averageQuizScore;
  final double bestQuizScore;

  int get totalReadingMinutes => totalReadingSeconds ~/ 60;
}

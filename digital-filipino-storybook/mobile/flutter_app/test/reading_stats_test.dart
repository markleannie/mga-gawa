import 'package:flutter_test/flutter_test.dart';

import 'package:digital_filipino_storybook/core/achievements/achievement_service.dart';
import 'package:digital_filipino_storybook/core/content/content_seeder.dart';
import 'package:digital_filipino_storybook/core/database/daos/progress_dao.dart';
import 'package:digital_filipino_storybook/features/profile/providers/profile_provider.dart';
import 'package:digital_filipino_storybook/features/stories/data/local_story_repository.dart';

import 'helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestDatabase db;

  setUp(() async {
    db = await TestDatabase.openTestDatabase();
    await ContentSeeder(database: db.database).seedIfNeeded();
  });
  tearDown(() => db.close());

  test('reading stats start empty on a fresh install', () async {
    final repository = LocalStoryRepository(database: db.database);

    final stats = await repository.fetchStats();

    expect(stats.completedStories, 0);
    expect(stats.inProgressStories, 0);
    expect(stats.totalReadingMinutes, 0);
    expect(stats.quizAttempts, 0);
    expect(stats.averageQuizPercent, 0);
  });

  test('reading stats count finished and unfinished stories separately',
      () async {
    final repository = LocalStoryRepository(database: db.database);
    final stories = await repository.fetchStories();

    // Halfway through page 3 of 5.
    await repository.updateProgress(
      storyId: stories[0].id,
      lastPage: 3,
      totalPages: 5,
      secondsRead: 45,
      completion: 0.6,
    );
    // Explicitly finished after reading the final page.
    await repository.updateProgress(
      storyId: stories[1].id,
      lastPage: 5,
      totalPages: 5,
      secondsRead: 60,
      completion: 1,
      markCompleted: true,
    );

    final stats = await repository.fetchStats();

    expect(stats.completedStories, 1);
    expect(stats.inProgressStories, 1);
    expect(stats.totalReadingMinutes, 1);
  });

  test('average quiz score is a percentage across answered questions',
      () async {
    final repository = LocalStoryRepository(database: db.database);
    final stories = await repository.fetchStories();

    await repository.recordQuizAttempt(
      storyId: stories[0].id,
      score: 2,
      totalQuestions: 4,
    );
    await repository.recordQuizAttempt(
      storyId: stories[0].id,
      score: 1,
      totalQuestions: 4,
    );

    final stats = await repository.fetchStats();

    expect(stats.quizAttempts, 2);
    // 3 correct out of 8 questions.
    expect(stats.averageQuizPercent, 38);
    expect(stats.bestQuizPercent, 50);
  });

  group('ProfileProvider', () {
    test('loads real totals and achievement state from the database', () async {
      final repository = LocalStoryRepository(database: db.database);
      final achievementService =
          AchievementService(LocalAchievementRepository(db.database));
      final stories = await repository.fetchStories();

      await repository.updateProgress(
        storyId: stories[0].id,
        lastPage: 5,
        totalPages: 5,
        secondsRead: 30,
        completion: 1,
        markCompleted: true,
      );

      final provider = ProfileProvider(
        repository: repository,
        achievementService: achievementService,
      );
      await provider.load();

      expect(provider.stats.completedStories, 1);
      expect(provider.achievements, hasLength(5));
      expect(provider.unlockedCount, 0);
      expect(provider.nextGoal?.code, 'unang_kuwento');
      expect(provider.unlockRatio, 0);
    });

    test('evaluateAchievements unlocks what the activity earned', () async {
      final repository = LocalStoryRepository(database: db.database);
      final achievementService =
          AchievementService(LocalAchievementRepository(db.database));
      final stories = await repository.fetchStories();

      await repository.updateProgress(
        storyId: stories[0].id,
        lastPage: 5,
        totalPages: 5,
        secondsRead: 30,
        completion: 1,
        markCompleted: true,
      );

      final provider = ProfileProvider(
        repository: repository,
        achievementService: achievementService,
      );
      await provider.evaluateAchievements();

      expect(provider.unlockedCount, 1);
      expect(provider.nextGoal?.code, 'tatlong_kuwento');
    });
  });

  test('ProgressDao stats ignore stories that were only opened', () async {
    final progressDao = ProgressDao(db.database);
    final stories = await db.database.select(db.database.stories).get();

    await progressDao.saveProgress(
      storyId: stories.first.id,
      currentPage: 1,
      totalPages: 5,
      percentage: 0.2,
      totalReadingSeconds: 5,
    );

    final stats = await progressDao.readingStats();

    expect(stats.startedStories, 1);
    expect(stats.completedStories, 0);
    expect(stats.inProgressStories, 1);
  });
}

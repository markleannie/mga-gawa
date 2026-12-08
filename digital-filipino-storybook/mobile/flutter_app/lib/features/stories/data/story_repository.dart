import 'package:digital_filipino_storybook/features/stories/models/story.dart';

import '../../../core/database/app_database.dart' as db;

/// Contract for story access, so providers can be tested without a database.
///
/// Today the only implementation reads from SQLite. A future remote
/// implementation can satisfy this same interface without the presentation
/// layer changing.
abstract class StoryRepository {
  Future<List<Story>> fetchStories({
    String? search,
    String? categorySlug,
    bool? featuredOnly,
    int? limit,
  });

  Future<Story?> fetchStoryById(int id);

  Future<List<QuizQuestion>> fetchQuiz(int storyId);

  Future<List<CategorySummary>> fetchCategories();

  /// Stories with recorded progress, most recently read first.
  Future<List<Story>> fetchContinueReading({int limit});

  Future<List<ReadingProgress>> fetchProgress();

  Future<ReadingProgress?> progressForStory(int storyId);

  /// Records the reading position. [completion] is a 0..1 fraction.
  Future<void> updateProgress({
    required int storyId,
    required int lastPage,
    required int totalPages,
    int secondsRead,
    double completion,
    bool markCompleted = false,
  });

  Future<void> toggleBookmark(int storyId);

  Future<Set<int>> bookmarkedStoryIds();

  Future<void> recordQuizAttempt({
    required int storyId,
    required int score,
    required int totalQuestions,
  });

  Future<Set<String>> unlockedAchievementCodes();

  /// Aggregate reading activity shown on the Profile tab.
  Future<ReadingStats> fetchStats();

  Future<List<db.Collection>> fetchCollections();

  Future<db.Collection> createCollection({
    required String name,
    String description,
    String emoji,
  });

  Future<void> deleteCollection(int collectionId);

  Future<List<int>> storiesInCollection(int collectionId);

  Future<void> addStoryToCollection({
    required int collectionId,
    required int storyId,
  });

  Future<void> removeStoryFromCollection({
    required int collectionId,
    required int storyId,
  });

  Future<void> close();
}

/// Category with its story count, used by the Discover filters.
class CategorySummary {
  const CategorySummary({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.storyCount,
  });

  final int id;
  final String slug;
  final String name;
  final String description;
  final int storyCount;
}

/// Reading activity totals for the Profile tab.
class ReadingStats {
  const ReadingStats({
    required this.completedStories,
    required this.inProgressStories,
    required this.totalReadingMinutes,
    required this.quizAttempts,
    required this.averageQuizScore,
    required this.bestQuizScore,
  });

  const ReadingStats.empty()
      : completedStories = 0,
        inProgressStories = 0,
        totalReadingMinutes = 0,
        quizAttempts = 0,
        averageQuizScore = 0,
        bestQuizScore = 0;

  final int completedStories;
  final int inProgressStories;
  final int totalReadingMinutes;
  final int quizAttempts;

  /// 0..1 fraction across every answered question.
  final double averageQuizScore;
  final double bestQuizScore;

  int get averageQuizPercent => (averageQuizScore * 100).round();
  int get bestQuizPercent => (bestQuizScore * 100).round();
}

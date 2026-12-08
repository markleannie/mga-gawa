// Generated drift row classes are namespaced so domain models keep readable
// names (`Story`, `StoryPage`, `VocabularyWord`) without collisions.
import '../../../core/database/app_database.dart' as db;
import '../../../core/database/daos/progress_dao.dart' as pdao;
import '../../../core/database/daos/story_dao.dart' as sdao;
import '../models/story.dart';
import 'story_repository.dart';

/// SQLite-backed story access.
///
/// Every read is served from the local database, so the app is fully usable
/// with no connectivity.
class LocalStoryRepository implements StoryRepository {
  LocalStoryRepository({db.AppDatabase? database})
      : _db = database ?? db.AppDatabase();

  final db.AppDatabase _db;

  // DAOs are created lazily so an injected database is never bypassed and no
  // extra connection is opened for repositories that are only partly used.
  late final sdao.StoryDao _storyDao = sdao.StoryDao(_db);
  late final pdao.ProgressDao _progressDao = pdao.ProgressDao(_db);

  @override
  Future<List<Story>> fetchStories({
    String? search,
    String? categorySlug,
    bool? featuredOnly,
    int? limit,
  }) async {
    final rows = await _storyDao.listStories(
      search: search,
      categorySlug: categorySlug,
      featuredOnly: featuredOnly,
      limit: limit,
    );
    return rows.map(_toStory).toList();
  }

  @override
  Future<Story?> fetchStoryById(int id) async {
    final summary = await _storyDao.findStoryById(id);
    if (summary == null) return null;

    final pages = await _storyDao.pagesForStory(id);
    final vocabulary = await _storyDao.vocabularyForStory(id);

    return _toStory(summary).copyWith(
      pages: pages
          .map(
            (page) => StoryPage(
              pageNumber: page.pageNumber,
              title: page.title,
              content: page.content,
              illustrationAsset: page.illustrationAsset,
              narrationAsset: page.narrationAsset,
            ),
          )
          .toList(),
      vocabularyWords: vocabulary
          .map(
            (link) => VocabularyWord(
              id: link.word.id,
              word: link.word.word,
              translation: link.word.translation,
              definition: link.word.definition,
              exampleSentence: link.word.exampleSentence,
              hasNarration: link.word.hasNarration,
              pageNumber: link.pageNumber,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<List<QuizQuestion>> fetchQuiz(int storyId) async {
    final rows = await _storyDao.quizForStory(storyId);
    return rows
        .map(
          (row) => QuizQuestion(
            id: row.id,
            prompt: row.prompt,
            options: row.options,
            correctIndex: row.correctIndex,
            explanation: row.explanation,
          ),
        )
        .toList();
  }

  @override
  Future<List<CategorySummary>> fetchCategories() async {
    final rows = await _storyDao.listCategories();
    final counts = await _storyDao.storyCountsByCategory();
    return rows
        .map(
          (category) => CategorySummary(
            id: category.id,
            slug: category.slug,
            name: category.name,
            description: category.description,
            storyCount: counts[category.id] ?? 0,
          ),
        )
        .toList();
  }

  @override
  Future<List<Story>> fetchContinueReading({int limit = 5}) async {
    final ids = await _progressDao.recentlyReadStoryIds(limit: limit);
    final stories = <Story>[];
    for (final id in ids) {
      final story = await fetchStoryById(id);
      if (story != null) stories.add(story);
    }
    return stories;
  }

  @override
  Future<List<ReadingProgress>> fetchProgress() async {
    final rows = await _progressDao.allProgress();
    return rows.map(_toReadingProgress).toList();
  }

  @override
  Future<ReadingProgress?> progressForStory(int storyId) async {
    final row = await _progressDao.progressForStory(storyId);
    if (row == null) return null;

    return _toReadingProgress(row);
  }

  @override
  Future<void> updateProgress({
    required int storyId,
    required int lastPage,
    required int totalPages,
    int secondsRead = 0,
    double completion = 0,
    bool markCompleted = false,
  }) async {
    await _progressDao.saveProgress(
      storyId: storyId,
      currentPage: lastPage,
      totalPages: totalPages,
      totalReadingSeconds: secondsRead,
      percentage: completion,
      markCompleted: markCompleted,
    );
  }

  @override
  Future<void> toggleBookmark(int storyId) =>
      _progressDao.toggleBookmark(storyId);

  @override
  Future<Set<int>> bookmarkedStoryIds() => _progressDao.bookmarkedStoryIds();

  @override
  Future<void> recordQuizAttempt({
    required int storyId,
    required int score,
    required int totalQuestions,
  }) =>
      _progressDao.recordQuizAttempt(
        storyId: storyId,
        score: score,
        totalQuestions: totalQuestions,
      );

  @override
  Future<Set<String>> unlockedAchievementCodes() =>
      _progressDao.unlockedAchievementCodes();

  @override
  Future<ReadingStats> fetchStats() async {
    final row = await _progressDao.readingStats();
    return ReadingStats(
      completedStories: row.completedStories,
      inProgressStories: row.inProgressStories,
      totalReadingMinutes: row.totalReadingMinutes,
      quizAttempts: row.quizAttempts,
      averageQuizScore: row.averageQuizScore,
      bestQuizScore: row.bestQuizScore,
    );
  }

  @override
  Future<List<db.Collection>> fetchCollections() =>
      _progressDao.listCollections();

  @override
  Future<db.Collection> createCollection({
    required String name,
    String description = '',
    String emoji = '📚',
  }) =>
      _progressDao.createCollection(
        name: name,
        description: description,
        emoji: emoji,
      );

  @override
  Future<void> deleteCollection(int collectionId) =>
      _progressDao.deleteCollection(collectionId);

  @override
  Future<List<int>> storiesInCollection(int collectionId) =>
      _progressDao.storiesInCollection(collectionId);

  @override
  Future<void> removeStoryFromCollection({
    required int collectionId,
    required int storyId,
  }) =>
      _progressDao.removeStoryFromCollection(
        collectionId: collectionId,
        storyId: storyId,
      );

  @override
  Future<void> addStoryToCollection({
    required int collectionId,
    required int storyId,
  }) =>
      _progressDao.addStoryToCollection(
        collectionId: collectionId,
        storyId: storyId,
      );

  @override
  Future<void> close() => _db.close();

  ReadingProgress _toReadingProgress(db.StoryProgressData row) {
    return ReadingProgress(
      storyId: row.storyId,
      currentPage: row.currentPage,
      totalPages: row.totalPages,
      percentage: row.percentage,
      totalReadingSeconds: row.totalReadingSeconds,
      lastReadAt: row.lastReadAtMillis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.lastReadAtMillis!),
      completedAt: row.completedAtMillis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.completedAtMillis!),
    );
  }

  Story _toStory(sdao.StorySummaryRow row) {
    final story = row.story;
    return Story(
      id: story.id,
      title: story.title,
      slug: story.slug,
      description: story.description,
      coverAsset: story.coverAsset ?? '',
      author: row.authorName,
      category: row.categoryName,
      language: row.languageCode,
      difficulty: story.difficulty,
      minAge: story.minAge,
      maxAge: story.maxAge,
      estimatedReadingMinutes: story.readingMinutes,
      isFeatured: story.isFeatured,
      readCount: story.popularity,
      averageRating: story.averageRating,
    );
  }
}

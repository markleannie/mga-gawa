import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:sqlite3/open.dart';

import 'package:digital_filipino_storybook/core/database/app_database.dart';
import 'package:digital_filipino_storybook/features/stories/data/story_repository.dart';
// Drift generates row classes that share names with the domain models, so the
// domain library is imported with a prefix here.
import 'package:digital_filipino_storybook/features/stories/models/story.dart'
    as domain;

/// Fake used to verify provider behavior without touching SQLite.
///
/// It holds real in-memory state so providers exercise the same sequences they
/// would in the app: filtering, bookmark toggles, and collection edits.
class FakeStoryRepository implements StoryRepository {
  FakeStoryRepository({
    List<domain.Story> stories = const [],
    List<domain.ReadingProgress> progress = const [],
    List<CategorySummary> categories = const [],
    List<Collection> collections = const [],
    Map<int, List<int>> collectionStories = const {},
  })  : stories = List<domain.Story>.of(stories),
        progress = List<domain.ReadingProgress>.of(progress),
        categories = List<CategorySummary>.of(categories),
        collections = List<Collection>.of(collections),
        _collectionStories = {
          for (final entry in collectionStories.entries)
            entry.key: List<int>.of(entry.value),
        };

  final List<domain.Story> stories;
  final List<domain.ReadingProgress> progress;
  final List<CategorySummary> categories;
  final List<Collection> collections;
  final Map<int, List<int>> _collectionStories;
  final Set<int> bookmarks = {};

  /// Recorded quiz attempts, used to derive the Profile stats.
  final List<({int storyId, int score, int totalQuestions})> quizAttempts = [];

  /// Every [updateProgress] call, so tests can assert what was persisted.
  final List<({int storyId, int page, double completion})> savedProgress = [];

  int nextCollectionId = 1;

  @override
  Future<List<domain.Story>> fetchStories({
    String? search,
    String? categorySlug,
    bool? featuredOnly,
    int? limit,
  }) async {
    var result = stories;

    final query = search?.trim().toLowerCase();
    if (query != null && query.isNotEmpty) {
      result = result
          .where(
            (story) =>
                story.title.toLowerCase().contains(query) ||
                story.author.toLowerCase().contains(query) ||
                story.category.toLowerCase().contains(query),
          )
          .toList();
    }

    if (categorySlug != null) {
      result = result
          .where(
            (story) =>
                story.category.toLowerCase() == categorySlug.toLowerCase(),
          )
          .toList();
    }

    if (featuredOnly == true) {
      result = result.where((story) => story.isFeatured).toList();
    }

    return limit != null ? result.take(limit).toList() : result;
  }

  @override
  Future<domain.Story?> fetchStoryById(int id) async {
    for (final story in stories) {
      if (story.id == id) return story;
    }
    return null;
  }

  @override
  Future<List<domain.QuizQuestion>> fetchQuiz(int storyId) async => const [];

  @override
  Future<List<CategorySummary>> fetchCategories() async => categories;

  @override
  Future<List<domain.Story>> fetchContinueReading({int limit = 5}) async {
    final started = progress.map((entry) => entry.storyId).toSet();
    return stories
        .where((story) => started.contains(story.id))
        .take(limit)
        .toList();
  }

  @override
  Future<List<domain.ReadingProgress>> fetchProgress() async => progress;

  @override
  Future<domain.ReadingProgress?> progressForStory(int storyId) async {
    for (final entry in progress) {
      if (entry.storyId == storyId) return entry;
    }
    return null;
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
    savedProgress.add(
      (storyId: storyId, page: lastPage, completion: completion),
    );
    final existing = await progressForStory(storyId);
    progress.removeWhere((entry) => entry.storyId == storyId);
    progress.add(
      domain.ReadingProgress(
        storyId: storyId,
        currentPage: lastPage,
        totalPages: totalPages,
        percentage: completion,
        totalReadingSeconds: (existing?.totalReadingSeconds ?? 0) + secondsRead,
        lastReadAt: DateTime.now(),
        completedAt: existing?.completedAt ??
            (markCompleted && lastPage >= totalPages && totalPages > 0
                ? DateTime.now()
                : null),
      ),
    );
  }

  @override
  Future<void> toggleBookmark(int storyId) async {
    if (!bookmarks.remove(storyId)) {
      bookmarks.add(storyId);
    }
  }

  @override
  Future<Set<int>> bookmarkedStoryIds() async => Set<int>.of(bookmarks);

  @override
  Future<void> recordQuizAttempt({
    required int storyId,
    required int score,
    required int totalQuestions,
  }) async {
    quizAttempts.add(
      (storyId: storyId, score: score, totalQuestions: totalQuestions),
    );
  }

  @override
  Future<Set<String>> unlockedAchievementCodes() async => const {};

  @override
  Future<ReadingStats> fetchStats() async {
    final completed = progress.where((entry) => entry.isCompleted).length;
    final seconds = progress.fold<int>(
        0, (total, entry) => total + entry.totalReadingSeconds);
    return ReadingStats(
      completedStories: completed,
      inProgressStories: progress.length - completed,
      totalReadingMinutes: seconds ~/ 60,
      quizAttempts: quizAttempts.length,
      averageQuizScore: 0,
      bestQuizScore: 0,
    );
  }

  @override
  Future<List<Collection>> fetchCollections() async => collections;

  @override
  Future<Collection> createCollection({
    required String name,
    String description = '',
    String emoji = '📚',
  }) async {
    final created = Collection(
      id: nextCollectionId++,
      name: name,
      description: description,
      emoji: emoji,
      isSystem: false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    );
    collections.add(created);
    _collectionStories[created.id] = [];
    return created;
  }

  @override
  Future<void> deleteCollection(int collectionId) async {
    collections.removeWhere((collection) => collection.id == collectionId);
    _collectionStories.remove(collectionId);
  }

  @override
  Future<List<int>> storiesInCollection(int collectionId) async =>
      List<int>.of(_collectionStories[collectionId] ?? const []);

  @override
  Future<void> addStoryToCollection({
    required int collectionId,
    required int storyId,
  }) async {
    final ids = _collectionStories.putIfAbsent(collectionId, () => []);
    if (!ids.contains(storyId)) ids.add(storyId);
  }

  @override
  Future<void> removeStoryFromCollection({
    required int collectionId,
    required int storyId,
  }) async {
    _collectionStories[collectionId]?.remove(storyId);
  }

  @override
  Future<void> close() async {}
}

/// In-memory database for DAO, seeder and repository tests.
///
/// Uses a real SQLite instance so schema, cascades and pragmas behave the
/// same way they do on device.
class TestDatabase {
  TestDatabase._(this.database);

  final AppDatabase database;

  static Future<TestDatabase> openTestDatabase() async {
    configureTestSqlite();
    return TestDatabase._(AppDatabase.forTesting(NativeDatabase.memory()));
  }

  Future<void> close() => database.close();
}

/// Points the FFI loader at a SQLite library that exists on the host.
///
/// Desktop CI images ship `libsqlite3.so.0` but not the unversioned symlink
/// that `sqlite3_flutter_libs` installs on device.
void configureTestSqlite() {
  open.overrideFor(OperatingSystem.linux, () {
    return DynamicLibrary.open('libsqlite3.so.0');
  });
}

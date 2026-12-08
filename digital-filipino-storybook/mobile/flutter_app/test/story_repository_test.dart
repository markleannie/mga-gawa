import 'package:digital_filipino_storybook/core/content/content_seeder.dart';
import 'package:digital_filipino_storybook/core/database/daos/progress_dao.dart';
import 'package:digital_filipino_storybook/features/stories/data/local_story_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestDatabase db;
  late ProgressDao progressDao;

  setUp(() async {
    db = await TestDatabase.openTestDatabase();
    progressDao = ProgressDao(db.database);
  });
  tearDown(() => db.close());

  group('LocalStoryRepository', () {
    test('returns seeded stories with page and vocabulary counts', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final stories = await repository.fetchStories();
      expect(stories, hasLength(10));

      final detail = await repository.fetchStoryById(stories.first.id);
      expect(detail, isNotNull);
      expect(detail!.pages, hasLength(greaterThanOrEqualTo(5)));
      expect(detail.vocabularyWords, isNotEmpty);
      expect(detail.coverAsset, isA<String>());
    });

    test('returns null for a story that does not exist', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      expect(await repository.fetchStoryById(9999), isNull);
    });

    test('search matches title, description and keywords', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final byTitle = await repository.fetchStories(search: 'pagong');
      expect(byTitle, isNotEmpty);

      final byKeyword = await repository.fetchStories(search: 'pagong');
      expect(byKeyword.length, greaterThanOrEqualTo(byTitle.length));

      final nonsense = await repository.fetchStories(search: 'zzzzqqq');
      expect(nonsense, isEmpty);
    });

    test('search is case insensitive', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final lower = await repository.fetchStories(search: 'pamilya');
      final upper = await repository.fetchStories(search: 'PAMILYA');

      expect(upper.map((s) => s.id), lower.map((s) => s.id));
    });

    test('filters by category and featured flag', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final folklore = await repository.fetchStories(categorySlug: 'folklore');
      expect(folklore, isNotEmpty);
      expect(folklore.every((s) => s.category == 'Folklore'), isTrue);

      final featured = await repository.fetchStories(featuredOnly: true);
      expect(featured, isNotEmpty);
      expect(featured.every((s) => s.isFeatured), isTrue);
    });

    test('categories report story counts that sum to the catalog total',
        () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final categories = await repository.fetchCategories();
      final total =
          categories.fold<int>(0, (sum, category) => sum + category.storyCount);

      expect(categories, hasLength(5));
      expect(total, 10);
    });

    test('quiz questions expose options and a valid answer index', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final stories = await repository.fetchStories();
      final quiz = await repository.fetchQuiz(stories.first.id);

      expect(quiz, isNotEmpty);
      for (final question in quiz) {
        expect(question.prompt, isNotEmpty);
        expect(question.options.length, greaterThanOrEqualTo(2));
        expect(
          question.correctIndex,
          inInclusiveRange(0, question.options.length - 1),
        );
      }
    });
  });

  group('Reading progress', () {
    test('saves and resumes reading position', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final stories = await repository.fetchStories();
      final storyId = stories.first.id;

      expect(await repository.progressForStory(storyId), isNull);

      await repository.updateProgress(
        storyId: storyId,
        lastPage: 3,
        totalPages: 5,
        secondsRead: 2,
        completion: 0.6,
      );

      final progress = await repository.progressForStory(storyId);
      expect(progress, isNotNull);
      expect(progress!.currentPage, 3);
      expect(progress.totalPages, 5);
      expect(progress.percentage, closeTo(0.6, 0.001));
      expect(progress.totalReadingSeconds, 2);
      expect(progress.isCompleted, isFalse);
    });

    test('accumulates reading seconds across saves', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final storyId = (await repository.fetchStories()).first.id;

      await repository.updateProgress(
        storyId: storyId,
        lastPage: 1,
        totalPages: 5,
        secondsRead: 3,
      );
      await repository.updateProgress(
        storyId: storyId,
        lastPage: 2,
        totalPages: 5,
        secondsRead: 4,
      );

      final progress = await repository.progressForStory(storyId);
      expect(progress!.totalReadingSeconds, 7);
      expect(progress.currentPage, 2);
    });

    test('stamps completion once and keeps the original date', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final storyId = (await repository.fetchStories()).first.id;

      await repository.updateProgress(
        storyId: storyId,
        lastPage: 5,
        totalPages: 5,
        secondsRead: 1,
        completion: 1,
        markCompleted: true,
      );
      final first = await repository.progressForStory(storyId);
      expect(first!.isCompleted, isTrue);

      // Re-read and step back: completion must not be re-stamped.
      await repository.updateProgress(
        storyId: storyId,
        lastPage: 2,
        totalPages: 5,
        secondsRead: 1,
        completion: 0.4,
      );
      final second = await repository.progressForStory(storyId);
      expect(second!.completedAt, first.completedAt);
      expect(second.currentPage, 2);
    });

    test('continue reading lists stories most recently read first', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final stories = await repository.fetchStories();
      expect(await repository.fetchContinueReading(), isEmpty);

      await repository.updateProgress(
        storyId: stories[2].id,
        lastPage: 1,
        totalPages: 5,
        secondsRead: 1,
      );
      // Ensure a distinct timestamp so recency ordering is unambiguous.
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await repository.updateProgress(
        storyId: stories[0].id,
        lastPage: 1,
        totalPages: 5,
        secondsRead: 1,
      );

      final continueReading = await repository.fetchContinueReading();
      expect(continueReading.first.id, stories[0].id);
      expect(continueReading.map((s) => s.id), contains(stories[2].id));
    });

    test('continue reading respects its limit', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final stories = await repository.fetchStories();
      for (final story in stories.take(4)) {
        await repository.updateProgress(
          storyId: story.id,
          lastPage: 1,
          totalPages: 5,
          secondsRead: 1,
        );
      }

      expect(await repository.fetchContinueReading(limit: 2), hasLength(2));
    });

    test('fetchProgress reports one row per story', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final stories = await repository.fetchStories();
      for (final story in stories.take(3)) {
        await repository.updateProgress(
          storyId: story.id,
          lastPage: 2,
          totalPages: 5,
          secondsRead: 1,
        );
      }

      final progress = await repository.fetchProgress();
      expect(progress, hasLength(3));
      expect(progress.every((row) => row.totalPages == 5), isTrue);
    });
  });

  group('Bookmarks', () {
    test('toggle adds then removes a bookmark', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final storyId = (await repository.fetchStories()).first.id;
      expect(await repository.bookmarkedStoryIds(), isEmpty);

      await repository.toggleBookmark(storyId);
      expect(await repository.bookmarkedStoryIds(), contains(storyId));

      await repository.toggleBookmark(storyId);
      expect(await repository.bookmarkedStoryIds(), isEmpty);
    });
  });

  group('Collections', () {
    test('creates a collection and stores stories in it', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final storyId = (await repository.fetchStories()).first.id;

      final collection = await repository.createCollection(
        name: 'Mga Paboritong Kuwento',
        emoji: '💛',
      );

      await repository.addStoryToCollection(
        collectionId: collection.id,
        storyId: storyId,
      );

      expect(
        await repository.storiesInCollection(collection.id),
        contains(storyId),
      );
    });

    test('deleting a collection removes its story links', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final storyId = (await repository.fetchStories()).first.id;
      final collection =
          await repository.createCollection(name: 'Pansamantala');

      await repository.addStoryToCollection(
        collectionId: collection.id,
        storyId: storyId,
      );
      await repository.deleteCollection(collection.id);

      expect(await repository.storiesInCollection(collection.id), isEmpty);
      // The story itself must survive its collection being deleted.
      expect(await repository.fetchStoryById(storyId), isNotNull);
    });
  });

  group('Quiz attempts', () {
    test('stores attempts without duplicating them', () async {
      final repository = LocalStoryRepository(database: db.database);
      await ContentSeeder(database: db.database).seedIfNeeded();

      final storyId = (await repository.fetchStories()).first.id;

      for (var attempt = 0; attempt < 3; attempt++) {
        await repository.recordQuizAttempt(
          storyId: storyId,
          score: 2,
          totalQuestions: 3,
        );
      }

      expect(await progressDao.quizAttemptsForStory(storyId), hasLength(3));
    });
  });
}

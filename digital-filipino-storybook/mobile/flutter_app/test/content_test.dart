import 'package:digital_filipino_storybook/core/content/content_loader.dart';
import 'package:digital_filipino_storybook/core/content/content_seeder.dart';
import 'package:digital_filipino_storybook/core/database/app_database.dart';
import 'package:digital_filipino_storybook/core/database/daos/progress_dao.dart';
import 'package:digital_filipino_storybook/core/database/daos/story_dao.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ContentLoader', () {
    test('parses the bundled manifest', () async {
      final manifest = await const ContentLoader().loadManifest();

      expect(manifest.version, greaterThan(0));
      expect(manifest.storyPackages, hasLength(10));
      expect(
        manifest.categories.map((category) => category.slug),
        containsAll(<String>['folklore', 'pamilya', 'kalikasan']),
      );
      expect(manifest.languages.single.code, 'fil');
      expect(manifest.languages.single.isDefault, isTrue);
    });

    test('every story in the manifest loads with usable content', () async {
      const loader = ContentLoader();
      final manifest = await loader.loadManifest();
      final stories = await loader.loadStories(manifest.storyPackages);

      expect(stories, hasLength(manifest.storyPackages.length));

      for (final story in stories) {
        expect(story.slug, isNotEmpty, reason: story.packageId);
        expect(story.title, isNotEmpty, reason: story.packageId);
        expect(story.pages.length, greaterThanOrEqualTo(5),
            reason: story.packageId);
        expect(story.vocabulary, isNotEmpty, reason: story.packageId);
        expect(story.quiz, isNotNull, reason: story.packageId);
        expect(story.quiz!.questions, isNotEmpty, reason: story.packageId);
      }
    });

    test('story slugs are unique', () async {
      const loader = ContentLoader();
      final manifest = await loader.loadManifest();
      final stories = await loader.loadStories(manifest.storyPackages);

      final slugs = stories.map((story) => story.slug).toList();
      expect(slugs.toSet(), hasLength(slugs.length));
    });
  });

  group('ContentSeeder', () {
    late AppDatabase db;
    late StoryDao storyDao;
    late ProgressDao progressDao;

    setUp(() async {
      db = (await TestDatabase.openTestDatabase()).database;
      storyDao = StoryDao(db);
      progressDao = ProgressDao(db);
    });

    tearDown(() async => db.close());

    test('seeds stories, pages, vocabulary and quizzes', () async {
      final seeded = await ContentSeeder(database: db).seedIfNeeded();

      expect(seeded, isTrue);

      final stories = await storyDao.listStories();
      expect(stories, hasLength(10));

      final storyId = stories.first.story.id;
      expect(await storyDao.findStoryById(storyId), isNotNull);

      expect(await storyDao.pagesForStory(storyId),
          hasLength(greaterThanOrEqualTo(5)));
      expect(await storyDao.vocabularyForStory(storyId), isNotEmpty);

      final quiz = await storyDao.quizForStory(storyId);
      expect(quiz, isNotEmpty);
      for (final question in quiz) {
        expect(question.options.length, greaterThanOrEqualTo(2));
        expect(
          question.correctIndex,
          inInclusiveRange(0, question.options.length - 1),
        );
      }
    });

    test('seeds categories with story counts', () async {
      await ContentSeeder(database: db).seedIfNeeded();

      final categories = await storyDao.listCategories();
      expect(categories, hasLength(5));

      final counts = await storyDao.storyCountsByCategory();
      expect(counts.values.reduce((a, b) => a + b), 10);
    });

    test('seeding twice does not duplicate rows', () async {
      final seeder = ContentSeeder(database: db);

      expect(await seeder.seedIfNeeded(), isTrue);
      expect(await seeder.seedIfNeeded(), isFalse);

      expect(await storyDao.listStories(), hasLength(10));
    });

    test('re-seeding preserves reading progress', () async {
      final seeder = ContentSeeder(database: db);
      await seeder.seedIfNeeded();

      final storyId = (await storyDao.listStories()).first.story.id;
      await progressDao.saveProgress(
        storyId: storyId,
        currentPage: 3,
        totalPages: 5,
        totalReadingSeconds: 12,
        percentage: 0.6,
      );

      await seeder.seedIfNeeded();

      final saved = await progressDao.progressForStory(storyId);
      expect(saved, isNotNull);
      expect(saved!.currentPage, 3);
      expect(saved.totalReadingSeconds, 12);
    });

    test('re-seeding replaces stale pages instead of appending', () async {
      final seeder = ContentSeeder(database: db);
      await seeder.seedIfNeeded();

      final storyId = (await storyDao.listStories()).first.story.id;
      final before = await storyDao.pagesForStory(storyId);

      // Simulate a content revision by deleting one page then re-seeding.
      await (db.delete(db.storyPages)
            ..where((page) => page.storyId.equals(storyId)))
          .go();
      expect(await storyDao.pagesForStory(storyId), isEmpty);

      await seeder.seedIfNeeded(force: true);

      final after = await storyDao.pagesForStory(storyId);
      expect(after, hasLength(before.length));
    });
  });
}

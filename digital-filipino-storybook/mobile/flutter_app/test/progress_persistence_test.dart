import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digital_filipino_storybook/core/content/content_seeder.dart';
import 'package:digital_filipino_storybook/core/content/content_loader.dart';
import 'package:digital_filipino_storybook/core/database/app_database.dart';
import 'package:digital_filipino_storybook/features/progress/providers/progress_provider.dart';
import 'package:digital_filipino_storybook/features/stories/data/local_story_repository.dart';
import 'helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestDatabase storage;
  late LocalStoryRepository repository;
  late int storyId;
  setUp(() async {
    storage = await TestDatabase.openTestDatabase();
    await ContentSeeder(database: storage.database).seedIfNeeded();
    repository = LocalStoryRepository(database: storage.database);
    storyId = (await repository.fetchStories()).first.id;
  });
  tearDown(() => storage.close());

  test(
      'last-page position remains unfinished until explicit completion; rereads preserve completion',
      () async {
    await repository.updateProgress(
        storyId: storyId,
        lastPage: 5,
        totalPages: 5,
        secondsRead: 3,
        completion: 1);
    expect((await repository.progressForStory(storyId))!.isCompleted, isFalse);
    expect((await repository.fetchStats()).inProgressStories, 1);
    await repository.updateProgress(
        storyId: storyId,
        lastPage: 5,
        totalPages: 5,
        secondsRead: 5,
        completion: 1,
        markCompleted: true);
    final completed = (await repository.progressForStory(storyId))!;
    expect(completed.isCompleted, isTrue);
    expect(completed.totalReadingSeconds, 8);
    await repository.updateProgress(
        storyId: storyId,
        lastPage: 2,
        totalPages: 5,
        secondsRead: 2,
        completion: .4);
    final reread = (await repository.progressForStory(storyId))!;
    expect(reread.completedAt, completed.completedAt);
    expect(reread.totalReadingSeconds, 10);
  });

  test('concurrent repository writes accumulate time atomically', () async {
    final anotherRepository = LocalStoryRepository(database: storage.database);
    await Future.wait([
      repository.updateProgress(
          storyId: storyId,
          lastPage: 2,
          totalPages: 5,
          secondsRead: 7,
          completion: .4),
      anotherRepository.updateProgress(
          storyId: storyId,
          lastPage: 3,
          totalPages: 5,
          secondsRead: 11,
          completion: .6),
    ]);
    expect(
        (await repository.progressForStory(storyId))!.totalReadingSeconds, 18);
  });

  test('concurrent bookmark toggles do not collide or leave duplicate rows',
      () async {
    await Future.wait([
      repository.toggleBookmark(storyId),
      repository.toggleBookmark(storyId)
    ]);
    expect(await repository.bookmarkedStoryIds(), isEmpty);
  });

  test('concurrent progress requests preserve cumulative time and latest page',
      () async {
    final provider = ProgressProvider(repository: repository);
    var notifications = 0;
    provider.addListener(() => notifications++);
    await Future.wait([
      provider.saveProgress(
          storyId: storyId,
          page: 2,
          totalPages: 5,
          secondsRead: 7,
          completion: .4,
          notify: false),
      provider.saveProgress(
          storyId: storyId,
          page: 4,
          totalPages: 5,
          secondsRead: 11,
          completion: .8,
          notify: false),
    ]);
    final stored = (await repository.progressForStory(storyId))!;
    expect(stored.currentPage, 4);
    expect(stored.totalPages, 5);
    expect(stored.totalReadingSeconds, 18);
    expect(stored.percentage, .8);
    expect(notifications, 0);
    provider.dispose();
  });

  test('a pending save completes after provider disposal without notifications',
      () async {
    final provider = ProgressProvider(repository: repository);
    var notifications = 0;
    provider.addListener(() => notifications++);
    final saved = provider.saveProgress(
        storyId: storyId,
        page: 3,
        totalPages: 5,
        secondsRead: 9,
        completion: .6);
    provider.dispose();
    await saved;
    expect((await repository.progressForStory(storyId))!.currentPage, 3);
    expect(notifications, 0);
  });

  test('content version upgrade corrects vocabulary and preserves progress',
      () async {
    final database = storage.database;
    await repository.updateProgress(
        storyId: storyId,
        lastPage: 3,
        totalPages: 5,
        secondsRead: 13,
        completion: .6);
    await (database.update(database.appSettings)
          ..where((row) => row.key.equals('seeded_content_version')))
        .write(const AppSettingsCompanion(value: Value('2')));
    await (database.update(database.vocabularyWords)
          ..where((row) => row.word.equals('pagong')))
        .write(const VocabularyWordsCompanion(translation: Value('waterfall')));
    expect(await ContentSeeder(database: database).seedIfNeeded(), isTrue);
    final word = await (database.select(database.vocabularyWords)
          ..where((row) => row.word.equals('pagong')))
        .getSingle();
    expect(word.translation, 'turtle');
    expect(word.definition, contains('talukab'));
    final progress = (await repository.progressForStory(storyId))!;
    expect(progress.currentPage, 3);
    expect(progress.totalReadingSeconds, 13);
  });

  test(
      'every educational package declares review status and approved records validate',
      () {
    final manifest =
        jsonDecode(File('assets/stories/manifest.json').readAsStringSync())
            as Map<String, dynamic>;
    const statuses = ['pending_human_language_review', 'approved'];
    expect(statuses, contains(manifest['review_status']));
    for (final id in (manifest['stories'] as List<dynamic>).cast<String>()) {
      final content =
          jsonDecode(File('assets/stories/$id/story.json').readAsStringSync())
              as Map<String, dynamic>;
      expect(statuses, contains(content['review_status']), reason: id);
      StoryContent.fromJson(content, packageId: id);
      if (manifest['review_status'] == 'approved') {
        expect(content['review_status'], 'approved', reason: id);
      }
    }
  });
}

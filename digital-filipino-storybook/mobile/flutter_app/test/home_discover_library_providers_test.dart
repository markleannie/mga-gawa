import 'package:flutter_test/flutter_test.dart';

import 'package:digital_filipino_storybook/features/discover/providers/discover_provider.dart';
import 'package:digital_filipino_storybook/features/home/providers/home_provider.dart';
import 'package:digital_filipino_storybook/features/library/providers/library_provider.dart';
import 'package:digital_filipino_storybook/core/database/app_database.dart';
import 'package:digital_filipino_storybook/features/stories/data/story_repository.dart';
// Drift row classes share names with domain models, so domain is prefixed.
import 'package:digital_filipino_storybook/features/stories/models/story.dart'
    as domain;

import 'helpers/fakes.dart';

domain.Story _story({
  required int id,
  String title = 'Kuwento',
  String author = 'May-katulong',
  String category = 'Folklore',
  bool isFeatured = false,
  int readCount = 0,
}) {
  return domain.Story(
    id: id,
    title: title,
    slug: 'kuwento-$id',
    description: 'Maikling paglalarawan',
    coverAsset: '',
    author: author,
    category: category,
    language: 'Filipino',
    difficulty: 'Madali',
    minAge: 5,
    maxAge: 9,
    estimatedReadingMinutes: 5,
    isFeatured: isFeatured,
    readCount: readCount,
    averageRating: 4.5,
  );
}

domain.ReadingProgress _progress({
  required int storyId,
  double percentage = 0.4,
  bool completed = false,
}) {
  return domain.ReadingProgress(
    storyId: storyId,
    currentPage: completed ? 5 : 2,
    totalPages: 5,
    percentage: percentage,
    completedAt: completed ? DateTime.fromMillisecondsSinceEpoch(0) : null,
  );
}

void main() {
  group('HomeProvider', () {
    test('separates unfinished stories from finished ones', () async {
      final repository = FakeStoryRepository(
        stories: [_story(id: 1), _story(id: 2), _story(id: 3)],
        progress: [
          _progress(storyId: 1),
          _progress(storyId: 2, completed: true, percentage: 1),
        ],
      );

      final provider = HomeProvider(repository: repository);
      await provider.load();

      expect(
        provider.continueReading.map((entry) => entry.story.id),
        [1],
      );
      expect(
        provider.completedStories.map((entry) => entry.story.id),
        [2],
      );
      expect(provider.hasStartedReading, isTrue);
      expect(provider.hasCompleted, isTrue);
    });

    test('sorts popular stories by read count and featured by flag', () async {
      final repository = FakeStoryRepository(
        stories: [
          _story(id: 1, readCount: 5),
          _story(id: 2, readCount: 50, isFeatured: true),
          _story(id: 3, readCount: 20),
        ],
        categories: const [
          CategorySummary(
            id: 1,
            slug: 'folklore',
            name: 'Folklore',
            description: '',
            storyCount: 3,
          ),
        ],
      );

      final provider = HomeProvider(repository: repository);
      await provider.load();

      expect(
        provider.popularStories.map((story) => story.id),
        [2, 3, 1],
      );
      expect(
        provider.featuredStories.map((story) => story.id),
        [2],
      );
      expect(provider.storyCountFor('folklore'), 3);
      expect(provider.storyCountFor('missing'), 0);
    });

    test('reports an error message when loading fails', () async {
      final provider = HomeProvider(repository: _ThrowingRepository());
      await provider.load();

      expect(provider.errorMessage, isNotNull);
      expect(provider.isLoading, isFalse);
      expect(provider.isEmpty, isTrue);
    });
  });

  group('DiscoverProvider', () {
    test('filters by search text and category', () async {
      final repository = FakeStoryRepository(
        stories: [
          _story(id: 1, title: 'Ang Basahing Gabi'),
          _story(id: 2, title: 'Kalabera sa Bundok'),
        ],
      );

      final provider = DiscoverProvider(repository: repository);
      await provider.search('gabi');
      expect(provider.results.map((story) => story.id), [1]);
      expect(provider.hasFilters, isTrue);

      await provider.selectCategory('Folklore');
      // Both stories are Folklore, but the text filter still applies.
      expect(provider.results.map((story) => story.id), [1]);

      await provider.clearFilters();
      expect(provider.results.length, 2);
      expect(provider.hasFilters, isFalse);
    });

    test('tapping the active category clears the filter', () async {
      final repository = FakeStoryRepository(
        stories: [_story(id: 1), _story(id: 2, category: 'Pagkabuhay')],
      );

      final provider = DiscoverProvider(repository: repository);
      await provider.selectCategory('Pagkabuhay');
      expect(provider.categorySlug, 'Pagkabuhay');
      expect(provider.results.map((story) => story.id), [2]);

      await provider.selectCategory('Pagkabuhay');
      expect(provider.categorySlug, isNull);
      expect(provider.results.length, 2);
    });

    test('recommended prefers featured stories', () async {
      final repository = FakeStoryRepository(
        stories: [
          _story(id: 1),
          _story(id: 2, isFeatured: true),
        ],
      );

      final provider = DiscoverProvider(repository: repository);
      await provider.load();

      expect(provider.recommended.map((story) => story.id), [2]);
    });
  });

  group('LibraryProvider', () {
    test('builds collections with their stories', () async {
      final collection = _collection(id: 7, name: 'Paborito');
      final repository = FakeStoryRepository(
        stories: [_story(id: 1), _story(id: 2)],
        collections: [collection],
        collectionStories: {
          7: [2],
        },
      );

      final provider = LibraryProvider(repository: repository);
      await provider.load();

      expect(provider.collections, hasLength(1));
      expect(provider.collections.single.collection.name, 'Paborito');
      expect(
        provider.collections.single.stories.map((story) => story.id),
        [2],
      );
    });

    test('creating a collection reloads and drops bookmarks', () async {
      final repository = FakeStoryRepository(stories: [_story(id: 1)]);
      final provider = LibraryProvider(repository: repository);
      await provider.load();

      await provider.createCollection(name: 'Bagong', emoji: '⭐');
      expect(provider.collections.single.collection.name, 'Bagong');
      expect(provider.collections.single.stories, isEmpty);

      await provider.toggleBookmark(1);
      expect(provider.bookmarks.map((story) => story.id), [1]);
      await provider.toggleBookmark(1);
      expect(provider.bookmarks, isEmpty);
    });

    test('is empty when nothing has been read or saved', () async {
      final provider = LibraryProvider(
        repository: FakeStoryRepository(stories: [_story(id: 1)]),
      );
      await provider.load();

      expect(provider.isEmpty, isTrue);
      expect(provider.totalStarted, 0);
    });
  });
}

/// Builds a [Collection] row for fake-repository tests.
Collection _collection({required int id, required String name}) {
  return Collection(
    id: id,
    name: name,
    description: '',
    emoji: '📚',
    isSystem: false,
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
  );
}

/// Repository that fails every read, used to exercise error handling.
class _ThrowingRepository extends FakeStoryRepository {
  @override
  Future<List<domain.Story>> fetchStories({
    String? search,
    String? categorySlug,
    bool? featuredOnly,
    int? limit,
  }) async {
    throw StateError('database unavailable');
  }
}

import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart' as db;
import '../../stories/data/local_story_repository.dart';
import '../../stories/data/story_repository.dart';
import '../../stories/models/story.dart';

/// One collection plus the stories the child filed inside it.
class CollectionWithStories {
  const CollectionWithStories({
    required this.collection,
    required this.stories,
  });

  final db.Collection collection;
  final List<Story> stories;
}

/// Backs the Library tab.
///
/// Every section is read from SQLite: progress, bookmarks, and user-created
/// collections. There is deliberately no "downloads" tab because the whole
/// catalog ships with the app and is always available offline.
class LibraryProvider extends ChangeNotifier {
  LibraryProvider({StoryRepository? repository})
      : _repository = repository ?? LocalStoryRepository();

  final StoryRepository _repository;
  int _request = 0;
  bool _disposed = false;
  Future<void> _pendingMutation = Future<void>.value();

  bool isLoading = false;
  String? errorMessage;

  List<StoryWithProgress> inProgress = const [];
  List<StoryWithProgress> finished = const [];
  List<Story> bookmarks = const [];
  List<CollectionWithStories> collections = const [];
  List<Story> offlineStories = const [];

  int get totalStarted => inProgress.length + finished.length;

  bool get isEmpty =>
      inProgress.isEmpty &&
      finished.isEmpty &&
      bookmarks.isEmpty &&
      collections.isEmpty;

  Future<void> load() async {
    if (_disposed) return;
    final request = ++_request;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _loadSections(request);
    } catch (_) {
      if (!_disposed && request == _request) {
        errorMessage = 'Hindi ma-load ang iyong library. Subukan muli.';
      }
    } finally {
      if (!_disposed && request == _request) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _loadSections(int request) async {
    final progress = await _repository.fetchProgress();
    final progressByStory = {
      for (final entry in progress) entry.storyId: entry
    };

    final all = await _repository.fetchStories();

    final storiesById = {for (final story in all) story.id: story};

    final withProgress = <StoryWithProgress>[
      for (final story in all)
        if (progressByStory.containsKey(story.id))
          StoryWithProgress(
            story: story,
            progress: progressByStory[story.id],
          ),
    ];

    final bookmarkIds = await _repository.bookmarkedStoryIds();

    final loadedCollections = <CollectionWithStories>[];
    for (final collection in await _repository.fetchCollections()) {
      final ids = await _repository.storiesInCollection(collection.id);
      loadedCollections.add(
        CollectionWithStories(
          collection: collection,
          stories: [
            for (final id in ids)
              if (storiesById.containsKey(id)) storiesById[id]!,
          ],
        ),
      );
    }
    if (_disposed || request != _request) return;
    offlineStories = all;
    inProgress = withProgress.where((e) => !e.isCompleted).toList()
      ..sort((a, b) => (b.progress!.lastReadAt?.millisecondsSinceEpoch ?? 0)
          .compareTo(a.progress!.lastReadAt?.millisecondsSinceEpoch ?? 0));
    finished = withProgress.where((e) => e.isCompleted).toList();
    bookmarks = all.where((story) => bookmarkIds.contains(story.id)).toList();
    collections = loadedCollections;
  }

  Future<void> _mutate(Future<void> Function() action) {
    final operation = _pendingMutation.then((_) async {
      await action();
      await load();
    });
    _pendingMutation = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> createCollection(
          {required String name,
          String description = '',
          String emoji = '📚'}) =>
      _mutate(() async {
        await _repository.createCollection(
            name: name, description: description, emoji: emoji);
      });

  Future<void> deleteCollection(int collectionId) =>
      _mutate(() => _repository.deleteCollection(collectionId));

  Future<void> toggleBookmark(int storyId) =>
      _mutate(() => _repository.toggleBookmark(storyId));

  Future<void> addToCollection(
          {required int collectionId, required int storyId}) =>
      _mutate(() => _repository.addStoryToCollection(
          collectionId: collectionId, storyId: storyId));

  Future<void> removeFromCollection(
          {required int collectionId, required int storyId}) =>
      _mutate(() => _repository.removeStoryFromCollection(
          collectionId: collectionId, storyId: storyId));

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

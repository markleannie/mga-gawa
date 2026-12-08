import 'package:flutter/material.dart';

import '../../stories/data/local_story_repository.dart';
import '../../stories/data/story_repository.dart';
import '../../stories/models/story.dart';

/// Tracks and persists reading progress and quiz results locally.
///
/// Progress is the source of truth for Continue Reading and the profile
/// stats, so every write goes straight to SQLite.
class ProgressProvider extends ChangeNotifier {
  ProgressProvider({StoryRepository? repository})
      : _repository = repository ?? LocalStoryRepository();

  final StoryRepository _repository;
  Future<void> _pendingSave = Future<void>.value();
  bool _disposed = false;
  int _activeSaves = 0;
  final Map<int, Future<void>> _bookmarkSaves = {};

  bool isSaving = false;
  double lastCompletion = 0;

  Set<int> _bookmarks = {};
  Set<int> _completedStoryIds = {};

  /// Records the page the child is on. [completion] is a 0..1 fraction.
  Future<void> saveProgress({
    required int storyId,
    required int page,
    required int totalPages,
    int secondsRead = 0,
    required double completion,
    bool notify = true,
    bool markCompleted = false,
  }) {
    // Serialize writes: the DAO accumulates time with a read then an update.
    // Concurrent saves could otherwise lose elapsed time or overwrite a page.
    final save = _pendingSave.then((_) async {
      _activeSaves++;
      isSaving = true;
      if (notify && !_disposed) notifyListeners();
      try {
        await _repository.updateProgress(
          storyId: storyId,
          lastPage: page,
          totalPages: totalPages,
          secondsRead: secondsRead,
          completion: completion,
          markCompleted: markCompleted,
        );
        lastCompletion = completion;
      } finally {
        _activeSaves--;
        isSaving = _activeSaves > 0;
        if (notify && !_disposed) notifyListeners();
      }
    });
    // An unsuccessful save must not prevent later retries. Return the original
    // future so the caller can report the failure instead of hiding it.
    _pendingSave = save.catchError((Object _) {});
    return save;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<List<ReadingProgress>> loadProgress() => _repository.fetchProgress();

  Future<ReadingProgress?> progressForStory(int storyId) =>
      _repository.progressForStory(storyId);

  /// Stores a completed quiz attempt so scores survive restarts.
  Future<void> recordQuizAttempt({
    required int storyId,
    required int score,
    required int totalQuestions,
  }) =>
      _repository.recordQuizAttempt(
        storyId: storyId,
        score: score,
        totalQuestions: totalQuestions,
      );

  Future<Set<String>> unlockedAchievements() =>
      _repository.unlockedAchievementCodes();

  Future<Set<int>> bookmarkedStoryIds() => _repository.bookmarkedStoryIds();

  /// Bookmarked story ids, loaded once per screen visit.
  Set<int> get bookmarks => _bookmarks;

  /// Ids of stories the child has finished, used to hide the Read action.
  Set<int> get completedStoryIds => _completedStoryIds;

  bool isBookmarked(int storyId) => _bookmarks.contains(storyId);

  Future<void> loadBookmarks() async {
    final loaded = Set<int>.of(await _repository.bookmarkedStoryIds());
    // A screen refresh must not overwrite an optimistic write still in flight.
    for (final id in _bookmarkSaves.keys) {
      if (_bookmarks.contains(id)) {
        loaded.add(id);
      } else {
        loaded.remove(id);
      }
    }
    _bookmarks = loaded;
    if (!_disposed) notifyListeners();
  }

  bool isBookmarkSaving(int storyId) => _bookmarkSaves.containsKey(storyId);

  /// Updates the icon immediately, coalesces taps, and rolls back a failed save.
  Future<void> toggleBookmark(int storyId) {
    // Coalesce rapid taps while this story's write is outstanding.
    final pending = _bookmarkSaves[storyId];
    if (pending != null) return pending;
    final wasBookmarked = _bookmarks.contains(storyId);
    if (wasBookmarked) {
      _bookmarks.remove(storyId);
    } else {
      _bookmarks.add(storyId);
    }
    final save = Future<void>(() async {
      try {
        await _repository.toggleBookmark(storyId);
      } catch (_) {
        if (wasBookmarked) {
          _bookmarks.add(storyId);
        } else {
          _bookmarks.remove(storyId);
        }
        rethrow;
      } finally {
        _bookmarkSaves.remove(storyId);
        if (!_disposed) notifyListeners();
      }
    });
    _bookmarkSaves[storyId] = save;
    if (!_disposed) notifyListeners();
    return save;
  }

  Future<void> loadCompletedStoryIds() async {
    final progress = await _repository.fetchProgress();
    _completedStoryIds = {
      for (final entry in progress)
        if (entry.isCompleted) entry.storyId,
    };
    if (!_disposed) notifyListeners();
  }
}

import 'package:flutter/foundation.dart';

import '../../stories/data/local_story_repository.dart';
import '../../stories/data/story_repository.dart';
import '../../stories/models/story.dart';

/// Everything the Home screen renders, loaded in one pass.
///
/// Sections are grouped here so the screen stays a pure view of already
/// computed data.
class HomeProvider extends ChangeNotifier {
  HomeProvider({StoryRepository? repository})
      : _repository = repository ?? LocalStoryRepository();

  final StoryRepository _repository;
  int _request = 0;
  bool _disposed = false;
  Set<int> _startedStoryIds = {};
  int completedCount = 0;

  bool isLoading = false;
  String? errorMessage;

  List<StoryWithProgress> continueReading = const [];
  List<Story> featuredStories = const [];
  List<Story> popularStories = const [];
  List<StoryWithProgress> completedStories = const [];
  List<CategorySummary> categories = const [];

  bool get hasStartedReading => continueReading.isNotEmpty;
  bool get hasCompleted => completedStories.isNotEmpty;

  Story? get spotlight {
    for (final story in [...featuredStories, ...popularStories]) {
      if (!_startedStoryIds.contains(story.id)) return story;
    }
    return null;
  }

  List<Story> get moreToRead {
    final displayed = {
      if (spotlight != null) spotlight!.id,
      ..._startedStoryIds,
    };
    return popularStories
        .where((story) => !displayed.contains(story.id))
        .toList();
  }

  bool get isEmpty =>
      continueReading.isEmpty &&
      featuredStories.isEmpty &&
      popularStories.isEmpty &&
      completedStories.isEmpty &&
      categories.isEmpty;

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
        errorMessage = 'Hindi ma-load ang mga kuwento. Subukan muli.';
      }
    } finally {
      if (!_disposed && request == _request) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _loadSections(int request) async {
    // A single progress read feeds both the resume and finished sections.
    final progress = await _repository.fetchProgress();
    final progressByStory = {
      for (final entry in progress) entry.storyId: entry
    };

    final all = await _repository.fetchStories();
    final loadedCategories = await _repository.fetchCategories();
    if (_disposed || request != _request) return;

    final withProgress = <StoryWithProgress>[
      for (final story in all)
        if (progressByStory.containsKey(story.id))
          StoryWithProgress(
            story: story,
            progress: progressByStory[story.id],
          ),
    ]..sort((a, b) {
        final recent = (b.progress!.lastReadAt?.millisecondsSinceEpoch ?? 0)
            .compareTo(a.progress!.lastReadAt?.millisecondsSinceEpoch ?? 0);
        return recent != 0 ? recent : b.story.id.compareTo(a.story.id);
      });
    _startedStoryIds = withProgress.map((entry) => entry.story.id).toSet();
    completedCount = withProgress.where((entry) => entry.isCompleted).length;

    continueReading = withProgress
        .where((entry) => !entry.progress!.isCompleted)
        .take(5)
        .toList();

    completedStories = withProgress
        .where((entry) => entry.progress!.isCompleted)
        .take(6)
        .toList();

    featuredStories = all.where((story) => story.isFeatured).toList();

    final byPopularity = List<Story>.of(all)
      ..sort((a, b) => b.readCount.compareTo(a.readCount));
    popularStories = byPopularity.take(10).toList();

    categories = loadedCategories;
  }

  /// Number of stories in a category, used for the category chips.
  int storyCountFor(String slug) {
    for (final category in categories) {
      if (category.slug == slug) return category.storyCount;
    }
    return 0;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

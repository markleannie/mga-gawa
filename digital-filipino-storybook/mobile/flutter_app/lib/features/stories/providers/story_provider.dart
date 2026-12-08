import 'package:flutter/material.dart';

import '../data/local_story_repository.dart';
import '../data/story_repository.dart';
import '../models/story.dart';

/// Exposes the story catalog to the UI.
///
/// Loading is local-only: stories come from SQLite, so this provider never
/// waits on connectivity.
class StoryProvider extends ChangeNotifier {
  StoryProvider({StoryRepository? repository})
      : _repository = repository ?? LocalStoryRepository();

  final StoryRepository _repository;
  int _storyRequest = 0;
  bool _disposed = false;

  bool isLoading = false;
  String? errorMessage;
  List<Story> stories = [];
  Story? selectedStory;

  /// Quiz questions for [selectedStory], loaded with the story so the detail
  /// screen renders in a single pass.
  List<QuizQuestion> quiz = const [];

  Future<void> loadStories({
    String? search,
    String? categorySlug,
    bool? featuredOnly,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      stories = await _repository.fetchStories(
        search: search,
        categorySlug: categorySlug,
        featuredOnly: featuredOnly,
      );
    } catch (_) {
      errorMessage = 'Hindi ma-load ang mga kuwento. Subukan muli.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadStory(int storyId) async {
    final request = ++_storyRequest;
    isLoading = true;
    errorMessage = null;
    selectedStory = null;
    quiz = const [];
    notifyListeners();

    try {
      final story = await _repository.fetchStoryById(storyId);
      final questions = story == null
          ? const <QuizQuestion>[]
          : await _repository.fetchQuiz(storyId);
      if (_disposed || request != _storyRequest) return;
      selectedStory = story;
      quiz = questions;
      if (story == null) {
        errorMessage = 'Hindi mahanap ang kuwentong ito.';
      }
    } catch (_) {
      if (_disposed || request != _storyRequest) return;
      errorMessage = 'Hindi ma-load ang kuwentong ito. Subukan muli.';
    } finally {
      if (!_disposed && request == _storyRequest) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<List<QuizQuestion>> loadQuiz(int storyId) =>
      _repository.fetchQuiz(storyId);

  Future<List<CategorySummary>> loadCategories() =>
      _repository.fetchCategories();

  Future<List<Story>> loadContinueReading({int limit = 5}) =>
      _repository.fetchContinueReading(limit: limit);
}

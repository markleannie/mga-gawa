import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../stories/data/local_story_repository.dart';
import '../../stories/data/story_repository.dart';
import '../../stories/models/story.dart';

/// Backs the Discover screen.
///
/// Search and category filtering run in SQL against the local catalog rather
/// than filtering an in-memory list, so results stay correct as the library
/// grows.
class DiscoverProvider extends ChangeNotifier {
  DiscoverProvider({StoryRepository? repository})
      : _repository = repository ?? LocalStoryRepository();

  final StoryRepository _repository;
  int _request = 0;
  bool _disposed = false;
  Timer? _searchTimer;
  bool _categoriesLoaded = false;
  String? _difficulty;
  int? _maxMinutes;
  List<Story> _matchingStories = const [];

  bool isLoading = false;
  String? errorMessage;

  String _query = '';
  String? _categorySlug;

  List<Story> results = const [];
  List<CategorySummary> categories = const [];

  String get query => _query;
  String? get categorySlug => _categorySlug;
  String? get difficulty => _difficulty;
  int? get maxMinutes => _maxMinutes;
  List<String> get difficulties =>
      (_matchingStories.map((story) => story.difficulty).toSet().toList()
        ..sort());

  bool get hasFilters =>
      _query.trim().isNotEmpty ||
      _categorySlug != null ||
      _difficulty != null ||
      _maxMinutes != null;

  int get resultCount => results.length;

  /// Unfiltered catalog, split for the top and bottom rails.
  Future<void> load({String? categorySlug}) async {
    _categorySlug = categorySlug;
    await refresh();
  }

  Future<void> search(String query) async {
    _query = query;
    await refresh();
  }

  void searchDebounced(String query) {
    if (_disposed) return;
    _searchTimer?.cancel();
    ++_request; // Immediately invalidate an older query still in flight.
    _query = query;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    _searchTimer = Timer(const Duration(milliseconds: 250), () {
      _searchTimer = null;
      unawaited(refresh());
    });
  }

  void setReadingFilters({String? difficulty, int? maxMinutes}) {
    _difficulty = difficulty;
    _maxMinutes = maxMinutes;
    _applyReadingFilters();
    if (!_disposed) notifyListeners();
  }

  void _applyReadingFilters() {
    results = _matchingStories
        .where((story) =>
            (_difficulty == null || story.difficulty == _difficulty) &&
            (_maxMinutes == null ||
                story.estimatedReadingMinutes <= _maxMinutes!))
        .toList();
  }

  Future<void> selectCategory(String? slug) async {
    // Tapping the active chip clears the filter.
    _categorySlug = _categorySlug == slug ? null : slug;
    await refresh();
  }

  Future<void> clearFilters() async {
    _query = '';
    _categorySlug = null;
    _difficulty = null;
    _maxMinutes = null;
    await refresh();
  }

  Future<void> refresh() async {
    if (_disposed) return;
    _searchTimer?.cancel();
    _searchTimer = null;
    final request = ++_request;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final trimmed = _query.trim();
      final stories = await _repository.fetchStories(
        search: trimmed.isEmpty ? null : trimmed,
        categorySlug: _categorySlug,
      );
      final loadedCategories =
          _categoriesLoaded ? categories : await _repository.fetchCategories();
      if (_disposed || request != _request) return;
      _matchingStories = stories;
      _applyReadingFilters();
      categories = loadedCategories;
      _categoriesLoaded = true;
    } catch (_) {
      if (_disposed || request != _request) return;
      errorMessage = 'Hindi ma-load ang mga kuwento. Subukan muli.';
      results = const [];
      _matchingStories = const [];
    } finally {
      if (!_disposed && request == _request) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }

  /// Catalog split into "recommended" and "all" without duplicating results.
  List<Story> get recommended {
    final featured = results.where((story) => story.isFeatured).toList();
    return featured.isEmpty ? results.take(3).toList() : featured;
  }
}

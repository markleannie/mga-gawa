import 'package:flutter/foundation.dart';

import '../../../core/achievements/achievement_service.dart';
import '../../stories/data/story_repository.dart';

/// Backs the Profile tab: reading totals, achievements and settings shortcuts.
///
/// The app has no accounts, so this screen deliberately shows the device's
/// local activity instead of a fake user profile.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({
    required StoryRepository repository,
    required AchievementService achievementService,
  })  : _repository = repository,
        _achievements = achievementService;

  final StoryRepository _repository;
  final AchievementService _achievements;
  bool _disposed = false;
  int _request = 0;

  bool isLoading = false;
  String? errorMessage;

  ReadingStats stats = const ReadingStats.empty();
  List<AchievementSummary> achievements = const [];

  int get unlockedCount => achievements.where((item) => item.isUnlocked).length;

  double get unlockRatio =>
      achievements.isEmpty ? 0 : unlockedCount / achievements.length;

  /// Next achievement to aim for, so the child always has a visible goal.
  AchievementSummary? get nextGoal {
    final locked = achievements.where((item) => !item.isUnlocked).toList()
      ..sort((a, b) => a.threshold.compareTo(b.threshold));
    return locked.isEmpty ? null : locked.first;
  }

  Future<void> load({bool evaluate = false}) async {
    if (_disposed) return;
    final request = ++_request;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      if (evaluate) await _achievements.evaluate();
      final loadedStats = await _repository.fetchStats();
      final loadedAchievements = await _achievements.all();
      if (_disposed || request != _request) return;
      stats = loadedStats;
      achievements = loadedAchievements;
    } catch (_) {
      if (!_disposed && request == _request) {
        errorMessage = 'Hindi ma-load ang iyong tala ng pagbasa. Subukan muli.';
      }
    } finally {
      if (!_disposed && request == _request) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Re-checks rules after activity so badges appear without a restart.
  Future<void> evaluateAchievements() => load(evaluate: true);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

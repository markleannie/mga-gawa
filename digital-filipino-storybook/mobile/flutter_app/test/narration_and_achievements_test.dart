import 'package:flutter_test/flutter_test.dart';

import 'package:digital_filipino_storybook/core/achievements/achievement_service.dart';
import 'package:digital_filipino_storybook/core/narration/narration_service.dart';

/// Records what the reader asked the engine to say.
class FakeSpeechEngine implements SpeechEngine {
  FakeSpeechEngine({this.failOnConfigure = false, this.failOnSpeak = false});

  final bool failOnConfigure;
  final bool failOnSpeak;

  final List<String> spoken = [];
  final List<({String languageCode, double rate})> configurations =
      <({String languageCode, double rate})>[];
  int stopCalls = 0;

  @override
  Future<void> configure({
    required String languageCode,
    required double rate,
  }) async {
    if (failOnConfigure) throw StateError('no engine');
    configurations.add((languageCode: languageCode, rate: rate));
  }

  @override
  Future<void> speak(String text) async {
    if (failOnSpeak) throw StateError('engine died');
    spoken.add(text);
  }

  @override
  Future<void> stop() async => stopCalls++;
}

void main() {
  group('NarrationService', () {
    test('configures the engine with the reading rate', () async {
      final engine = FakeSpeechEngine();
      final service = NarrationService(engine: engine);

      await service.applySettings(rate: 0.6);

      expect(service.isAvailable, isTrue);
      expect(engine.configurations.single.languageCode, 'fil-PH');
      expect(engine.configurations.single.rate, 0.6);
    });

    test('speaks a page and stops narration when asked', () async {
      final engine = FakeSpeechEngine();
      final service = NarrationService(engine: engine);
      await service.applySettings();

      await service.speakPage(pageNumber: 2, text: 'Isang malaking kahoy.');

      expect(engine.spoken, ['Isang malaking kahoy.']);
      expect(engine.stopCalls, greaterThan(0));
      expect(service.isSpeaking, isFalse);
      expect(service.errorMessage, isNull);
    });

    test('stops the previous page before starting a new one', () async {
      final engine = FakeSpeechEngine();
      final service = NarrationService(engine: engine);

      await service.speakPage(pageNumber: 1, text: 'Unang pahina.');
      final stopsAfterFirst = engine.stopCalls;
      await service.speakPage(pageNumber: 2, text: 'Ikalawang pahina.');

      // A new page must never overlap the previous narration.
      expect(engine.stopCalls, greaterThan(stopsAfterFirst));
      expect(engine.spoken, ['Unang pahina.', 'Ikalawang pahina.']);
    });

    test('ignores pages with no text', () async {
      final engine = FakeSpeechEngine();
      final service = NarrationService(engine: engine);

      await service.speakPage(pageNumber: 1, text: '   ');

      expect(engine.spoken, isEmpty);
    });

    test('reports an unavailable engine instead of throwing', () async {
      final service = NarrationService(
        engine: FakeSpeechEngine(failOnSpeak: true),
      );
      await service.applySettings();

      await service.speakPage(pageNumber: 1, text: 'Kuwento.');

      expect(service.isAvailable, isFalse);
      expect(service.errorMessage, isNotNull);
      expect(service.isSpeaking, isFalse);
    });
  });

  group('AchievementService', () {
    test('grants the first story after one completion', () async {
      final repository = _FakeAchievementRepository(completedStories: 1);
      final service = AchievementService(repository);

      final unlocked = await service.evaluate();

      expect(unlocked.map((item) => item.code), ['unang_kuwento']);
      expect(repository.unlockedIds, {1});
    });

    test('grants every threshold reached in one pass', () async {
      final repository = _FakeAchievementRepository(completedStories: 3);
      final service = AchievementService(repository);

      final unlocked = await service.evaluate();

      expect(
        unlocked.map((item) => item.code),
        ['unang_kuwento', 'tatlong_kuwento'],
      );
    });

    test('grants the explorer badge only at every story', () async {
      final repository = _FakeAchievementRepository(completedStories: 10);
      final service = AchievementService(repository);

      final unlocked = await service.evaluate();

      expect(unlocked.map((item) => item.code), contains('eksplorer'));
      expect(unlocked, hasLength(4));
    });

    test('grants the reader badge from quiz attempts', () async {
      final repository = _FakeAchievementRepository(quizAttempts: 5);
      final service = AchievementService(repository);

      final unlocked = await service.evaluate();

      expect(unlocked.map((item) => item.code), ['pambasa']);
    });

    test('never unlocks the same achievement twice', () async {
      final repository = _FakeAchievementRepository(
        completedStories: 5,
        alreadyUnlocked: {'unang_kuwento', 'tatlong_kuwento'},
      );
      final service = AchievementService(repository);

      final first = await service.evaluate();
      final second = await service.evaluate();

      expect(first.map((item) => item.code), ['limang_kuwento']);
      // Re-evaluating the same activity must not grant anything again.
      expect(second, isEmpty);
      expect(repository.unlockCalls, 1);
    });

    test('leaves unknown codes locked', () async {
      final repository = _FakeAchievementRepository(
        completedStories: 10,
        extraCodes: const ['mga_pambasa', 'bagong_badge'],
      );
      final service = AchievementService(repository);

      final unlocked = await service.evaluate();

      expect(
        unlocked.map((item) => item.code),
        isNot(contains('mga_pambasa')),
      );
      expect(
        unlocked.map((item) => item.code),
        isNot(contains('bagong_badge')),
      );
    });

    test('all() reports locked progress toward the threshold', () async {
      final repository = _FakeAchievementRepository(
        completedStories: 2,
        alreadyUnlocked: {'unang_kuwento'},
      );
      final service = AchievementService(repository);

      final all = await service.all();

      final firstStory = all.firstWhere((item) => item.code == 'unang_kuwento');
      final threeStories =
          all.firstWhere((item) => item.code == 'tatlong_kuwento');

      expect(firstStory.isUnlocked, isTrue);
      expect(firstStory.progressFor(2), 1);
      expect(threeStories.isUnlocked, isFalse);
      expect(threeStories.progressFor(2), closeTo(2 / 3, 0.001));
    });
  });
}

/// In-memory achievement repository mirroring the bundled manifest codes.
class _FakeAchievementRepository implements AchievementRepository {
  _FakeAchievementRepository({
    this.completedStories = 0,
    this.quizAttempts = 0,
    Set<String> alreadyUnlocked = const {},
    this.extraCodes = const [],
  }) : unlocked = Set<String>.of(alreadyUnlocked);

  int completedStories;
  int quizAttempts;
  Set<String> unlocked;
  final List<String> extraCodes;

  final Set<int> unlockedIds = {};
  int unlockCalls = 0;

  static const _definitions = <({String code, int threshold})>[
    (code: 'unang_kuwento', threshold: 1),
    (code: 'tatlong_kuwento', threshold: 3),
    (code: 'limang_kuwento', threshold: 5),
    (code: 'eksplorer', threshold: 10),
    (code: 'pambasa', threshold: 5),
  ];

  @override
  Future<int> completedStoryCount() async => completedStories;

  @override
  Future<int> quizAttemptCount() async => quizAttempts;

  @override
  Future<List<AchievementDefinition>> definitions() async {
    final bundled = [
      for (final entry in _definitions)
        AchievementDefinition(
          id: _definitions.indexOf(entry) + 1,
          code: entry.code,
          name: entry.code,
          description: entry.code,
          emoji: '🏅',
          threshold: entry.threshold,
        ),
    ];
    return [
      for (final code in extraCodes)
        AchievementDefinition(
          id: 100 + extraCodes.indexOf(code),
          code: code,
          name: code,
          description: code,
          emoji: '🎖️',
          threshold: 1,
        ),
      ...bundled,
    ];
  }

  @override
  Future<Set<String>> unlockedCodes() async => Set<String>.of(unlocked);

  @override
  Future<void> unlock(int achievementId) async {
    unlockCalls++;
    unlockedIds.add(achievementId);
    final definition =
        (await definitions()).firstWhere((item) => item.id == achievementId);
    unlocked.add(definition.code);
  }
}

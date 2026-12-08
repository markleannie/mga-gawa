import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:digital_filipino_storybook/app/app_startup.dart';
import 'package:digital_filipino_storybook/app/router.dart';
import 'package:digital_filipino_storybook/core/narration/narration_service.dart';
import 'package:digital_filipino_storybook/core/theme/reading_settings_provider.dart';
import 'package:digital_filipino_storybook/features/discover/providers/discover_provider.dart';
import 'package:digital_filipino_storybook/features/home/providers/home_provider.dart';
import 'package:digital_filipino_storybook/features/library/screens/library_screen.dart';
import 'package:digital_filipino_storybook/features/profile/screens/profile_screen.dart';
import 'package:digital_filipino_storybook/features/profile/providers/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:digital_filipino_storybook/features/progress/providers/progress_provider.dart';
import 'package:digital_filipino_storybook/features/stories/models/story.dart';
import 'package:digital_filipino_storybook/features/stories/data/story_repository.dart';
import 'package:digital_filipino_storybook/features/stories/screens/reader_screen.dart';
import 'package:digital_filipino_storybook/features/stories/widgets/quiz_sheet.dart';

import 'helpers/app_fixture.dart';
import 'helpers/fakes.dart';
import 'helpers/load_fonts.dart';

class FailingWritesRepository extends FakeStoryRepository {
  FailingWritesRepository() : super(stories: [fixtureStory()]);
  bool failQuiz = false;
  bool failBookmark = false;
  bool failProgress = false;
  Completer<void>? quizGate;
  Completer<void>? bookmarkGate;
  int quizWrites = 0;
  int bookmarkWrites = 0;

  @override
  Future<void> recordQuizAttempt(
      {required int storyId,
      required int score,
      required int totalQuestions}) async {
    quizWrites++;
    await quizGate?.future;
    if (failQuiz) throw StateError('Storage unavailable');
    await super.recordQuizAttempt(
        storyId: storyId, score: score, totalQuestions: totalQuestions);
  }

  @override
  Future<void> toggleBookmark(int storyId) async {
    bookmarkWrites++;
    await bookmarkGate?.future;
    if (failBookmark) throw StateError('Storage unavailable');
    await super.toggleBookmark(storyId);
  }

  @override
  Future<void> updateProgress(
      {required int storyId,
      required int lastPage,
      required int totalPages,
      int secondsRead = 0,
      double completion = 0,
      bool markCompleted = false}) async {
    if (failProgress) throw StateError('Storage unavailable');
    await super.updateProgress(
        storyId: storyId,
        lastPage: lastPage,
        totalPages: totalPages,
        secondsRead: secondsRead,
        completion: completion,
        markCompleted: markCompleted);
  }
}

class CountingCatalogueRepository extends FakeStoryRepository {
  CountingCatalogueRepository() : super(stories: [fixtureStory()]);
  int searches = 0;
  int categoryReads = 0;
  @override
  Future<List<Story>> fetchStories(
      {String? search,
      String? categorySlug,
      bool? featuredOnly,
      int? limit}) async {
    searches++;
    return super.fetchStories(
        search: search,
        categorySlug: categorySlug,
        featuredOnly: featuredOnly,
        limit: limit);
  }

  @override
  Future<List<CategorySummary>> fetchCategories() async {
    categoryReads++;
    return super.fetchCategories();
  }
}

class PendingSpeechEngine extends RecordingSpeechEngine {
  final pending = <String, Completer<void>>{};
  @override
  Future<void> speak(String text) => (pending[text] = Completer<void>()).future;
}

class FailingBadges extends EmptyAchievementRepository {
  @override
  Future<int> quizAttemptCount() async =>
      throw StateError('Badge storage unavailable');
}

class PendingReadingState extends FakeStoryRepository {
  PendingReadingState() : super(stories: [fixtureStory()]);
  final gate = Completer<ReadingProgress?>();
  @override
  Future<ReadingProgress?> progressForStory(int storyId) => gate.future;
}

const question = QuizQuestion(
    id: 1,
    prompt: 'Pumili ng sagot.',
    options: ['Unang sagot', 'Ikalawang sagot'],
    correctIndex: 0);

void main() {
  setUpAll(loadAppFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('startup renders loading and recovers from failed initialization',
      (tester) async {
    var attempts = 0;
    var gate = Completer<void>();
    await tester.pumpWidget(AppStartup(
        initialize: () {
          attempts++;
          return gate.future;
        },
        child: const MaterialApp(home: Text('Handa na'))));
    expect(find.text('Inihahanda ang mga kuwento…'), findsOneWidget);
    gate.completeError(StateError('Database unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('Hindi mabuksan ang mga kuwento'), findsOneWidget);
    gate = Completer<void>();
    await tester.tap(find.text('Subukan muli'));
    await tester.pump();
    expect(attempts, 2);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Handa na'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'quiz waits for saving, retains answers on failure, and retries once',
      (tester) async {
    final repository = FailingWritesRepository()..failQuiz = true;
    repository.quizGate = Completer<void>();
    await tester.pumpWidget(fixtureApp(
        repository: repository,
        home: const Scaffold(
            body: QuizSheet(storyId: 1, questions: [question]))));
    await tester.tap(find.text('Unang sagot'));
    await tester.pump();
    await tester.tap(find.text('Ipasa ang sagot'));
    await tester.tap(find.text('Ipasa ang sagot'));
    await tester.pump();
    expect(find.text('Resulta'), findsNothing);
    expect(find.text('Sine-save ang mga sagot…'), findsOneWidget);
    repository.quizGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Hindi na-save ang mga sagot. Subukan muli.'),
        findsOneWidget);
    expect(repository.quizAttempts, isEmpty);
    repository.failQuiz = false;
    repository.quizGate = null;
    await tester.tap(find.text('Ipasa ang sagot'));
    await tester.pumpAndSettle();
    expect(find.text('Resulta'), findsOneWidget);
    expect(repository.quizAttempts, hasLength(1));
    expect(repository.quizAttempts.single.score, 1);
    expect(repository.quizWrites, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('badge failure does not duplicate an already saved quiz attempt',
      (tester) async {
    final repository = FailingWritesRepository();
    await tester.pumpWidget(fixtureApp(
        repository: repository,
        achievementRepository: FailingBadges(),
        home: const Scaffold(
            body: QuizSheet(storyId: 1, questions: [question]))));
    await tester.tap(find.text('Unang sagot'));
    await tester.pump();
    await tester.tap(find.text('Ipasa ang sagot'));
    await tester.pumpAndSettle();
    expect(find.text('Resulta'), findsOneWidget);
    expect(find.text('Ipasa ang sagot'), findsNothing);
    expect(repository.quizAttempts, hasLength(1));
    expect(find.textContaining('Na-save ang mga sagot.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('failed bookmark rolls back; repeated taps share one write; retry works',
      () async {
    final repository = FailingWritesRepository()..failBookmark = true;
    repository.bookmarkGate = Completer<void>();
    final provider = ProgressProvider(repository: repository);
    addTearDown(provider.dispose);
    final first = provider.toggleBookmark(1);
    final repeated = provider.toggleBookmark(1);
    expect(identical(first, repeated), isTrue);
    expect(provider.isBookmarked(1), isTrue);
    expect(provider.isBookmarkSaving(1), isTrue);
    final failed = expectLater(first, throwsStateError);
    repository.bookmarkGate!.complete();
    await failed;
    expect(provider.isBookmarked(1), isFalse);
    expect(provider.isBookmarkSaving(1), isFalse);
    expect(repository.bookmarkWrites, 1);
    repository.failBookmark = false;
    repository.bookmarkGate = null;
    await provider.toggleBookmark(1);
    expect(provider.isBookmarked(1), isTrue);
    expect(repository.bookmarks, contains(1));
  });

  testWidgets(
      'opening last page does not finish; finish retries and records final-page time',
      (tester) async {
    final repository = FailingWritesRepository();
    repository.progress.add(const ReadingProgress(
        storyId: 1, currentPage: 5, totalPages: 5, percentage: 1));
    await tester.pumpWidget(fixtureApp(
        repository: repository, home: const ReaderScreen(storyId: 1)));
    await tester.pumpAndSettle();
    expect(repository.progress.single.isCompleted, isFalse);
    expect(find.text('Tapos na'), findsOneWidget);
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1100)));
    repository.failProgress = true;
    await tester.tap(find.text('Tapos na'));
    await tester.pumpAndSettle();
    expect(repository.progress.single.isCompleted, isFalse);
    expect(
        find.text('Hindi na-save ang pagbasa. Subukan muli.'), findsOneWidget);
    repository.failProgress = false;
    await tester.tap(find.text('Tapos na'));
    await tester.pumpAndSettle();
    expect(repository.progress.single.isCompleted, isTrue);
    expect(repository.progress.single.totalReadingSeconds,
        greaterThanOrEqualTo(1));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(repository.progress.single.isCompleted, isTrue);
    expect(tester.takeException(), isNull);
  });

  test(
      'Home totals exceed display caps and unfinished stories use reading recency',
      () async {
    final repository = FakeStoryRepository(
        stories: List.generate(10, (i) => fixtureStory(id: i + 1)),
        progress: List.generate(
            10,
            (i) => ReadingProgress(
                storyId: i + 1,
                currentPage: i < 7 ? 5 : 2,
                totalPages: 5,
                percentage: i < 7 ? 1 : .4,
                completedAt: i < 7 ? DateTime(2026) : null,
                lastReadAt: DateTime(2026, 1, i + 1))));
    final provider = HomeProvider(repository: repository);
    addTearDown(provider.dispose);
    await provider.load();
    expect(provider.completedStories, hasLength(6));
    expect(provider.completedCount, 7);
    expect(provider.continueReading.map((entry) => entry.story.id), [10, 9, 8]);
    expect(provider.spotlight, isNull);
    expect(provider.moreToRead, isEmpty);
  });

  testWidgets('debounced search runs the latest query and reuses categories',
      (tester) async {
    final repository = CountingCatalogueRepository();
    final provider = DiscoverProvider(repository: repository);
    addTearDown(provider.dispose);
    await provider.load();
    provider.searchDebounced('p');
    await tester.pump(const Duration(milliseconds: 100));
    provider.searchDebounced('pa');
    await tester.pump(const Duration(milliseconds: 100));
    provider.searchDebounced('pagong');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(repository.searches, 2);
    expect(repository.categoryReads, 1);
    expect(provider.query, 'pagong');
    provider.searchDebounced('missing');
    await provider.clearFilters();
    await tester.pump(const Duration(milliseconds: 300));
    expect(provider.hasFilters, isFalse);
    expect(provider.results, hasLength(1));
    expect(repository.searches, 3);
  });

  test('reading filters compose with search and clear together', () async {
    final provider =
        DiscoverProvider(repository: CountingCatalogueRepository());
    addTearDown(provider.dispose);
    await provider.load();
    provider.setReadingFilters(difficulty: 'Madali', maxMinutes: 4);
    expect(provider.results, isEmpty);
    expect(provider.hasFilters, isTrue);
    provider.setReadingFilters(difficulty: 'Madali', maxMinutes: 5);
    expect(provider.results, hasLength(1));
    await provider.search('missing');
    expect(provider.results, isEmpty);
    await provider.clearFilters();
    expect(provider.difficulty, isNull);
    expect(provider.maxMinutes, isNull);
    expect(provider.results, hasLength(1));
  });

  testWidgets('tab switching preserves Library selection and Discover query',
      (tester) async {
    final router = createAppRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(fixtureApp(
        repository: FakeStoryRepository(stories: [fixtureStory()]),
        router: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Koleksyon'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'pagong');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    final tabs = tester.widget<TabBar>(find.descendant(
        of: find.byType(LibraryScreen), matching: find.byType(TabBar)));
    expect(tabs.controller!.index, 2);
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'pagong');
    expect(tester.takeException(), isNull);
  });

  test('compact illustration preference survives settings reload', () async {
    final settings = ReadingSettingsProvider();
    await settings.setCompactIllustrations(true);
    final restored = ReadingSettingsProvider();
    await restored.load();
    expect(restored.compactIllustrations, isTrue);
    settings.dispose();
    restored.dispose();
  });

  test('refreshing bookmarks preserves a pending optimistic selection',
      () async {
    final repository = FailingWritesRepository()
      ..bookmarkGate = Completer<void>();
    final provider = ProgressProvider(repository: repository);
    addTearDown(provider.dispose);
    final save = provider.toggleBookmark(1);
    await provider.loadBookmarks();
    expect(provider.isBookmarked(1), isTrue);
    repository.bookmarkGate!.complete();
    await save;
    expect(repository.bookmarks, contains(1));
  });

  testWidgets(
      'returning to preserved Home and Profile refreshes reading totals',
      (tester) async {
    final repository = FakeStoryRepository(stories: [fixtureStory()]);
    final router = createAppRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(fixtureApp(repository: repository, router: router));
    await tester.pumpAndSettle();
    expect(find.text('0 tapos'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await repository.updateProgress(
        storyId: 1,
        lastPage: 5,
        totalPages: 5,
        completion: 1,
        markCompleted: true);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(
        tester
            .element(find.byType(ProfileScreen))
            .read<ProfileProvider>()
            .stats
            .completedStories,
        1);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('1 tapos'), findsOneWidget);
  });

  testWidgets('switching tabs preserves Home scroll position', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = createAppRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(fixtureApp(
        repository: FakeStoryRepository(stories: [
          fixtureStory(),
          fixtureStory(id: 2)
        ], progress: const [
          ReadingProgress(
              storyId: 2, currentPage: 2, totalPages: 5, percentage: .4)
        ]),
        router: router));
    await tester.pumpAndSettle();
    await tester.drag(
        find.byType(CustomScrollView).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    final scroll = tester.state<ScrollableState>(find
        .descendant(
            of: find.byType(CustomScrollView).first,
            matching: find.byType(Scrollable))
        .first);
    final offset = scroll.position.pixels;
    expect(offset, greaterThan(0));
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(scroll.position.pixels, closeTo(offset, .1));
  });

  testWidgets('reader loading in the background does not count background time',
      (tester) async {
    final repository = PendingReadingState();
    addTearDown(() => tester.binding
        .handleAppLifecycleStateChanged(AppLifecycleState.resumed));
    await tester.pumpWidget(fixtureApp(
        repository: repository, home: const ReaderScreen(storyId: 1)));
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    repository.gate.complete(null);
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1100)));
    // Paused bindings don't render disposal frames. Resume before unmounting;
    // any incorrectly counted background time would still be in the ledger.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(repository.progress.single.totalReadingSeconds, 0);
    expect(tester.takeException(), isNull);
  });

  test('an old narration completion cannot clear newer speech state', () async {
    final engine = PendingSpeechEngine();
    final narration = NarrationService(engine: engine);
    addTearDown(narration.dispose);
    final first = narration.speakPage(pageNumber: 1, text: 'First');
    await Future<void>.delayed(Duration.zero);
    final second = narration.speakPage(pageNumber: 2, text: 'Second');
    await Future<void>.delayed(Duration.zero);
    engine.pending['First']!.complete();
    await first;
    expect(narration.isSpeakingPage(2), isTrue);
    engine.pending['Second']!.complete();
    await second;
    expect(narration.isSpeaking, isFalse);
  });

  test('pending narration completion after disposal sends no notifications',
      () async {
    final engine = PendingSpeechEngine();
    final narration = NarrationService(engine: engine);
    var notifications = 0;
    narration.addListener(() => notifications++);
    final speaking = narration.speakPage(pageNumber: 1, text: 'Pending');
    await Future<void>.delayed(Duration.zero);
    narration.dispose();
    final before = notifications;
    engine.pending['Pending']!.complete();
    await speaking;
    expect(notifications, before);
  });

  test('native TTS rejects a nonthrowing unsupported-language response',
      () async {
    const channel = MethodChannel('flutter_tts');
    testerBinding() =>
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    testerBinding().setMockMethodCallHandler(channel,
        (call) async => call.method == 'isLanguageAvailable' ? false : 1);
    addTearDown(() => testerBinding().setMockMethodCallHandler(channel, null));
    await expectLater(
        TtsSpeechEngine().configure(languageCode: 'fil-PH', rate: .45),
        throwsUnsupportedError);
  });

  for (final offline in [false, true]) {
    test(
        'Android TTS ${offline ? 'selects an installed offline voice' : 'rejects network-only voices'}',
        () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      const channel = MethodChannel('flutter_tts');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      Map<dynamic, dynamic>? selectedVoice;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'isLanguageAvailable') return true;
        if (call.method == 'getVoices') {
          return [
            {
              'name': 'Fixture voice',
              'locale': 'fil-PH',
              'network_required': offline ? '0' : '1',
              'features': ''
            },
          ];
        }
        if (call.method == 'setVoice') selectedVoice = call.arguments as Map;
        return 1;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final configuration =
          TtsSpeechEngine().configure(languageCode: 'fil-PH', rate: .45);
      if (offline) {
        await configuration;
        expect(selectedVoice?['name'], 'Fixture voice');
      } else {
        await expectLater(configuration, throwsUnsupportedError);
        expect(selectedVoice, isNull);
      }
    });
  }
}

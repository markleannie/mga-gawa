import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digital_filipino_storybook/app/router.dart';
import 'package:digital_filipino_storybook/features/stories/models/story.dart';
import 'package:digital_filipino_storybook/features/stories/screens/reader_screen.dart';
import 'package:digital_filipino_storybook/features/stories/screens/story_detail_screen.dart';
import 'package:digital_filipino_storybook/shared/widgets/story_card.dart';
import 'helpers/app_fixture.dart';
import 'helpers/fakes.dart';

class DelayedProgressRepository extends FakeStoryRepository {
  DelayedProgressRepository({int page = 3, int pages = 5})
      : super(
          stories: [fixtureStory(pages: pages)],
          progress: [
            ReadingProgress(
                storyId: 1, currentPage: page, totalPages: 5, percentage: .6)
          ],
        );
  Completer<void>? writeGate;
  bool failSave = false;
  final recordedSeconds = <int>[];
  @override
  Future<void> updateProgress(
      {required int storyId,
      required int lastPage,
      required int totalPages,
      int secondsRead = 0,
      double completion = 0,
      bool markCompleted = false}) async {
    await writeGate?.future;
    if (failSave) throw StateError('Storage unavailable');
    recordedSeconds.add(secondsRead);
    await super.updateProgress(
        storyId: storyId,
        lastPage: lastPage,
        totalPages: totalPages,
        secondsRead: secondsRead,
        completion: completion,
        markCompleted: markCompleted);
  }
}

void main() {
  for (final savedPage in [1, 3, 99]) {
    testWidgets('restores visible page and narration for saved page $savedPage',
        (tester) async {
      final repository = DelayedProgressRepository(page: savedPage);
      final speech = RecordingSpeechEngine();
      await tester.pumpWidget(fixtureApp(
          repository: repository,
          home: const ReaderScreen(storyId: 1),
          speech: speech));
      await tester.pumpAndSettle();
      final expected = savedPage.clamp(1, 5);
      final view = tester.widget<PageView>(find.byType(PageView));
      expect(view.controller!.page, (expected - 1).toDouble());
      expect(find.text('Pahina $expected ng 5'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.volume_up_outlined));
      await tester.pumpAndSettle();
      expect(speech.spoken.single, contains('Nilalaman ng pahina $expected.'));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(repository.progress.single.currentPage, expected);
      expect(tester.takeException(), isNull);
    });
  }

  for (final origin in ['/', '/discover', '/library']) {
    testWidgets(
        'returns through reader and detail to $origin with updated progress',
        (tester) async {
      final repository = DelayedProgressRepository();
      final router = createAppRouter(initialLocation: origin);
      addTearDown(router.dispose);
      await tester
          .pumpWidget(fixtureApp(repository: repository, router: router));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(StoryCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(StoryDetailScreen), findsOneWidget);
      expect(router.canPop(), isTrue);
      await tester.ensureVisible(find.text('Ipagpatuloy ang pagbasa'));
      await tester.tap(find.text('Ipagpatuloy ang pagbasa'));
      await tester.pumpAndSettle();
      expect(find.byType(ReaderScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Susunod na pahina'));
      await tester.pumpAndSettle();
      repository.writeGate = Completer<void>();
      await tester.tap(find.byType(BackButton));
      await tester.pump();
      expect(find.byType(ReaderScreen), findsOneWidget,
          reason: 'stay in reader until progress is durably saved');
      repository.writeGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(StoryDetailScreen), findsOneWidget);
      expect(repository.progress.single.currentPage, 4);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, origin);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('system back saves progress; failed save permits retry',
      (tester) async {
    final repository = DelayedProgressRepository();
    final router = createAppRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(fixtureApp(repository: repository, router: router));
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/reader/1'));
    await tester.pumpAndSettle();
    repository.failSave = true;
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ReaderScreen), findsOneWidget);
    expect(find.text('Hindi na-save ang pagbasa. Subukan muli bago bumalik.'),
        findsOneWidget);
    repository.failSave = false;
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ReaderScreen), findsNothing);
    expect(repository.progress.single.currentPage, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('background and disposal saves do not duplicate elapsed time',
      (tester) async {
    final repository = DelayedProgressRepository();
    await tester.pumpWidget(fixtureApp(
        repository: repository, home: const ReaderScreen(storyId: 1)));
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1100)));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();
    expect(repository.recordedSeconds, isNotEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(
        repository.recordedSeconds
            .fold<int>(0, (total, value) => total + value),
        inInclusiveRange(1, 2));
    expect(repository.recordedSeconds.last, 0);
    expect(tester.takeException(), isNull);
  });
}

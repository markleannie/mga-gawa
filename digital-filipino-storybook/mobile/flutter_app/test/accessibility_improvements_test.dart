import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digital_filipino_storybook/app/app_startup.dart';
import 'package:digital_filipino_storybook/app/router.dart';
import 'package:digital_filipino_storybook/features/discover/screens/discover_screen.dart';
import 'package:digital_filipino_storybook/features/stories/models/story.dart';
import 'package:digital_filipino_storybook/features/stories/screens/reader_screen.dart';
import 'package:digital_filipino_storybook/features/stories/widgets/quiz_sheet.dart';
import 'helpers/app_fixture.dart';
import 'helpers/fakes.dart';
import 'helpers/load_fonts.dart';

class UnavailableProgressRepository extends FakeStoryRepository {
  UnavailableProgressRepository()
      : super(stories: [
          fixtureStory()
        ], progress: const [
          ReadingProgress(
              storyId: 1, currentPage: 5, totalPages: 5, percentage: 1),
        ]);
  @override
  Future<void> updateProgress(
          {required int storyId,
          required int lastPage,
          required int totalPages,
          int secondsRead = 0,
          double completion = 0,
          bool markCompleted = false}) async =>
      throw StateError('Storage unavailable');
}

void main() {
  setUpAll(loadAppFonts);
  for (final dark in [false, true]) {
    for (final size in [
      const Size(320, 640),
      const Size(844, 390),
      const Size(1024, 1366)
    ]) {
      for (final flow in ['filters', 'reader save error', 'quiz results']) {
        testWidgets('$flow at 200% text, $size, dark=$dark', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final repository = flow == 'reader save error'
              ? UnavailableProgressRepository()
              : FakeStoryRepository(stories: [fixtureStory()]);
          await tester.pumpWidget(fixtureApp(
              repository: repository,
              scale: 2,
              dark: dark,
              home: flow == 'filters'
                  ? const DiscoverScreen()
                  : flow == 'reader save error'
                      ? const ReaderScreen(storyId: 1)
                      : const Scaffold(
                          body: QuizSheet(storyId: 1, questions: [
                          QuizQuestion(
                              id: 1,
                              prompt: 'Pumili ng sagot.',
                              options: ['Unang sagot', 'Ikalawang sagot'],
                              correctIndex: 0),
                        ]))));
          await tester.pumpAndSettle();
          if (flow == 'filters') {
            await tester.tap(find.byTooltip('Antas at haba ng pagbasa'));
            await tester.pumpAndSettle();
            await tester.ensureVisible(find.text('Ipakita ang 1 kuwento'));
            await tester.pumpAndSettle();
            expect(find.text('Pumili ng babasahin'), findsOneWidget);
          } else if (flow == 'reader save error') {
            await tester.tap(find.text('Tapos na'));
            await tester.pumpAndSettle();
            expect(find.text('Hindi na-save ang pagbasa. Subukan muli.'),
                findsOneWidget);
          } else {
            await tester.ensureVisible(find.text('Unang sagot'));
            await tester.tap(find.text('Unang sagot'));
            await tester.pump();
            await tester.ensureVisible(find.text('Ipasa ang sagot'));
            await tester.tap(find.text('Ipasa ang sagot'));
            await tester.pumpAndSettle();
            await tester.ensureVisible(find.text('Perpekto ang iyong sagot!'));
            await tester.pumpAndSettle();
            expect(repository.quizAttempts, hasLength(1));
          }
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        });
      }
    }

    testWidgets('filter sheet is usable with keyboard open at 200%, dark=$dark',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(fixtureApp(
          repository: FakeStoryRepository(stories: [fixtureStory()]),
          home: const DiscoverScreen(),
          scale: 2,
          dark: dark,
          keyboardHeight: 280));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Antas at haba ng pagbasa'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Ipakita ang 1 kuwento'));
      await tester.tap(find.text('Ipakita ang 1 kuwento'));
      await tester.pumpAndSettle();
      expect(find.text('Pumili ng babasahin'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all four routed tabs fit at 200% text, dark=$dark',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = createAppRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(fixtureApp(
          repository: FakeStoryRepository(stories: [fixtureStory()]),
          router: router,
          scale: 2,
          dark: dark));
      await tester.pumpAndSettle();
      for (final name in ['Discover', 'Library', 'Profile', 'Home']) {
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('startup recovery fits a small screen at 200%, dark=$dark',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.platformBrightnessTestValue =
          dark ? Brightness.dark : Brightness.light;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final gate = Completer<void>();
      await tester.pumpWidget(AppStartup(
          initialize: () => gate.future,
          child: const MaterialApp(home: Text('Ready fixture'))));
      gate.completeError(StateError('Storage unavailable'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Subukan muli'));
      expect(tester.takeException(), isNull);
    });
  }
}

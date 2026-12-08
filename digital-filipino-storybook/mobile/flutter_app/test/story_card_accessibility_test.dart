import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digital_filipino_storybook/features/discover/screens/discover_screen.dart';
import 'package:digital_filipino_storybook/features/home/screens/home_screen.dart';
import 'package:digital_filipino_storybook/features/library/screens/library_screen.dart';
import 'package:digital_filipino_storybook/features/profile/screens/profile_screen.dart';
import 'package:digital_filipino_storybook/features/stories/models/story.dart';
import 'package:digital_filipino_storybook/features/stories/screens/reader_screen.dart';
import 'package:digital_filipino_storybook/features/stories/data/story_repository.dart';
import 'package:digital_filipino_storybook/shared/widgets/story_card.dart';
import 'helpers/app_fixture.dart';
import 'helpers/fakes.dart';
import 'helpers/load_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);
  for (final dark in [false, true]) {
    for (final size in [
      const Size(320, 640),
      const Size(844, 390),
      const Size(1024, 1366)
    ]) {
      for (final screen in [
        'home',
        'discover',
        'reader',
        'library',
        'profile'
      ]) {
        testWidgets('$screen at 200% text, $size, dark=$dark', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final repository = FakeStoryRepository(
            stories: [fixtureStory(), fixtureStory(id: 2)],
            progress: const [
              ReadingProgress(
                  storyId: 1, currentPage: 3, totalPages: 5, percentage: .6)
            ],
            categories: const [
              CategorySummary(
                  id: 1,
                  slug: 'folklore',
                  name: 'Folklore',
                  description: '',
                  storyCount: 2)
            ],
          );
          await tester.pumpWidget(fixtureApp(
              repository: repository,
              dark: dark,
              scale: 2,
              home: switch (screen) {
                'home' => const HomeScreen(),
                'discover' => const DiscoverScreen(),
                'library' => const LibraryScreen(),
                'profile' => const ProfileScreen(),
                _ => const ReaderScreen(storyId: 1),
              }));
          await tester.pumpAndSettle();
          if (screen != 'reader') {
            final scroll = screen == 'home' || screen == 'discover'
                ? find.byType(CustomScrollView).first
                : find.byType(ListView).first;
            for (var step = 0; step < 4; step++) {
              await tester.drag(scroll, const Offset(0, -350));
              await tester.pumpAndSettle();
            }
          }
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        });
      }
    }

    testWidgets('Discover keyboard-open layout, dark=$dark', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(fixtureApp(
        repository: FakeStoryRepository(stories: [fixtureStory()]),
        home: const DiscoverScreen(),
        dark: dark,
        scale: 2,
        keyboardHeight: 280,
      ));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'pagong');
      await tester.pumpAndSettle();
      expect(find.text('1 kuwento'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final variant in [
      StoryCardVariant.horizontal,
      StoryCardVariant.compact
    ]) {
      testWidgets('$variant long text at 200%, dark=$dark', (tester) async {
        await tester.pumpWidget(fixtureApp(
          repository: FakeStoryRepository(),
          dark: dark,
          scale: 2,
          home: Scaffold(
              body: SingleChildScrollView(
                  child: SizedBox(
            width: 264,
            child: StoryCard(
                story: fixtureStory(),
                variant: variant,
                showProgress: true,
                progress: .6,
                showBookmark: true,
                onBookmark: () {}),
          ))),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}

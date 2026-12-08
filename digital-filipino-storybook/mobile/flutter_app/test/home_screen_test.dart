import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:digital_filipino_storybook/core/theme/theme_provider.dart';
import 'package:digital_filipino_storybook/features/home/providers/home_provider.dart';
import 'package:digital_filipino_storybook/features/home/screens/home_screen.dart';
import 'package:digital_filipino_storybook/features/stories/data/story_repository.dart';
import 'package:digital_filipino_storybook/features/stories/models/story.dart';

import 'helpers/fakes.dart';

/// Widths of the phone sizes the layout must support: small Android, the
/// common 360/390 class, and the tall-and-narrow sizes in between.
const _phoneWidths = [360.0, 375.0, 390.0, 412.0, 430.0];

Story _story({
  required int id,
  String title = 'Ang Basahing Gabi',
  bool isFeatured = false,
  int readCount = 0,
}) {
  return Story(
    id: id,
    title: title,
    slug: 'basahing-gabi-$id',
    description: 'Isang kuwento tungkol sa katapangan.',
    coverAsset: '',
    author: 'Lola Remedios',
    category: 'Folklore',
    language: 'Filipino',
    difficulty: 'Madali',
    minAge: 5,
    maxAge: 9,
    estimatedReadingMinutes: 5,
    isFeatured: isFeatured,
    readCount: readCount,
    averageRating: 4.5,
  );
}

Widget _app(HomeProvider provider) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
      ChangeNotifierProvider<HomeProvider>.value(value: provider),
    ],
    child: const MaterialApp(home: HomeScreen()),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home shows an empty state when nothing is seeded',
      (tester) async {
    final provider = HomeProvider(repository: FakeStoryRepository());
    await tester.pumpWidget(_app(provider));
    await tester.pumpAndSettle();

    expect(find.text('Wala pang kuwento'), findsOneWidget);
    expect(find.text('Anong kuwento ang babasahin mo ngayon?'), findsOneWidget);
  });

  testWidgets('home renders real progress instead of a placeholder',
      (tester) async {
    final provider = HomeProvider(
      repository: FakeStoryRepository(
        stories: [_story(id: 1), _story(id: 2, isFeatured: true)],
        progress: [
          const ReadingProgress(
            storyId: 1,
            currentPage: 2,
            totalPages: 5,
            percentage: 0.4,
          ),
        ],
        categories: const [
          CategorySummary(
            id: 1,
            slug: 'folklore',
            name: 'Folklore',
            description: 'Mga kuwento ng ninuno',
            storyCount: 2,
          ),
        ],
      ),
    );

    await tester.pumpWidget(_app(provider));
    await tester.pumpAndSettle();

    expect(find.text('Magpatuloy'), findsOneWidget);
    expect(find.text('Ang Basahing Gabi'), findsWidgets);
    // Progress comes from SQLite, not a hardcoded fraction.
    final progressBar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator).first,
    );
    expect(progressBar.value, closeTo(0.4, 0.001));
    expect(find.text('Pahina 2 ng 5'), findsOneWidget);
    expect(find.text('Pahina 2 ng 0'), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Folklore'), findsOneWidget);
  });

  for (final width in _phoneWidths) {
    testWidgets('home lays out without overflow at ${width.toInt()}px',
        (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final provider = HomeProvider(
        repository: FakeStoryRepository(
          stories: List.generate(
            6,
            (index) => _story(
              id: index + 1,
              isFeatured: index.isEven,
              readCount: index * 10,
            ),
          ),
          progress: [
            const ReadingProgress(
              storyId: 1,
              currentPage: 3,
              totalPages: 5,
              percentage: 0.6,
            ),
            ReadingProgress(
              storyId: 2,
              currentPage: 5,
              totalPages: 5,
              percentage: 1,
              completedAt: DateTime.fromMillisecondsSinceEpoch(0),
            ),
          ],
        ),
      );

      await tester.pumpWidget(_app(provider));
      await tester.pumpAndSettle();

      // Slivers build lazily, so scroll to the bottom to lay out every
      // section. A RenderFlex overflow would fail the test on its own.
      final scrollView = find.byType(CustomScrollView);
      for (var step = 0; step < 10; step++) {
        await tester.drag(scrollView, const Offset(0, -400));
        await tester.pumpAndSettle();
      }

      expect(find.text('Tapos Na'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

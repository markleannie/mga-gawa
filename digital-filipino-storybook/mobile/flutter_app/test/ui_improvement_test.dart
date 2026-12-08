import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digital_filipino_storybook/core/achievements/achievement_service.dart';
import 'package:digital_filipino_storybook/features/discover/providers/discover_provider.dart';
import 'package:digital_filipino_storybook/features/discover/screens/discover_screen.dart';
import 'package:digital_filipino_storybook/features/home/providers/home_provider.dart';
import 'package:digital_filipino_storybook/features/library/screens/library_screen.dart';
import 'package:digital_filipino_storybook/features/stories/data/story_repository.dart';
import 'package:digital_filipino_storybook/features/stories/models/story.dart';
import 'helpers/app_fixture.dart';
import 'helpers/fakes.dart';

void main() {
  test('home spotlight and browsing avoid stories already displayed', () async {
    final provider = HomeProvider(
        repository: FakeStoryRepository(
      stories: [fixtureStory(), fixtureStory(id: 2), fixtureStory(id: 3)],
      progress: const [
        ReadingProgress(
            storyId: 1, currentPage: 3, totalPages: 5, percentage: .6)
      ],
    ));
    await provider.load();
    expect(provider.spotlight!.id, 2);
    expect(provider.moreToRead.map((story) => story.id), [3]);
    provider.dispose();
  });

  test('quiz badge progress counts quiz attempts instead of completed stories',
      () {
    const badge = AchievementSummary(
        code: 'pambasa',
        name: 'Quiz',
        description: '',
        emoji: '',
        threshold: 5,
        isUnlocked: false);
    expect(badge.progressFor(10, quizAttempts: 2), .4);
    expect(badge.currentFor(10, quizAttempts: 2), 2);
    expect(badge.progressFor(0, quizAttempts: 5), 1);
    const first = AchievementSummary(
        code: 'unang_kuwento',
        name: 'First',
        description: '',
        emoji: '',
        threshold: 99,
        isUnlocked: false);
    expect(first.progressFor(1), 1,
        reason: 'target must match the actual unlock rule');
  });

  testWidgets('Lahat resets category while retaining search text',
      (tester) async {
    final repository = FakeStoryRepository(stories: [
      fixtureStory()
    ], categories: const [
      CategorySummary(
          id: 1,
          slug: 'folklore',
          name: 'Folklore',
          description: '',
          storyCount: 1),
    ]);
    final provider = DiscoverProvider(repository: repository);
    addTearDown(provider.dispose);
    await tester.pumpWidget(fixtureApp(
        repository: repository,
        discover: provider,
        home: const DiscoverScreen(initialCategorySlug: 'folklore')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'pagong');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lahat'));
    await tester.pumpAndSettle();
    expect(provider.categorySlug, isNull);
    expect(provider.query, 'pagong');
    expect(provider.results, hasLength(1));
  });

  testWidgets('collection creation is contextual and story membership persists',
      (tester) async {
    final repository = FakeStoryRepository(stories: [fixtureStory()]);
    await tester.pumpWidget(
        fixtureApp(repository: repository, home: const LibraryScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.text('Koleksyon'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bagong koleksyon'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Mga Paborito');
    await tester.pumpAndSettle();
    await tester.tap(find.text('I-save'));
    await tester.pumpAndSettle();
    expect(repository.collections.single.name, 'Mga Paborito');
    await tester.tap(find.text('Mga Paborito'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pumili ng kuwento'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    expect(
        await repository.storiesInCollection(repository.collections.single.id),
        [1]);
    expect(tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'offline view lists the bundled catalogue without download actions',
      (tester) async {
    final repository =
        FakeStoryRepository(stories: [fixtureStory(), fixtureStory(id: 2)]);
    await tester.pumpWidget(
        fixtureApp(repository: repository, home: const LibraryScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offline'));
    await tester.pumpAndSettle();
    expect(find.text('Handa kahit walang internet'), findsOneWidget);
    expect(find.text('2 kuwento ang kasama sa app at nasa device na ito.'),
        findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });
}

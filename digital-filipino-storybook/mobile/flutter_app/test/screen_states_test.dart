import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digital_filipino_storybook/features/discover/screens/discover_screen.dart';
import 'package:digital_filipino_storybook/features/library/screens/library_screen.dart';
import 'package:digital_filipino_storybook/features/stories/models/story.dart';
import 'package:digital_filipino_storybook/features/stories/providers/story_provider.dart';
import 'package:digital_filipino_storybook/features/stories/screens/reader_screen.dart';
import 'helpers/app_fixture.dart';
import 'helpers/fakes.dart';

class UnavailableRepository extends FakeStoryRepository {
  bool fail = true;
  @override
  Future<List<Story>> fetchStories(
      {String? search,
      String? categorySlug,
      bool? featuredOnly,
      int? limit}) async {
    if (fail) throw StateError('Storage unavailable');
    return [fixtureStory()];
  }
}

class PendingRepository extends FakeStoryRepository {
  final gate = Completer<List<Story>>();
  @override
  Future<List<Story>> fetchStories(
          {String? search,
          String? categorySlug,
          bool? featuredOnly,
          int? limit}) =>
      gate.future;
}

class ReorderedStories extends FakeStoryRepository {
  final pending = <int, Completer<Story?>>{};
  @override
  Future<Story?> fetchStoryById(int id) =>
      (pending[id] = Completer<Story?>()).future;
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('Discover loading transitions into content, dark=$dark',
        (tester) async {
      final repository = PendingRepository();
      await tester.pumpWidget(fixtureApp(
          repository: repository, home: const DiscoverScreen(), dark: dark));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      repository.gate.complete([fixtureStory()]);
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text(fixtureStory().title), findsOneWidget);
    });
    testWidgets('Discover empty state, dark=$dark', (tester) async {
      await tester.pumpWidget(fixtureApp(
          repository: FakeStoryRepository(),
          home: const DiscoverScreen(),
          dark: dark));
      await tester.pumpAndSettle();
      expect(find.text('Walang nahanap'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    for (final screen in ['discover', 'library']) {
      testWidgets('$screen error retries successfully, dark=$dark',
          (tester) async {
        final repository = UnavailableRepository();
        await tester.pumpWidget(fixtureApp(
            repository: repository,
            dark: dark,
            home: screen == 'discover'
                ? const DiscoverScreen()
                : const LibraryScreen()));
        await tester.pumpAndSettle();
        expect(find.text('May problema'), findsOneWidget);
        repository.fail = false;
        await tester.tap(find.text('Subukan muli'));
        await tester.pumpAndSettle();
        expect(find.text('May problema'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
    testWidgets(
        'missing reader story is readable and does not hang, dark=$dark',
        (tester) async {
      await tester.pumpWidget(fixtureApp(
          repository: FakeStoryRepository(),
          home: const ReaderScreen(storyId: 99),
          dark: dark));
      await tester.pumpAndSettle();
      expect(find.text('Hindi mahanap ang kuwentong ito.'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
    testWidgets('reader settings fit landscape at 200%, dark=$dark',
        (tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(fixtureApp(
          repository: FakeStoryRepository(stories: [fixtureStory()]),
          home: const ReaderScreen(storyId: 1),
          dark: dark,
          scale: 2));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Mga setting ng pagbasa'));
      await tester.pumpAndSettle();
      expect(find.text('Ayusin ang pagbasa'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  }
  test('slow earlier story load cannot overwrite the latest selection',
      () async {
    final repository = ReorderedStories();
    final provider = StoryProvider(repository: repository);
    final first = provider.loadStory(1);
    final second = provider.loadStory(2);
    repository.pending[2]!.complete(fixtureStory(id: 2));
    await second;
    repository.pending[1]!.complete(fixtureStory(id: 1));
    await first;
    expect(provider.selectedStory!.id, 2);
    expect(provider.isLoading, isFalse);
    provider.dispose();
  });
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digital_filipino_storybook/features/discover/providers/discover_provider.dart';
import 'package:digital_filipino_storybook/features/discover/screens/discover_screen.dart';
import 'package:digital_filipino_storybook/features/stories/models/story.dart';
import 'helpers/app_fixture.dart';
import 'helpers/fakes.dart';

class ReorderedSearchRepository extends FakeStoryRepository {
  final pending = <String, Completer<List<Story>>>{};
  @override
  Future<List<Story>> fetchStories(
      {String? search, String? categorySlug, bool? featuredOnly, int? limit}) {
    return (pending[search ?? ''] = Completer<List<Story>>()).future;
  }
}

void main() {
  testWidgets('clear button clears visible query and search results filter',
      (tester) async {
    final repository = FakeStoryRepository(stories: [fixtureStory()]);
    final provider = DiscoverProvider(repository: repository);
    addTearDown(provider.dispose);
    await tester.pumpWidget(fixtureApp(
        repository: repository,
        discover: provider,
        home: const DiscoverScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'pagong');
    await tester.pumpAndSettle();
    expect(provider.query, 'pagong');
    await tester.tap(find.byTooltip('Alisin ang paghahanap'));
    await tester.pumpAndSettle();
    expect(provider.query, '');
    expect(provider.hasFilters, isFalse);
    expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text, '');
    expect(provider.results, hasLength(1));
  });

  testWidgets('empty-result reset clears controller and all filters',
      (tester) async {
    final repository = FakeStoryRepository(stories: [fixtureStory()]);
    final provider = DiscoverProvider(repository: repository);
    addTearDown(provider.dispose);
    await tester.pumpWidget(fixtureApp(
        repository: repository,
        discover: provider,
        home: const DiscoverScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'not-a-story');
    await tester.pumpAndSettle();
    expect(find.text('Walang nahanap'), findsOneWidget);
    await tester.tap(find.text('Alisin ang filter'));
    await tester.pumpAndSettle();
    expect(provider.hasFilters, isFalse);
    expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text, '');
    expect(find.text('Walang nahanap'), findsNothing);
  });

  testWidgets(
      'retained query initializes field and normal typing preserves cursor',
      (tester) async {
    final repository = FakeStoryRepository(stories: [fixtureStory()]);
    final provider = DiscoverProvider(repository: repository);
    await provider.search('pagong');
    addTearDown(provider.dispose);
    await tester.pumpWidget(fixtureApp(
        repository: repository,
        discover: provider,
        home: const DiscoverScreen()));
    await tester.pumpAndSettle();
    final controller =
        tester.widget<TextField>(find.byType(TextField)).controller!;
    expect(controller.text, 'pagong');
    controller.selection = const TextSelection.collapsed(offset: 2);
    tester.widget<TextField>(find.byType(TextField)).onChanged!('pagong');
    await tester.pumpAndSettle();
    expect(controller.selection.baseOffset, 2);
    await provider.clearFilters();
    await tester.pumpAndSettle();
    expect(controller.text, '');
  });

  test('a slow earlier search cannot replace the latest results', () async {
    final repository = ReorderedSearchRepository();
    final provider = DiscoverProvider(repository: repository);
    final first = provider.search('old');
    final second = provider.search('new');
    repository.pending['new']!.complete([fixtureStory(id: 2)]);
    await second;
    repository.pending['old']!.complete([fixtureStory(id: 1)]);
    await first;
    expect(provider.query, 'new');
    expect(provider.results.single.id, 2);
    expect(provider.isLoading, isFalse);
    provider.dispose();
  });
}

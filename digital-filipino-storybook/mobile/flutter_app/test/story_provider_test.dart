import 'package:digital_filipino_storybook/features/stories/models/story.dart';
import 'package:digital_filipino_storybook/features/stories/providers/story_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

Story _buildStory({int id = 1}) {
  return Story(
    id: id,
    title: 'Ang Matalinong Pagong',
    slug: 'ang-matalinong-pagong',
    description: 'Isang kwento tungkol sa talino at tiwala sa sarili.',
    coverAsset: '',
    author: 'Mga Kuwentong Pilipino',
    category: 'Folklore',
    language: 'fil',
    difficulty: 'easy',
    minAge: 6,
    maxAge: 8,
    estimatedReadingMinutes: 5,
    isFeatured: true,
    readCount: 10,
    averageRating: 4.8,
  );
}

void main() {
  group('StoryProvider', () {
    test('loadStories exposes stories from the repository', () async {
      final provider = StoryProvider(
          repository: FakeStoryRepository(stories: [_buildStory()]));

      await provider.loadStories();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.stories, hasLength(1));
      expect(provider.stories.first.title, 'Ang Matalinong Pagong');
    });

    test('loadStory populates selectedStory', () async {
      final provider = StoryProvider(
          repository: FakeStoryRepository(stories: [_buildStory()]));

      await provider.loadStory(1);

      expect(provider.selectedStory?.id, 1);
      expect(provider.errorMessage, isNull);
    });

    test('loadStory surfaces a readable error when a story is missing',
        () async {
      final provider = StoryProvider(repository: FakeStoryRepository());

      await provider.loadStory(99);

      expect(provider.selectedStory, isNull);
      expect(provider.errorMessage, isNotNull);
      expect(provider.errorMessage, isNotEmpty);
    });
  });
}

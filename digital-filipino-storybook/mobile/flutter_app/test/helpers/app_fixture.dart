import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:digital_filipino_storybook/core/achievements/achievement_service.dart';
import 'package:digital_filipino_storybook/core/narration/narration_service.dart';
import 'package:digital_filipino_storybook/core/theme/app_theme.dart';
import 'package:digital_filipino_storybook/core/theme/reading_settings_provider.dart';
import 'package:digital_filipino_storybook/core/theme/theme_provider.dart';
import 'package:digital_filipino_storybook/features/discover/providers/discover_provider.dart';
import 'package:digital_filipino_storybook/features/home/providers/home_provider.dart';
import 'package:digital_filipino_storybook/features/library/providers/library_provider.dart';
import 'package:digital_filipino_storybook/features/profile/providers/profile_provider.dart';
import 'package:digital_filipino_storybook/features/progress/providers/progress_provider.dart';
import 'package:digital_filipino_storybook/features/stories/data/story_repository.dart';
import 'package:digital_filipino_storybook/features/stories/models/story.dart';
import 'package:digital_filipino_storybook/features/stories/providers/story_provider.dart';

Story fixtureStory({int id = 1, int pages = 5}) => Story(
      id: id,
      title: 'Ang Matalinong Pagong at ang mga Kaibigan',
      slug: 'pagong-$id',
      description: 'Isang kuwento tungkol sa pagkakaibigan.',
      coverAsset: '',
      author: 'Mga Kuwentong Pilipino',
      category: 'Folklore',
      language: 'fil',
      difficulty: 'Madali',
      minAge: 5,
      maxAge: 8,
      estimatedReadingMinutes: 5,
      isFeatured: true,
      readCount: 10,
      averageRating: 0,
      pages: List.generate(
          pages,
          (index) => StoryPage(
                pageNumber: index + 1,
                title: 'Pamagat ${index + 1}',
                content: 'Nilalaman ng pahina ${index + 1}.',
              )),
    );

class RecordingSpeechEngine implements SpeechEngine {
  final spoken = <String>[];
  @override
  Future<void> configure(
      {required String languageCode, required double rate}) async {}
  @override
  Future<void> speak(String text) async => spoken.add(text);
  @override
  Future<void> stop() async {}
}

class EmptyAchievementRepository implements AchievementRepository {
  @override
  Future<int> completedStoryCount() async => 0;
  @override
  Future<int> quizAttemptCount() async => 0;
  @override
  Future<List<AchievementDefinition>> definitions() async => [];
  @override
  Future<Set<String>> unlockedCodes() async => {};
  @override
  Future<void> unlock(int achievementId) async {}
}

Widget fixtureApp({
  required StoryRepository repository,
  Widget? home,
  GoRouter? router,
  bool dark = false,
  double scale = 1,
  double keyboardHeight = 0,
  DiscoverProvider? discover,
  ProgressProvider? progress,
  RecordingSpeechEngine? speech,
  AchievementRepository? achievementRepository,
  ReadingSettingsProvider? readingSettings,
}) {
  final achievements =
      AchievementService(achievementRepository ?? EmptyAchievementRepository());
  final theme = dark ? AppTheme.darkTheme : AppTheme.lightTheme;
  Widget builder(BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          viewInsets: EdgeInsets.only(bottom: keyboardHeight),
        ),
        child: child!,
      );
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      if (readingSettings == null)
        ChangeNotifierProvider(create: (_) => ReadingSettingsProvider())
      else
        ChangeNotifierProvider.value(value: readingSettings),
      ChangeNotifierProvider(
          create: (_) =>
              NarrationService(engine: speech ?? RecordingSpeechEngine())),
      Provider.value(value: achievements),
      ChangeNotifierProvider(
          create: (_) => StoryProvider(repository: repository)),
      ChangeNotifierProvider(
          create: (_) => HomeProvider(repository: repository)),
      if (discover == null)
        ChangeNotifierProvider(
            create: (_) => DiscoverProvider(repository: repository))
      else
        ChangeNotifierProvider.value(value: discover),
      ChangeNotifierProvider(
          create: (_) => LibraryProvider(repository: repository)),
      ChangeNotifierProvider(
          create: (_) => ProfileProvider(
              repository: repository, achievementService: achievements)),
      if (progress == null)
        ChangeNotifierProvider(
            create: (_) => ProgressProvider(repository: repository))
      else
        ChangeNotifierProvider.value(value: progress),
    ],
    child: router == null
        ? MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            builder: builder,
            home: home)
        : MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: theme,
            builder: builder,
            routerConfig: router),
  );
}

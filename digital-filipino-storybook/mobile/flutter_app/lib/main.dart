import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'app/app_startup.dart';
import 'core/achievements/achievement_service.dart';
import 'core/content/content_seeder.dart';
import 'core/database/app_database.dart';
import 'core/narration/narration_service.dart';
import 'core/theme/reading_settings_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/discover/providers/discover_provider.dart';
import 'features/home/providers/home_provider.dart';
import 'features/library/providers/library_provider.dart';
import 'features/profile/providers/profile_provider.dart';
import 'features/progress/providers/progress_provider.dart';
import 'features/stories/data/local_story_repository.dart';
import 'features/stories/providers/story_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppTheme.registerFontLicenses();
  runApp(createStorybookApplication());
}

/// Allows platform integration tests to use an isolated SQLite database.
Widget createStorybookApplication({AppDatabase? storage}) {
  // One database and one repository are shared for the app's lifetime so
  // every screen reads the same local state.
  final database = storage ?? AppDatabase();

  final themeProvider = ThemeProvider();
  final readingSettings = ReadingSettingsProvider();

  final storyRepository = LocalStoryRepository(database: database);
  final progressProvider = ProgressProvider(repository: storyRepository);

  return AppStartup(
    initialize: () async {
      await ContentSeeder(database: database).seedIfNeeded();
      await themeProvider.load();
      await readingSettings.load();
    },
    child: MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<ReadingSettingsProvider>.value(
          value: readingSettings,
        ),
        ChangeNotifierProvider<NarrationService>(
          create: (_) => NarrationService(),
        ),
        Provider<AchievementService>(
          create: (_) => AchievementService(
            LocalAchievementRepository(database),
          ),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (context) => ProfileProvider(
            repository: storyRepository,
            achievementService: context.read<AchievementService>(),
          ),
        ),
        ChangeNotifierProvider<StoryProvider>(
          create: (_) => StoryProvider(repository: storyRepository),
        ),
        ChangeNotifierProvider<HomeProvider>(
          create: (_) => HomeProvider(repository: storyRepository),
        ),
        ChangeNotifierProvider<DiscoverProvider>(
          create: (_) => DiscoverProvider(repository: storyRepository),
        ),
        ChangeNotifierProvider<LibraryProvider>(
          create: (_) => LibraryProvider(repository: storyRepository),
        ),
        ChangeNotifierProvider<ProgressProvider>.value(
          value: progressProvider,
        ),
      ],
      child: const DigitalFilipinoStorybookApp(),
    ),
  );
}

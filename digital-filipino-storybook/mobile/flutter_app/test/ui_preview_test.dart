import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:digital_filipino_storybook/app/router.dart';
import 'package:digital_filipino_storybook/core/achievements/achievement_service.dart';
import 'package:digital_filipino_storybook/core/content/content_seeder.dart';
import 'package:digital_filipino_storybook/core/theme/reading_settings_provider.dart';
import 'package:digital_filipino_storybook/features/stories/data/local_story_repository.dart';
import 'helpers/app_fixture.dart';
import 'helpers/fakes.dart';
import 'helpers/load_fonts.dart';

// Opt-in visual artifacts. Normal test runs remain free of generated files.
const _writePreviews = bool.fromEnvironment('WRITE_UI_PREVIEWS');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestDatabase storage;
  late FakeStoryRepository repository;
  setUpAll(() async {
    await loadAppFonts();
    SharedPreferences.setMockInitialValues({});
    storage = await TestDatabase.openTestDatabase();
    await ContentSeeder(database: storage.database).seedIfNeeded();
    final local = LocalStoryRepository(database: storage.database);
    final summaries = await local.fetchStories();
    repository = FakeStoryRepository(stories: [
      for (final summary in summaries)
        (await local.fetchStoryById(summary.id))!,
    ], categories: await local.fetchCategories());
    await local.updateProgress(
        storyId: repository.stories[1].id,
        lastPage: 3,
        totalPages: 5,
        secondsRead: 120,
        completion: .6);
    await local.updateProgress(
        storyId: repository.stories[2].id,
        lastPage: 5,
        totalPages: 5,
        secondsRead: 300,
        completion: 1,
        markCompleted: true);
    repository.progress.addAll(await local.fetchProgress());
    if (_writePreviews) {
      final fonts =
          '${File(Platform.resolvedExecutable).parent.parent.parent.path}/material_fonts';
      for (final entry in {
        'Roboto': 'Roboto-Regular.ttf',
        'MaterialIcons': 'MaterialIcons-Regular.otf'
      }.entries) {
        final loader = FontLoader(entry.key);
        loader.addFont(File('$fonts/${entry.value}')
            .readAsBytes()
            .then(ByteData.sublistView));
        await loader.load();
      }
    }
  });
  tearDownAll(() => storage.close());

  for (final dark in [false, true]) {
    for (final route in [
      '/',
      '/discover',
      '/library',
      '/profile',
      '/reader/1'
    ]) {
      testWidgets('bundled content renders $route, dark=$dark', (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final router = createAppRouter(initialLocation: route);
        addTearDown(router.dispose);
        final key = GlobalKey();
        final readingSettings = ReadingSettingsProvider();
        await readingSettings.setNightMode(dark);
        addTearDown(readingSettings.dispose);
        final previewRepository = FakeStoryRepository(
            stories: repository.stories,
            categories: repository.categories,
            progress: repository.progress);
        await tester.pumpWidget(RepaintBoundary(
            key: key,
            child: fixtureApp(
              repository: previewRepository,
              readingSettings: readingSettings,
              router: router,
              dark: dark,
              achievementRepository:
                  LocalAchievementRepository(storage.database),
            )));
        // Real achievement reads use the database isolate outside fake time.
        await tester.runAsync(() async {
          final context = tester.element(find.byType(Scaffold).first);
          for (final story in repository.stories) {
            await precacheImage(AssetImage(story.coverAsset), context);
          }
        });
        await tester.pumpAndSettle();
        // Resized covers have different cache keys from the full-size assets.
        // Wait for the providers actually displayed, including their width.
        await tester.runAsync(() async {
          for (final element in find.byType(Image).evaluate()) {
            await precacheImage((element.widget as Image).image, element);
          }
        });
        await tester.pumpAndSettle();
        expect(find.byType(RawImage).evaluate().length,
            find.byType(Image).evaluate().length);
        for (final image
            in tester.widgetList<RawImage>(find.byType(RawImage))) {
          expect(image.image, isNotNull,
              reason: 'Visible offline covers must finish decoding');
        }
        expect(tester.takeException(), isNull);
        if (_writePreviews) {
          await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final bytes =
                await image.toByteData(format: ui.ImageByteFormat.png);
            final name = route == '/' ? 'home' : route.split('/')[1];
            final output = File(
                '../../docs/previews/$name-${dark ? 'dark' : 'light'}.png');
            await output.parent.create(recursive: true);
            await output.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      });
    }
  }
}

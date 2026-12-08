import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:digital_filipino_storybook/core/database/app_database.dart';
import 'package:digital_filipino_storybook/features/stories/screens/reader_screen.dart';
import 'package:digital_filipino_storybook/features/stories/screens/story_detail_screen.dart';
import 'package:digital_filipino_storybook/main.dart';
import 'package:digital_filipino_storybook/shared/widgets/story_card.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'bundled catalogue, clear search, resume, and explicit completion',
      (tester) async {
    // Real SQLite and assets; never modify the tester's existing reading data.
    final storage = AppDatabase.forTesting(NativeDatabase.memory());
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(createStorybookApplication(storage: storage));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzzz-no-story');
    await tester.pumpAndSettle();
    expect(find.text('Walang nahanap'), findsOneWidget);
    await tester.tap(find.byTooltip('Alisin ang paghahanap'));
    await tester.pumpAndSettle();
    expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text, '');
    await tester.tap(find.byType(StoryCard).first);
    await tester.pumpAndSettle();
    final storyId = tester
        .widget<StoryDetailScreen>(find.byType(StoryDetailScreen))
        .storyId;
    await tester.ensureVisible(find.text('Basa ang kuwento'));
    await tester.tap(find.text('Basa ang kuwento'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Susunod na pahina'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ipagpatuloy ang pagbasa'));
    await tester.pumpAndSettle();
    expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 1);
    final reader = tester.widget<ReaderScreen>(find.byType(ReaderScreen));
    expect(reader.storyId, storyId);
    while (find.text('Tapos na').evaluate().isEmpty) {
      final forward =
          tester.widget<IconButton>(find.byTooltip('Susunod na pahina'));
      expect(forward.onPressed, isNotNull);
      await tester.tap(find.byTooltip('Susunod na pahina'));
      await tester.pumpAndSettle();
    }
    var progress = await (storage.select(storage.storyProgress)
          ..where((row) => row.storyId.equals(storyId)))
        .getSingle();
    expect(progress.completedAtMillis, isNull);
    await tester.tap(find.text('Tapos na'));
    await tester.pumpAndSettle();
    while (find.text('Salamat!').evaluate().isNotEmpty) {
      await tester.tap(find.text('Salamat!'));
      await tester.pumpAndSettle();
    }
    progress = await (storage.select(storage.storyProgress)
          ..where((row) => row.storyId.equals(storyId)))
        .getSingle();
    expect(progress.completedAtMillis, isNotNull);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Tuklasin'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await storage.close();
  });
}

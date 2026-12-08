import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Local SQLite schema for the app.
///
/// The schema is intentionally relational rather than JSON blobs so that
/// queries stay cheap on mid-range Android devices and so vocabulary and
/// quiz content can be searched and joined.
///
/// Only Filipino content ships today. Language is modelled as a table so
/// additional languages (Cebuano, Waray, Ilocano, ...) can be added later
/// without a schema change.
part 'app_database.g.dart';

class Stories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get slug => text().unique()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  IntColumn get authorId => integer().references(Authors, #id)();
  IntColumn get categoryId => integer().references(Categories, #id)();
  IntColumn get languageId => integer().references(Languages, #id)();

  /// Asset path (for example `assets/stories/story_001/cover.webp`).
  TextColumn get coverAsset => text().nullable()();

  IntColumn get minAge => integer().withDefault(const Constant(4))();
  IntColumn get maxAge => integer().withDefault(const Constant(8))();
  IntColumn get readingMinutes => integer().withDefault(const Constant(5))();
  TextColumn get difficulty => text().withDefault(const Constant('easy'))();

  BoolColumn get isFeatured => boolean().withDefault(const Constant(false))();
  IntColumn get popularity => integer().withDefault(const Constant(0))();
  RealColumn get averageRating => real().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class StoryPages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get storyId =>
      integer().references(Stories, #id, onDelete: KeyAction.cascade)();
  IntColumn get pageNumber => integer()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get content => text()();
  TextColumn get illustrationAsset => text().nullable()();
  TextColumn get narrationAsset => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {storyId, pageNumber},
      ];
}

class Authors extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Unique so a content revision upserts the existing author row instead of
  /// creating a duplicate.
  TextColumn get name => text().unique()();
  TextColumn get bio => text().withDefault(const Constant(''))();
}

/// Free-text search surface. Kept separate from `Stories` so search can be
/// tuned (and later indexed) without touching the primary table.
class StoryKeywords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get storyId =>
      integer().references(Stories, #id, onDelete: KeyAction.cascade)();
  TextColumn get keyword => text()();
}

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get slug => text().unique()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
}

class Languages extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().unique()();
  TextColumn get name => text()();
  TextColumn get nativeName => text()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}

/// Shared vocabulary. The same word can appear in several stories, so
/// definitions live once and are linked through `StoryVocabulary`.
class VocabularyWords extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Shared across stories, so the same word resolves to one row.
  TextColumn get word => text().unique()();
  TextColumn get translation => text()();
  TextColumn get definition => text().withDefault(const Constant(''))();
  TextColumn get exampleSentence => text().withDefault(const Constant(''))();
  BoolColumn get hasNarration => boolean().withDefault(const Constant(false))();
}

class StoryVocabulary extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get storyId =>
      integer().references(Stories, #id, onDelete: KeyAction.cascade)();
  IntColumn get wordId =>
      integer().references(VocabularyWords, #id, onDelete: KeyAction.cascade)();
  IntColumn get pageNumber => integer().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {storyId, wordId},
      ];
}

class Quizzes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get storyId =>
      integer().references(Stories, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  IntColumn get passingScore => integer().withDefault(const Constant(60))();
}

class QuizQuestions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get quizId =>
      integer().references(Quizzes, #id, onDelete: KeyAction.cascade)();
  IntColumn get sortOrder => integer()();
  TextColumn get prompt => text()();
  TextColumn get explanation => text().withDefault(const Constant(''))();
}

class QuizOptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get questionId =>
      integer().references(QuizQuestions, #id, onDelete: KeyAction.cascade)();
  IntColumn get sortOrder => integer()();

  /// Named `label` rather than `text`: `text` collides with the SQL type
  /// helper drift_dev resolves columns against, which makes code generation
  /// fail for this table.
  TextColumn get label => text()();
  BoolColumn get isCorrect => boolean().withDefault(const Constant(false))();
}

/// Table is named `StoryProgress` rather than `ReadingProgress` so the
/// generated row class does not clash with the domain `ReadingProgress`
/// model consumed by the UI.
class StoryProgress extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get storyId =>
      integer().references(Stories, #id, onDelete: KeyAction.cascade)();
  IntColumn get currentPage => integer().withDefault(const Constant(1))();
  IntColumn get totalPages => integer().withDefault(const Constant(1))();
  RealColumn get percentage => real().withDefault(const Constant(0))();
  IntColumn get totalReadingSeconds =>
      integer().withDefault(const Constant(0))();
  // Stored as epoch milliseconds rather than DateTimeColumn: SQLite dates
  // round to whole seconds, which is too coarse to order "continue reading"
  // when a child turns pages quickly.
  IntColumn get startedAtMillis => integer().nullable()();
  IntColumn get lastReadAtMillis => integer().nullable()();
  IntColumn get completedAtMillis => integer().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {storyId},
      ];
}

class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get storyId =>
      integer().references(Stories, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {storyId},
      ];
}

class Collections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get emoji => text().withDefault(const Constant('📚'))();

  /// Default collections (Favorites, Completed, Bookmarked, Currently Reading)
  /// are driven by app state rather than user-curated rows, so they cannot be
  /// renamed or deleted.
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class CollectionStories extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get collectionId =>
      integer().references(Collections, #id, onDelete: KeyAction.cascade)();
  IntColumn get storyId =>
      integer().references(Stories, #id, onDelete: KeyAction.cascade)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {collectionId, storyId},
      ];
}

class Achievements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().unique()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get emoji => text()();
  IntColumn get threshold => integer().withDefault(const Constant(1))();
}

class UserAchievements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get achievementId =>
      integer().references(Achievements, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get unlockedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {achievementId},
      ];
}

class QuizAttempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get storyId =>
      integer().references(Stories, #id, onDelete: KeyAction.cascade)();
  IntColumn get score => integer()();
  IntColumn get totalQuestions => integer()();
  DateTimeColumn get attemptedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

/// Lightweight preferences that do not warrant their own table.
/// Theme, text size, reader background and similar settings live here.
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Bumped whenever [app_database.dart] changes shape. Migrations are provided
/// explicitly so future schema work can ship without losing local progress.
const int kSchemaVersion = 2;

@DriftDatabase(
  tables: [
    Stories,
    StoryPages,
    Authors,
    StoryKeywords,
    Categories,
    Languages,
    VocabularyWords,
    StoryVocabulary,
    Quizzes,
    QuizQuestions,
    QuizOptions,
    StoryProgress,
    Bookmarks,
    Collections,
    CollectionStories,
    Achievements,
    UserAchievements,
    QuizAttempts,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Test-only constructor so DAO and repository tests can run against an
  /// in-memory database without touching the filesystem.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => kSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: _upgrade,
        beforeOpen: (details) async {
          // Drift does not enable foreign keys by default; cascading deletes
          // on pages, vocabulary and quiz rows rely on this.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// v1 -> v2 replaced the `StoryProgress` timestamps.
  ///
  /// They used to be `DateTimeColumn`s, which SQLite stores as whole seconds.
  /// They are now integer epoch milliseconds, because second precision is too
  /// coarse to order "continue reading" when a child turns pages quickly.
  Future<void> _upgrade(Migrator m, int from, int to) async {
    if (from < 2) await _migrateProgressTimestampsToMillis(m);
  }

  Future<void> _migrateProgressTimestampsToMillis(Migrator m) async {
    final columns =
        await customSelect('PRAGMA table_info(story_progress)').get();
    final existing = columns
        .map((row) => row.data['name'] as String?)
        .whereType<String>()
        .toSet();
    if (existing.contains('started_at_millis')) return;

    // Old installs are assumed to hold second-precision columns. Fresh v2
    // databases are created from the table definitions instead.
    for (final column in ['started_at', 'last_read_at', 'completed_at']) {
      if (!existing.contains(column)) continue;
      await customStatement(
        'ALTER TABLE story_progress ADD COLUMN ${column}_millis INTEGER',
      );
    }

    await customStatement('''
      UPDATE story_progress SET
        started_at_millis = started_at * 1000,
        last_read_at_millis = last_read_at * 1000,
        completed_at_millis = completed_at * 1000
    ''');

    for (final column in ['started_at', 'last_read_at', 'completed_at']) {
      if (!existing.contains(column)) continue;
      await customStatement('ALTER TABLE story_progress DROP COLUMN $column');
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'kuwento.sqlite'));

    return NativeDatabase.createInBackground(file);
  });
}

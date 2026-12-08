import 'dart:ffi';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:digital_filipino_storybook/core/database/app_database.dart';
import 'package:digital_filipino_storybook/core/database/daos/progress_dao.dart';

/// Progression timestamps moved from second-precision `DateTimeColumn`s to
/// integer epoch milliseconds. Existing installs already have reading progress
/// on disk, so the upgrade must carry it over rather than reset the shelf.
void main() {
  setUpAll(() {
    open.overrideFor(OperatingSystem.linux, () {
      return DynamicLibrary.open('libsqlite3.so.0');
    });
  });

  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('kuwento_migration_test');
  });

  tearDown(() async {
    if (directory.existsSync()) {
      await directory.delete(recursive: true);
    }
  });

  /// Builds a database on disk that looks like the v1 schema: the same tables,
  /// with `started_at` / `last_read_at` / `completed_at` holding seconds.
  Future<void> seedLegacyDatabase(File file) async {
    final raw = sqlite3.open(file.path);
    raw.execute('''
      CREATE TABLE stories (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        slug TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        author_name TEXT NOT NULL,
        author_bio TEXT,
        category_id INTEGER,
        language_code TEXT NOT NULL,
        cover_emoji TEXT NOT NULL,
        cover_colors TEXT NOT NULL,
        min_age INTEGER NOT NULL,
        max_age INTEGER NOT NULL,
        reading_minutes INTEGER NOT NULL,
        difficulty TEXT NOT NULL,
        is_featured INTEGER NOT NULL,
        popularity INTEGER NOT NULL,
        published_at INTEGER
      );
    ''');
    raw.execute('''
      CREATE TABLE story_progress (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        story_id INTEGER NOT NULL REFERENCES stories (id) ON DELETE CASCADE,
        current_page INTEGER NOT NULL DEFAULT 1,
        total_pages INTEGER NOT NULL DEFAULT 1,
        percentage REAL NOT NULL DEFAULT 0,
        total_reading_seconds INTEGER NOT NULL DEFAULT 0,
        started_at INTEGER,
        last_read_at INTEGER,
        completed_at INTEGER,
        UNIQUE (story_id)
      );
    ''');
    raw.execute('''
      CREATE TABLE app_settings (
        key TEXT NOT NULL PRIMARY KEY,
        value TEXT NOT NULL
      );
    ''');
    raw.execute(
      'INSERT INTO stories (id, slug, title, description, author_name,'
      ' language_code, cover_emoji, cover_colors, min_age, max_age,'
      ' reading_minutes, difficulty, is_featured, popularity)'
      ' VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        1,
        'legacy',
        'Lumang Kuwento',
        'Deskripsyon',
        'Lola',
        'fil',
        '📚',
        '[]',
        4,
        8,
        3,
        'madaling',
        0,
        10,
      ],
    );
    // Drift stores DateTime as unix seconds, so these are the legacy values.
    raw.execute(
      'INSERT INTO story_progress (story_id, current_page, total_pages,'
      ' percentage, total_reading_seconds, started_at, last_read_at,'
      ' completed_at) VALUES (1, 4, 5, 0.8, 90, ?, ?, ?)',
      [1700000000, 1700000123, null],
    );
    // A real v1 install carries Drift's schema marker.
    raw.execute('PRAGMA user_version = 1');
    raw.dispose();
  }

  test('upgrading a v1 database keeps reading progress as milliseconds',
      () async {
    final file = File(p.join(directory.path, 'kuwento.sqlite'));
    await seedLegacyDatabase(file);

    final database = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(database.close);

    final progress = await database.select(database.storyProgress).getSingle();

    expect(progress.currentPage, 4);
    expect(progress.percentage, closeTo(0.8, 0.0001));
    expect(progress.totalReadingSeconds, 90);
    expect(progress.startedAtMillis, 1700000000 * 1000);
    expect(progress.lastReadAtMillis, 1700000123 * 1000);
    expect(progress.completedAtMillis, isNull);
  });

  test('upgrading twice is a no-op', () async {
    final file = File(p.join(directory.path, 'kuwento.sqlite'));
    await seedLegacyDatabase(file);

    final database = AppDatabase.forTesting(NativeDatabase(file));
    final before = await database.select(database.storyProgress).getSingle();
    await database.close();

    final reopened = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(reopened.close);

    final after = await reopened.select(reopened.storyProgress).getSingle();

    expect(after.startedAtMillis, before.startedAtMillis);
    expect(after.lastReadAtMillis, before.lastReadAtMillis);
    expect(after.currentPage, before.currentPage);
  });

  test('the app save path updates migrated progress without a conflict',
      () async {
    final file = File(p.join(directory.path, 'kuwento.sqlite'));
    await seedLegacyDatabase(file);

    final database = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(database.close);

    // The real DAO path a reader hits when finishing the story.
    await ProgressDao(database).saveProgress(
      storyId: 1,
      currentPage: 5,
      totalPages: 5,
      totalReadingSeconds: 120,
      percentage: 1,
      markCompleted: true,
    );

    final rows = await database.select(database.storyProgress).get();
    expect(rows, hasLength(1), reason: 'progress must update, not duplicate');

    final progress = rows.single;
    expect(progress.currentPage, 5);
    expect(progress.percentage, 1);
    // Reading seconds accumulate on top of the migrated total.
    expect(progress.totalReadingSeconds, 210);
    expect(progress.completedAtMillis, isNotNull);
    // The original start time survives the upgrade.
    expect(progress.startedAtMillis, 1700000000 * 1000);
  });
}

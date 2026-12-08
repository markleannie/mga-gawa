import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  for (final version in [1, 2, 5, 6, 7]) {
    test(
      'upgrade version $version preserves users portfolios projects resume and relations',
      () async {
        final path =
            '${Directory.systemTemp.path}/pph-migration-$version-${DateTime.now().microsecondsSinceEpoch}.db';
        final old = DatabaseService.forTesting(path, version: version);
        var db = await old.getDatabase();
        await db.insert('users', {
          'id': 1,
          'username': 'legacy',
          'email': 'legacy@example.com',
          'password_hash': 'legacy',
          'created_at': '2026-01-01',
          'updated_at': '2026-01-01',
        });
        for (final id in [1, 2]) {
          await db.insert('portfolios', {
            'id': id,
            'user_id': 1,
            'title': 'Portfolio $id',
            'created_at': '2026-01-01',
            'updated_at': '2026-01-01',
          });
        }
        await db.insert('projects', {
          'id': 1,
          'portfolio_id': 1,
          'user_id': 1,
          'title': 'Existing project',
          'created_at': '2026-01-01',
          'updated_at': '2026-01-01',
        });
        await db.insert('education', {
          'user_id': 1,
          'institution': 'University',
          'degree': 'BS',
          'field_of_study': 'IT',
          'created_at': '2026-01-01',
          'updated_at': '2026-01-01',
        });
        await old.close();
        final upgraded = DatabaseService.forTesting(path);
        db = await upgraded.getDatabase();
        expect(await db.getVersion(), 8);
        expect(await db.query('users'), hasLength(1));
        expect(await db.query('portfolios'), hasLength(2));
        expect(await db.query('projects'), hasLength(1));
        expect(await db.query('education'), hasLength(1));
        expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
        final pending = await db.query('sync_queue');
        expect(
          pending.where((row) => row['entity'] == 'portfolio'),
          hasLength(2),
        );
        expect(
          pending.where((row) => row['entity'] == 'project'),
          hasLength(1),
        );
        expect(pending.any((row) => row['entity'] == 'resume'), isTrue);
        await upgraded.close();
        await databaseFactory.deleteDatabase(path);
      },
    );
  }
  test(
    'failed migration rolls back schema version and records, then can retry',
    () async {
      final path =
          '${Directory.systemTemp.path}/pph-rollback-${DateTime.now().microsecondsSinceEpoch}.db';
      final old = DatabaseService.forTesting(path, version: 5);
      var db = await old.getDatabase();
      await db.insert('users', {
        'username': 'keep',
        'email': 'keep@example.com',
        'password_hash': 'keep',
        'created_at': '2026-01-01',
        'updated_at': '2026-01-01',
      });
      await db.execute('CREATE TABLE sync_queue (legacy TEXT)');
      await old.close();
      final upgraded = DatabaseService.forTesting(path);
      await expectLater(upgraded.open(), throwsA(isA<DatabaseException>()));
      db = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(),
      );
      expect(await db.getVersion(), 5);
      expect(await db.query('users'), hasLength(1));
      expect(
        (await db.rawQuery(
          'PRAGMA table_info(portfolios)',
        )).any((c) => c['name'] == 'deleted_at'),
        isFalse,
      );
      await db.execute('DROP TABLE sync_queue');
      await db.close();
      await upgraded.open();
      expect(await (await upgraded.getDatabase()).getVersion(), 8);
      await upgraded.close();
      await databaseFactory.deleteDatabase(path);
    },
  );
}

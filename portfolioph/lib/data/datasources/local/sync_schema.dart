import 'package:sqflite/sqflite.dart';

class SyncSchema {
  static const resumeTables = [
    'education',
    'work_experience',
    'certifications',
    'skills',
    'contacts',
    'skills_tracker',
    'reflections',
    'achievements',
    'essays',
  ];
  static const uuid =
      "lower(hex(randomblob(4))) || '-' || lower(hex(randomblob(2))) || '-4' || substr(lower(hex(randomblob(2))),2) || '-a' || substr(lower(hex(randomblob(2))),2) || '-' || lower(hex(randomblob(6)))";
  static Future<void> upgrade(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(projects)');
    if (!columns.any((c) => c['name'] == 'image_paths')) {
      await db.execute('ALTER TABLE projects ADD COLUMN image_paths TEXT');
    }
    for (final table in ['portfolios', 'projects']) {
      await db.execute('ALTER TABLE $table ADD COLUMN deleted_at TEXT');
    }
    await db.execute(
      'CREATE TABLE account_links (user_id INTEGER PRIMARY KEY REFERENCES users(id), server_origin TEXT NOT NULL, server_user_id INTEGER NOT NULL, UNIQUE(server_origin,server_user_id))',
    );
    await db.execute(
      'CREATE TABLE sync_control (id INTEGER PRIMARY KEY, suppressed INTEGER NOT NULL DEFAULT 0)',
    );
    await db.insert('sync_control', {'id': 1, 'suppressed': 0});
    await db.execute(
      'CREATE TABLE sync_records (user_id INTEGER NOT NULL REFERENCES users(id), entity TEXT NOT NULL, local_id INTEGER NOT NULL, client_id TEXT NOT NULL, server_id INTEGER, revision INTEGER, remote_payload TEXT, PRIMARY KEY(user_id,entity,local_id), UNIQUE(user_id,entity,server_id))',
    );
    await db.execute(
      "CREATE TABLE sync_queue (sequence INTEGER PRIMARY KEY AUTOINCREMENT, operation_id TEXT NOT NULL UNIQUE, user_id INTEGER NOT NULL REFERENCES users(id), entity TEXT NOT NULL, local_id INTEGER NOT NULL, action TEXT NOT NULL, payload TEXT NOT NULL, request TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, retries INTEGER NOT NULL DEFAULT 0, status TEXT NOT NULL DEFAULT 'pending', next_attempt_at TEXT, error TEXT)",
    );
    await db.execute(
      'CREATE INDEX sync_queue_account ON sync_queue(user_id,status,sequence)',
    );
    await db.execute(
      'CREATE TABLE sync_checkpoints (user_id INTEGER PRIMARY KEY REFERENCES users(id), cursor INTEGER NOT NULL DEFAULT 0)',
    );
    for (final entry in {
      'portfolios': 'portfolio',
      'projects': 'project',
    }.entries) {
      final table = entry.key, entity = entry.value;
      await _snapshots(db, table, entity);
      await db.execute(
        "INSERT INTO sync_records(user_id,entity,local_id,client_id) SELECT user_id,'$entity',id,$uuid FROM $table",
      );
      await db.execute(
        "INSERT INTO sync_queue(operation_id,user_id,entity,local_id,action,payload) SELECT $uuid,user_id,'$entity',id,'create','{}' FROM $table",
      );
      final columns = (await db.rawQuery(
        'PRAGMA table_info($table)',
      )).map((c) => c['name'] as String).toList();
      await db.execute(
        "INSERT INTO sync_snapshot_$table(sequence,${columns.join(',')}) SELECT q.sequence,${columns.map((c) => 'source.$c').join(',')} FROM $table source JOIN sync_queue q ON q.entity='$entity' AND q.local_id=source.id AND q.user_id=source.user_id AND q.action='create'",
      );
    }
    for (final table in resumeTables) {
      for (final action in ['INSERT', 'UPDATE', 'DELETE']) {
        final row = action == 'DELETE' ? 'OLD' : 'NEW';
        await db.execute("""
     CREATE TRIGGER sync_${table}_${action.toLowerCase()} AFTER $action ON $table
     WHEN (SELECT suppressed FROM sync_control WHERE id=1)=0
     BEGIN
      INSERT OR IGNORE INTO sync_records(user_id,entity,local_id,client_id) VALUES($row.user_id,'resume',0,$uuid);
      INSERT INTO sync_queue(operation_id,user_id,entity,local_id,action,payload) VALUES($uuid,$row.user_id,'resume',0,'update','{}');
     END;
    """);
      }
    }
    for (final table in [
      'users',
      'portfolios',
      'projects',
      ...resumeTables,
      'sync_queue',
    ]) {
      final exists = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [table],
      );
      if (exists.isEmpty) {
        throw StateError('Migration failed to create $table');
      }
    }
    final violations = await db.rawQuery('PRAGMA foreign_key_check');
    if (violations.isNotEmpty) {
      throw StateError(
        'Database relationships require repair before upgrading. Original data was retained.',
      );
    }
  }

  static Future<void> expand(Database db) async {
    await db.execute(
      "ALTER TABLE portfolios ADD COLUMN status TEXT NOT NULL DEFAULT 'draft'",
    );
    await db.execute('ALTER TABLE portfolios ADD COLUMN reviewed_at TEXT');
    await db.execute('ALTER TABLE portfolios ADD COLUMN rejection_reason TEXT');
    await _snapshots(db, 'portfolios', 'portfolio');
    await _snapshots(db, 'projects', 'project');
    for (final table in resumeTables) {
      await db.execute('ALTER TABLE $table ADD COLUMN sync_key TEXT');
      await db.execute(
        "UPDATE $table SET sync_key=$uuid WHERE sync_key IS NULL",
      );
      await db.execute(
        "CREATE UNIQUE INDEX ${table}_account_sync_key ON $table(user_id,sync_key)",
      );
      await db.execute(
        "CREATE TRIGGER ${table}_assign_sync_key AFTER INSERT ON $table WHEN NEW.sync_key IS NULL BEGIN UPDATE $table SET sync_key=$uuid WHERE id=NEW.id; END",
      );
      for (final action in ['INSERT', 'UPDATE', 'DELETE']) {
        await db.execute(
          'DROP TRIGGER IF EXISTS sync_${table}_${action.toLowerCase()}',
        );
        final row = action == 'DELETE' ? 'OLD' : 'NEW';
        await db.execute("""
     CREATE TRIGGER sync_${table}_${action.toLowerCase()} AFTER $action ON $table
     WHEN (SELECT suppressed FROM sync_control WHERE id=1)=0
     BEGIN
      INSERT OR IGNORE INTO sync_records(user_id,entity,local_id,client_id) VALUES($row.user_id,'resume',0,$uuid);
      INSERT INTO sync_queue(operation_id,user_id,entity,local_id,action,payload) VALUES($uuid,$row.user_id,'resume',0,'update','{}');
     END;
    """);
      }
    }
    await db.execute(
      "CREATE TRIGGER sync_profile_update AFTER UPDATE OF full_name,bio,phone_number,location,website_url ON users WHEN (SELECT suppressed FROM sync_control WHERE id=1)=0 BEGIN INSERT OR IGNORE INTO sync_records(user_id,entity,local_id,client_id) VALUES(NEW.id,'resume',0,$uuid); INSERT INTO sync_queue(operation_id,user_id,entity,local_id,action,payload) VALUES($uuid,NEW.id,'resume',0,'update','{}'); END",
    );
    final union = resumeTables
        .map((t) => 'SELECT user_id FROM $t')
        .join(' UNION ');
    await db.execute(
      "INSERT OR IGNORE INTO sync_records(user_id,entity,local_id,client_id) SELECT user_id,'resume',0,$uuid FROM ($union)",
    );
    await db.execute(
      "INSERT INTO sync_queue(operation_id,user_id,entity,local_id,action,payload) SELECT $uuid,user_id,'resume',0,'update','{}' FROM sync_records WHERE entity='resume' AND NOT EXISTS(SELECT 1 FROM sync_queue q WHERE q.user_id=sync_records.user_id AND q.entity='resume')",
    );
  }

  /// Portable SQLite snapshots avoid a JSON1 dependency on older Android OSes.
  static Future<void> _snapshots(
    Database db,
    String table,
    String entity,
  ) async {
    final info = await db.rawQuery('PRAGMA table_info($table)');
    final snapshot = 'sync_snapshot_$table';
    await db.execute(
      'CREATE TABLE IF NOT EXISTS $snapshot (sequence INTEGER PRIMARY KEY REFERENCES sync_queue(sequence) ON DELETE CASCADE)',
    );
    final current = (await db.rawQuery(
      'PRAGMA table_info($snapshot)',
    )).map((r) => r['name']).toSet();
    for (final column in info) {
      if (!current.contains(column['name'])) {
        await db.execute(
          "ALTER TABLE $snapshot ADD COLUMN ${column['name']} ${column['type']}",
        );
      }
    }
    final names = info.map((c) => c['name'] as String).toList();
    for (final action in ['INSERT', 'UPDATE']) {
      await db.execute(
        'DROP TRIGGER IF EXISTS sync_${table}_${action.toLowerCase()}',
      );
      await db.execute("""
       CREATE TRIGGER sync_${table}_${action.toLowerCase()} AFTER $action ON $table
       WHEN (SELECT suppressed FROM sync_control WHERE id=1)=0
       BEGIN
        INSERT OR IGNORE INTO sync_records(user_id,entity,local_id,client_id) VALUES(NEW.user_id,'$entity',NEW.id,$uuid);
        INSERT INTO sync_queue(operation_id,user_id,entity,local_id,action,payload) VALUES($uuid,NEW.user_id,'$entity',NEW.id,${action == 'INSERT' ? "'create'" : "CASE WHEN NEW.deleted_at IS NOT NULL THEN 'delete' WHEN OLD.deleted_at IS NOT NULL THEN 'restore' ELSE 'update' END"},'{}');
        INSERT INTO $snapshot(sequence,${names.join(',')}) VALUES(last_insert_rowid(),${names.map((c) => 'NEW.$c').join(',')});
       END;
      """);
    }
  }

  static Future<void> portableSnapshots(Database db) async {
    await _snapshots(db, 'portfolios', 'portfolio');
    await _snapshots(db, 'projects', 'project');
    final invalid = await db.rawQuery(
      'SELECT projects.id FROM projects JOIN portfolios ON portfolios.id=projects.portfolio_id WHERE projects.user_id<>portfolios.user_id LIMIT 1',
    );
    if (invalid.isNotEmpty) {
      throw StateError(
        'Existing projects have inconsistent account ownership. The upgrade was rolled back and original records were preserved.',
      );
    }
  }
}

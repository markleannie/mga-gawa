import 'dart:convert';
import 'dart:math';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/datasources/local/sync_schema.dart';
import 'account_session.dart';
import 'api_service.dart';

/// Durable, account-scoped outbox. SQL triggers capture edits in the same
/// transaction as user data; server revisions protect concurrent changes.
class SyncService {
  final DatabaseService database;
  final ApiService api;
  bool _running = false;
  SyncService({DatabaseService? database, ApiService? api})
    : database = database ?? DatabaseService(),
      api = api ?? ApiService.instance;
  Future<Map<String, int>> counts(int userId) async {
    AccountSession.instance.requireUser(userId);
    final db = await database.getDatabase();
    final rows = await db.rawQuery(
      'SELECT status,COUNT(*) AS count FROM sync_queue WHERE user_id=? GROUP BY status',
      [userId],
    );
    return {
      for (final row in rows) row['status'] as String: row['count'] as int,
    };
  }

  Future<void> synchronize(int userId) async {
    if (_running) {
      return;
    }
    final session = AccountSession.instance;
    session.requireUser(userId);
    final epoch = session.generation;
    _running = true;
    try {
      final db = await database.getDatabase();
      session.check(epoch);
      final links = await db.query(
        'account_links',
        where: 'user_id=? AND server_origin=?',
        whereArgs: [userId, api.baseUrl],
      );
      if (links.isEmpty) {
        throw const ApiException(
          401,
          'Link this local account to a verified server account to synchronize.',
        );
      }
      final identity = await api.request('GET', 'users/me');
      session.check(epoch);
      if (identity['data']['id'] != links.first['server_user_id']) {
        throw const ApiException(
          401,
          'Server identity does not match this account.',
        );
      }
      // A failed entity blocks its later operations, while independent records continue.
      final rows = await db.query(
        'sync_queue',
        where: "user_id=? AND status IN ('pending','retry')",
        whereArgs: [userId],
        orderBy: 'sequence',
      );
      final blocked = <String>{};
      for (final row in rows) {
        session.check(epoch);
        final key = '${row['entity']}:${row['local_id']}';
        if (blocked.contains(key)) {
          continue;
        }
        final failures = await db.query(
          'sync_queue',
          columns: ['sequence'],
          where:
              "user_id=? AND entity=? AND local_id=? AND status IN ('conflict','failed') AND sequence<?",
          whereArgs: [userId, row['entity'], row['local_id'], row['sequence']],
          limit: 1,
        );
        if (failures.isNotEmpty) {
          blocked.add(key);
          continue;
        }
        final due = row['next_attempt_at'] as String?;
        if (due != null && DateTime.parse(due).isAfter(DateTime.now())) {
          blocked.add(key);
          continue;
        }
        try {
          final request = row['request'] != null
              ? jsonDecode(row['request'] as String) as Map<String, dynamic>
              : await _request(db, userId, row);
          session.check(epoch);
          // Freeze the complete request before sending, including its base revision.
          await db.update(
            'sync_queue',
            {'request': jsonEncode(request)},
            where: 'sequence=? AND user_id=?',
            whereArgs: [row['sequence'], userId],
          );
          final response = await api.request('POST', 'sync', body: request);
          session.check(epoch);
          await db.transaction((txn) async {
            session.check(epoch);
            final data = response['data'] as Map<String, dynamic>;
            if (row['entity'] == 'project' &&
                data['_portfolio_revision'] != null) {
              final payload = request['payload'] as Map<String, dynamic>;
              await txn.update(
                'sync_records',
                {'revision': data['_portfolio_revision']},
                where: "user_id=? AND entity='portfolio' AND server_id=?",
                whereArgs: [userId, payload['portfolio_id']],
              );
            }

            await txn.update(
              'sync_records',
              {
                'server_id': data['id'],
                'revision': data['revision'],
                'remote_payload': null,
              },
              where: 'user_id=? AND entity=? AND local_id=?',
              whereArgs: [userId, row['entity'], row['local_id']],
            );
            await txn.delete(
              'sync_queue',
              where: 'sequence=? AND user_id=?',
              whereArgs: [row['sequence'], userId],
            );
          });
        } on ApiException catch (e) {
          session.check(epoch);
          if (e.status == 401 || e.status == 403) {
            rethrow;
          }
          final retry = (row['retries'] as int) + 1;
          final status = e.status == 409
              ? 'conflict'
              : e.transient && retry < 6
              ? 'retry'
              : 'failed';
          await db.update(
            'sync_queue',
            {
              'status': status,
              'retries': retry,
              'error': e.message,
              'next_attempt_at': DateTime.now()
                  .add(Duration(seconds: min(900, 5 * (1 << retry))))
                  .toIso8601String(),
            },
            where: 'sequence=? AND user_id=?',
            whereArgs: [row['sequence'], userId],
          );
          blocked.add(key);
          if (e.status == 0) {
            rethrow;
          }
        }
      }
      await _pull(db, userId, epoch);
    } finally {
      _running = false;
    }
  }

  Future<Map<String, dynamic>> _request(
    Database db,
    int userId,
    Map<String, Object?> row,
  ) async {
    final entity = row['entity'] as String, localId = row['local_id'] as int;
    var maps = await db.query(
      'sync_records',
      where: 'user_id=? AND entity=? AND local_id=?',
      whereArgs: [userId, entity, localId],
    );
    if (maps.isEmpty) {
      await db.insert('sync_records', {
        'user_id': userId,
        'entity': entity,
        'local_id': localId,
        'client_id': const Uuid().v4(),
      });
      maps = await db.query(
        'sync_records',
        where: 'user_id=? AND entity=? AND local_id=?',
        whereArgs: [userId, entity, localId],
      );
    }
    final map = maps.single;
    final serverId = map['server_id'];
    final action = entity == 'resume'
        ? (serverId == null ? 'create' : 'update')
        : row['action'] as String;
    if (action != 'create' && serverId == null) {
      throw const ApiException(
        409,
        'The record must be created on the server before this change can synchronize.',
      );
    }
    var snapshot = jsonDecode(row['payload'] as String) as Map<String, dynamic>;
    if (entity != 'resume') {
      final table = entity == 'portfolio' ? 'portfolios' : 'projects';
      final snapshots = await db.query(
        'sync_snapshot_$table',
        where: 'sequence=? AND user_id=?',
        whereArgs: [row['sequence'], userId],
        limit: 1,
      );
      if (snapshots.isNotEmpty) {
        snapshot = Map<String, dynamic>.from(snapshots.single);
      }
    }

    Map<String, dynamic> payload;
    if (entity == 'portfolio') {
      payload = {
        'title': snapshot['title'],
        'description': snapshot['summary'],
        if (action == 'create') 'client_id': map['client_id'],
        'status': snapshot['status'] ?? 'draft',
        'template_id': snapshot['template_id'],
        'is_public': snapshot['is_public'] == 1,
        'custom_url': snapshot['custom_url'],
      };
    } else if (entity == 'project') {
      final parents = await db.query(
        'sync_records',
        where: "user_id=? AND entity='portfolio' AND local_id=?",
        whereArgs: [userId, snapshot['portfolio_id']],
      );
      if (parents.isEmpty || parents.single['server_id'] == null) {
        throw const ApiException(
          409,
          'Synchronize the parent portfolio first.',
        );
      }
      // Files remain device-local; never send unusable local paths to another device.
      payload = {
        'portfolio_id': parents.single['server_id'],
        if (action == 'create') 'client_id': map['client_id'],
        'position': snapshot['sort_order'],
        'content': {
          for (final key in [
            'title',
            'description',
            'tech_stack',
            'repository_url',
            'live_demo_url',
            'start_date',
            'end_date',
            'is_featured',
            'sort_order',
          ])
            key: snapshot[key],
        },
      };
    } else {
      final content = <String, dynamic>{};
      for (final table in SyncSchema.resumeTables) {
        final records = await db.query(
          table,
          where: 'user_id=?',
          whereArgs: [userId],
        );
        final safe = <Map<String, Object?>>[];
        for (final original in records) {
          final row = Map<String, Object?>.from(original)
            ..remove('id')
            ..remove('user_id')
            ..remove('image_path');
          if (table == 'reflections') {
            final projectId = row.remove('project_id');
            if (projectId != null) {
              final projects = await db.query(
                'sync_records',
                where: "user_id=? AND entity='project' AND local_id=?",
                whereArgs: [userId, projectId],
              );
              if (projects.isNotEmpty) {
                row['project_client_id'] = projects.single['client_id'];
              }
            }
          }
          safe.add(row);
        }
        content[table] = safe;
      }
      final users = await db.query('users', where: 'id=?', whereArgs: [userId]);
      content['profile'] = {
        for (final key in [
          'full_name',
          'bio',
          'phone_number',
          'location',
          'website_url',
        ])
          key: users.single[key],
      };
      payload = {'content': content};
    }
    return {
      'operation_id': row['operation_id'],
      'entity': entity,
      'action': action,
      'entity_id': ?serverId,
      if (map['revision'] != null) 'revision': map['revision'],
      'payload': payload,
    };
  }

  Future<void> _pull(Database db, int userId, int epoch) async {
    var checkpoints = await db.query(
      'sync_checkpoints',
      where: 'user_id=?',
      whereArgs: [userId],
    );
    var cursor = checkpoints.isEmpty ? 0 : checkpoints.single['cursor'] as int;
    while (true) {
      final page = await api.request('GET', 'sync?cursor=$cursor&limit=50');
      AccountSession.instance.check(epoch);
      await db.transaction((txn) async {
        AccountSession.instance.check(epoch);
        await txn.update('sync_control', {'suppressed': 1}, where: 'id=1');
        for (final raw in page['data'] as List) {
          await _apply(txn, userId, raw as Map<String, dynamic>);
        }
        await txn.insert('sync_checkpoints', {
          'user_id': userId,
          'cursor': page['cursor'],
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        await txn.update('sync_control', {'suppressed': 0}, where: 'id=1');
      });
      cursor = page['cursor'] as int;
      if (page['has_more'] != true) {
        break;
      }
    }
  }

  Future<void> _apply(
    Transaction txn,
    int userId,
    Map<String, dynamic> event,
  ) async {
    final entity = event['entity'] as String;
    if (!['portfolio', 'project', 'resume'].contains(entity)) {
      throw StateError('A newer app version is required for this resource.');
    }
    final data = event['payload'] as Map<String, dynamic>;
    var maps = await txn.query(
      'sync_records',
      where: 'user_id=? AND entity=? AND (server_id=? OR client_id=?)',
      whereArgs: [userId, entity, data['id'], data['client_id'] ?? ''],
    );
    if (entity == 'resume' && maps.isEmpty) {
      maps = await txn.query(
        'sync_records',
        where: "user_id=? AND entity='resume' AND local_id=0",
        whereArgs: [userId],
      );
    }
    var localId = maps.isEmpty ? null : maps.single['local_id'] as int;
    if (maps.isNotEmpty &&
        (maps.single['revision'] as int? ?? 0) > (data['revision'] as int)) {
      return;
    }
    final pending = localId == null
        ? <Map<String, Object?>>[]
        : await txn.query(
            'sync_queue',
            where: 'user_id=? AND entity=? AND local_id=?',
            whereArgs: [userId, entity, localId],
            limit: 1,
          );
    if (pending.isNotEmpty) {
      await txn.update(
        'sync_records',
        {'remote_payload': jsonEncode(data), 'server_id': data['id']},
        where: 'user_id=? AND entity=? AND local_id=?',
        whereArgs: [userId, entity, localId],
      );
      return;
    }
    if (entity == 'resume') {
      final content = data['content'] as Map<String, dynamic>;
      for (final table in SyncSchema.resumeTables) {
        if (!content.containsKey(table)) {
          continue;
        }
        final columns = (await txn.rawQuery(
          'PRAGMA table_info($table)',
        )).map((r) => r['name']).toSet();
        final existing = await txn.query(
          table,
          where: 'user_id=?',
          whereArgs: [userId],
        );
        final retained = <int>{};
        for (final raw in content[table] as List) {
          final row = Map<String, Object?>.from(raw as Map)..remove('id');
          final projectKey = row.remove('project_client_id');
          final matches = existing
              .where((r) => r['sync_key'] == row['sync_key'])
              .toList();
          row.removeWhere((key, _) => !columns.contains(key));
          row['user_id'] = userId;
          if (table == 'reflections') {
            final projects = projectKey == null
                ? <Map<String, Object?>>[]
                : await txn.query(
                    'sync_records',
                    where: "user_id=? AND entity='project' AND client_id=?",
                    whereArgs: [userId, projectKey],
                  );
            row['project_id'] = projects.isEmpty
                ? null
                : projects.single['local_id'];
          }
          if (matches.isEmpty) {
            retained.add(await txn.insert(table, row));
          } else {
            final id = matches.single['id'] as int;
            retained.add(id);
            await txn.update(
              table,
              row,
              where: 'id=? AND user_id=?',
              whereArgs: [id, userId],
            );
          }
        }
        for (final row in existing) {
          if (!retained.contains(row['id'])) {
            await txn.delete(
              table,
              where: 'id=? AND user_id=?',
              whereArgs: [row['id'], userId],
            );
          }
        }
      }
      if (content['profile'] is Map) {
        final profile = Map<String, Object?>.from(content['profile'] as Map);
        profile.removeWhere(
          (key, _) => ![
            'full_name',
            'bio',
            'phone_number',
            'location',
            'website_url',
          ].contains(key),
        );
        if (profile.isNotEmpty) {
          await txn.update(
            'users',
            profile,
            where: 'id=?',
            whereArgs: [userId],
          );
        }
      }
      localId = 0;
    } else {
      final table = entity == 'portfolio' ? 'portfolios' : 'projects';
      Map<String, Object?> values;
      if (entity == 'portfolio') {
        values = {
          'user_id': userId,
          'title': data['title'],
          'summary': data['description'],
          'template_id': data['template_id'],
          'is_public': data['is_public'] == true ? 1 : 0,
          'custom_url': data['custom_url'],
          'status': data['status'] ?? 'draft',
          'reviewed_at': data['reviewed_at'],
          'rejection_reason': data['rejection_reason'],
          'created_at': data['created_at'],
          'updated_at': data['updated_at'],
          'deleted_at': data['deleted_at'],
        };
      } else {
        final parents = await txn.query(
          'sync_records',
          where: "user_id=? AND entity='portfolio' AND server_id=?",
          whereArgs: [userId, data['portfolio_id']],
        );
        if (parents.isEmpty) {
          throw StateError(
            'Missing parent portfolio in synchronization history.',
          );
        }
        final content = data['content'] as Map<String, dynamic>;
        values = {
          'user_id': userId,
          'portfolio_id': parents.single['local_id'],
          'created_at': data['created_at'],
          'updated_at': data['updated_at'],
          'deleted_at': data['deleted_at'],
          for (final key in [
            'title',
            'description',
            'tech_stack',
            'repository_url',
            'live_demo_url',
            'start_date',
            'end_date',
            'is_featured',
            'sort_order',
          ])
            if (content.containsKey(key)) key: content[key],
        };
      }
      if (localId == null) {
        localId = await txn.insert(table, values);
      } else {
        await txn.update(
          table,
          values,
          where: 'id=? AND user_id=?',
          whereArgs: [localId, userId],
        );
      }
    }
    await txn.insert('sync_records', {
      'user_id': userId,
      'entity': entity,
      'local_id': localId,
      'client_id': data['client_id'] ?? const Uuid().v4(),
      'server_id': data['id'],
      'revision': data['revision'],
      'remote_payload': null,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, Object?>>> problems(int userId) async {
    AccountSession.instance.requireUser(userId);
    return (await database.getDatabase()).query(
      'sync_queue',
      where: "user_id=? AND status IN ('conflict','failed')",
      whereArgs: [userId],
      orderBy: 'sequence',
    );
  }

  /// Conflict resolution is an explicit user decision. Accepting server content
  /// discards only this entity's pending edits, inside one local transaction.
  Future<void> resolve(
    int userId,
    String entity,
    int localId, {
    required bool useServer,
  }) async {
    AccountSession.instance.requireUser(userId);
    final epoch = AccountSession.instance.generation;
    final db = await database.getDatabase();
    await db.transaction((txn) async {
      AccountSession.instance.check(epoch);
      final map = (await txn.query(
        'sync_records',
        where: 'user_id=? AND entity=? AND local_id=?',
        whereArgs: [userId, entity, localId],
      )).single;
      final raw = map['remote_payload'] as String?;
      if (raw == null) {
        throw StateError(
          'Synchronize again to fetch the server revision before resolving.',
        );
      }
      final remote = jsonDecode(raw) as Map<String, dynamic>;
      if (useServer) {
        await txn.delete(
          'sync_queue',
          where: 'user_id=? AND entity=? AND local_id=?',
          whereArgs: [userId, entity, localId],
        );
        await txn.update('sync_control', {'suppressed': 1}, where: 'id=1');
        await _apply(txn, userId, {'entity': entity, 'payload': remote});
        await txn.update('sync_control', {'suppressed': 0}, where: 'id=1');
      } else {
        final rows = await txn.query(
          'sync_queue',
          where: 'user_id=? AND entity=? AND local_id=?',
          whereArgs: [userId, entity, localId],
          orderBy: 'sequence',
        );
        if (remote['deleted_at'] != null &&
            rows.isNotEmpty &&
            rows.last['action'] == 'delete') {
          await txn.delete(
            'sync_queue',
            where: 'user_id=? AND entity=? AND local_id=?',
            whereArgs: [userId, entity, localId],
          );
          await txn.update('sync_control', {'suppressed': 1}, where: 'id=1');
          await _apply(txn, userId, {'entity': entity, 'payload': remote});
          await txn.update('sync_control', {'suppressed': 0}, where: 'id=1');
          return;
        }
        final restoreBeforeEdits =
            remote['deleted_at'] != null &&
            rows.isNotEmpty &&
            entity != 'resume';
        if (restoreBeforeEdits) {
          final last = rows.last;
          final sequence = await txn.insert('sync_queue', {
            'operation_id': const Uuid().v4(),
            'user_id': userId,
            'entity': entity,
            'local_id': localId,
            'action': 'update',
            'payload': last['payload'],
          });
          final snapshots =
              'sync_snapshot_${entity == 'portfolio' ? 'portfolios' : 'projects'}';
          final saved = await txn.query(
            snapshots,
            where: 'sequence=?',
            whereArgs: [last['sequence']],
          );
          if (saved.isNotEmpty) {
            await txn.insert(
              snapshots,
              Map<String, Object?>.from(saved.single)..['sequence'] = sequence,
            );
          }
        }
        await txn.update(
          'sync_records',
          {
            'revision': remote['revision'],
            'server_id': remote['id'],
            'remote_payload': null,
          },
          where: 'user_id=? AND entity=? AND local_id=?',
          whereArgs: [userId, entity, localId],
        );
        for (final row in rows) {
          await txn.update(
            'sync_queue',
            {
              'operation_id': const Uuid().v4(),
              if (restoreBeforeEdits &&
                  row['sequence'] == rows.first['sequence'])
                'action': 'restore',
              'request': null,
              'status': 'pending',
              'retries': 0,
              'next_attempt_at': null,
              'error': null,
            },
            where: 'sequence=?',
            whereArgs: [row['sequence']],
          );
        }
      }
    });
  }

  Future<void> retryFailed(int userId) async {
    AccountSession.instance.requireUser(userId);
    await (await database.getDatabase()).update(
      'sync_queue',
      {'status': 'pending', 'retries': 0, 'next_attempt_at': null},
      where: "user_id=? AND status='failed'",
      whereArgs: [userId],
    );
  }
}

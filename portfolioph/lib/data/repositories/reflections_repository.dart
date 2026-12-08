import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:sqflite/sqflite.dart';

import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/reflections_model.dart';

class ReflectionsRepository {
  final DatabaseService _db;

  ReflectionsRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(ReflectionModel reflection) async {
    AccountSession.instance.requireUser(reflection.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: reflection.userId,
    );
    if (reflection.projectId != null) {
      await RepositoryScope.owns(db, 'projects', reflection.projectId);
    }
    final result = await db.insert(
      'reflections',
      reflection.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<ReflectionModel>> findByUserId(int userId) async {
    AccountSession.instance.requireUser(userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'reflections',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'reflection_date DESC, created_at DESC',
    );
    return rows.map(ReflectionModel.fromMap).toList();
  }

  Future<int> update(ReflectionModel reflection) async {
    AccountSession.instance.requireUser(reflection.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: reflection.userId,
    );
    if (reflection.projectId != null) {
      await RepositoryScope.owns(db, 'projects', reflection.projectId);
    }
    await RepositoryScope.owns(db, 'reflections', reflection.id);
    final result = await db.update(
      'reflections',
      reflection.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [reflection.id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'reflections', id);
    final result = await db.delete(
      'reflections',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }
}

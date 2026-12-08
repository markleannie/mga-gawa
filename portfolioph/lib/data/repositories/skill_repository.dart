import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
// lib/data/repositories/skill_repository.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:sqflite/sqflite.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/skill_model.dart';

class SkillRepository {
  final DatabaseService _db;

  SkillRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(SkillModel skill) async {
    AccountSession.instance.requireUser(skill.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: skill.userId,
    );
    final result = await db.insert(
      'skills',
      skill.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<SkillModel>> findByUserId(int userId) async {
    AccountSession.instance.requireUser(userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'skills',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'sort_order ASC, name ASC',
    );
    return rows.map(SkillModel.fromMap).toList();
  }

  Future<List<SkillModel>> findByCategory(int userId, String category) async {
    AccountSession.instance.requireUser(userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'skills',
      where: 'user_id = ? AND category = ?',
      whereArgs: [userId, category],
      orderBy: 'sort_order ASC',
    );
    return rows.map(SkillModel.fromMap).toList();
  }

  Future<int> update(SkillModel skill) async {
    AccountSession.instance.requireUser(skill.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: skill.userId,
    );
    await RepositoryScope.owns(db, 'skills', skill.id);
    final result = await db.update(
      'skills',
      skill.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [skill.id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'skills', id);
    final result = await db.delete(
      'skills',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }
}

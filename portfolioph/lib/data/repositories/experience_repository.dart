import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
// lib/data/repositories/experience_repository.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:sqflite/sqflite.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/experience_model.dart';

class ExperienceRepository {
  final DatabaseService _db;

  ExperienceRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(ExperienceModel experience) async {
    AccountSession.instance.requireUser(experience.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: experience.userId,
    );
    final result = await db.insert(
      'work_experience',
      experience.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<ExperienceModel>> findByUserId(int userId) async {
    AccountSession.instance.requireUser(userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'work_experience',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'sort_order ASC, start_date DESC',
    );
    return rows.map(ExperienceModel.fromMap).toList();
  }

  Future<int> update(ExperienceModel experience) async {
    AccountSession.instance.requireUser(experience.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: experience.userId,
    );
    await RepositoryScope.owns(db, 'work_experience', experience.id);
    final result = await db.update(
      'work_experience',
      experience.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [experience.id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'work_experience', id);
    final result = await db.delete(
      'work_experience',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }
}

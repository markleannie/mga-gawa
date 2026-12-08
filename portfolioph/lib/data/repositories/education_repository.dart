import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
// lib/data/repositories/education_repository.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:sqflite/sqflite.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/education_model.dart';

class EducationRepository {
  final DatabaseService _db;

  EducationRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(EducationModel education) async {
    AccountSession.instance.requireUser(education.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: education.userId,
    );
    final result = await db.insert(
      'education',
      education.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<EducationModel>> findByUserId(int userId) async {
    AccountSession.instance.requireUser(userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'education',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'sort_order ASC, start_date DESC',
    );
    return rows.map(EducationModel.fromMap).toList();
  }

  Future<int> update(EducationModel education) async {
    AccountSession.instance.requireUser(education.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: education.userId,
    );
    await RepositoryScope.owns(db, 'education', education.id);
    final result = await db.update(
      'education',
      education.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [education.id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'education', id);
    final result = await db.delete(
      'education',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }
}

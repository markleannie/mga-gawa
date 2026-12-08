import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:sqflite/sqflite.dart';

import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/skills_model.dart';

class SkillsRepository {
  final DatabaseService _db;

  SkillsRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(SkillsModel skill) async {
    AccountSession.instance.requireUser(skill.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: skill.userId,
    );
    final result = await db.insert(
      'skills_tracker',
      skill.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<SkillsModel>> findByUserId(int userId) async {
    AccountSession.instance.requireUser(userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'skills_tracker',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date_added DESC, name ASC',
    );
    return rows.map(SkillsModel.fromMap).toList();
  }

  Future<int> update(SkillsModel skill) async {
    AccountSession.instance.requireUser(skill.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: skill.userId,
    );
    await RepositoryScope.owns(db, 'skills_tracker', skill.id);
    final result = await db.update(
      'skills_tracker',
      skill.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [skill.id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'skills_tracker', id);
    final result = await db.delete(
      'skills_tracker',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }
}

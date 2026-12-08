import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:sqflite/sqflite.dart';

import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/student_skills_model.dart';

class StudentSkillsRepository {
  final DatabaseService _db;

  StudentSkillsRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(StudentSkillsModel skill) async {
    AccountSession.instance.requireUser(skill.studentId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: skill.studentId,
    );
    final result = await db.insert(
      'skills_tracker',
      skill.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<StudentSkillsModel>> findByStudentId(int studentId) async {
    AccountSession.instance.requireUser(studentId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: studentId);
    final rows = await db.query(
      'skills_tracker',
      where: 'user_id = ?',
      whereArgs: [studentId],
      orderBy: 'date_added DESC, name ASC',
    );
    return rows.map(StudentSkillsModel.fromMap).toList(growable: false);
  }

  Future<int> countByStudentId(int studentId) async {
    AccountSession.instance.requireUser(studentId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: studentId);
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM skills_tracker WHERE user_id = ?',
      [studentId],
    );
    return (rows.first['count'] as int?) ?? 0;
  }

  Future<int> update(StudentSkillsModel skill) async {
    AccountSession.instance.requireUser(skill.studentId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: skill.studentId,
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

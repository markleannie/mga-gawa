import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:sqflite/sqflite.dart';

import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/student_achievement_model.dart';

class StudentAchievementsRepository {
  final DatabaseService _db;

  StudentAchievementsRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(StudentAchievementModel achievement) async {
    AccountSession.instance.requireUser(achievement.studentId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: achievement.studentId,
    );
    final result = await db.insert(
      'achievements',
      achievement.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<StudentAchievementModel>> findByStudentId(int studentId) async {
    AccountSession.instance.requireUser(studentId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: studentId);
    final rows = await db.query(
      'achievements',
      where: 'user_id = ?',
      whereArgs: [studentId],
      orderBy: 'date_achieved DESC, created_at DESC',
    );
    return rows.map(StudentAchievementModel.fromMap).toList(growable: false);
  }

  Future<int> countByStudentId(int studentId) async {
    AccountSession.instance.requireUser(studentId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: studentId);
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM achievements WHERE user_id = ?',
      [studentId],
    );
    return (rows.first['count'] as int?) ?? 0;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'achievements', id);
    final result = await db.delete(
      'achievements',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }
}

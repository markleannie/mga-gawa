import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:sqflite/sqflite.dart';

import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/student_essay_model.dart';

class StudentEssaysRepository {
  final DatabaseService _db;

  StudentEssaysRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(StudentEssayModel essay) async {
    AccountSession.instance.requireUser(essay.studentId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: essay.studentId,
    );
    final result = await db.insert(
      'essays',
      essay.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<StudentEssayModel>> findByStudentId(int studentId) async {
    AccountSession.instance.requireUser(studentId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: studentId);
    final rows = await db.query(
      'essays',
      where: 'user_id = ?',
      whereArgs: [studentId],
      orderBy: 'created_at DESC',
    );
    return rows.map(StudentEssayModel.fromMap).toList(growable: false);
  }

  Future<int> countByStudentId(int studentId) async {
    AccountSession.instance.requireUser(studentId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: studentId);
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM essays WHERE user_id = ?',
      [studentId],
    );
    return (rows.first['count'] as int?) ?? 0;
  }

  Future<int> update(StudentEssayModel essay) async {
    AccountSession.instance.requireUser(essay.studentId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: essay.studentId,
    );
    await RepositoryScope.owns(db, 'essays', essay.id);
    final result = await db.update(
      'essays',
      essay.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [essay.id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'essays', id);
    final result = await db.delete(
      'essays',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }
}

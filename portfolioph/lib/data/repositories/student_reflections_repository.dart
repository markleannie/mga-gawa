import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:sqflite/sqflite.dart';

import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/student_reflections_model.dart';

class StudentReflectionsRepository {
  final DatabaseService _db;

  StudentReflectionsRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(StudentReflectionModel reflection) async {
    AccountSession.instance.requireUser(reflection.studentId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: reflection.studentId,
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

  Future<List<StudentReflectionModel>> findByStudentId(int studentId) async {
    AccountSession.instance.requireUser(studentId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: studentId);
    final rows = await db.query(
      'reflections',
      where: 'user_id = ?',
      whereArgs: [studentId],
      orderBy: 'reflection_date DESC, created_at DESC',
    );
    return rows.map(StudentReflectionModel.fromMap).toList(growable: false);
  }

  Future<int> countByStudentId(int studentId) async {
    AccountSession.instance.requireUser(studentId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: studentId);
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM reflections WHERE user_id = ?',
      [studentId],
    );
    return (rows.first['count'] as int?) ?? 0;
  }

  Future<int> update(StudentReflectionModel reflection) async {
    AccountSession.instance.requireUser(reflection.studentId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: reflection.studentId,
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

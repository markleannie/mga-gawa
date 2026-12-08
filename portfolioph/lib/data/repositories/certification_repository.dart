import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
// lib/data/repositories/certification_repository.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:sqflite/sqflite.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/certification_model.dart';

class CertificationRepository {
  final DatabaseService _db;

  CertificationRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(CertificationModel cert) async {
    AccountSession.instance.requireUser(cert.userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: cert.userId);
    final result = await db.insert(
      'certifications',
      cert.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<CertificationModel>> findByUserId(int userId) async {
    AccountSession.instance.requireUser(userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'certifications',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'sort_order ASC, issue_date DESC',
    );
    return rows.map(CertificationModel.fromMap).toList();
  }

  Future<int> update(CertificationModel cert) async {
    AccountSession.instance.requireUser(cert.userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: cert.userId);
    await RepositoryScope.owns(db, 'certifications', cert.id);
    final result = await db.update(
      'certifications',
      cert.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [cert.id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'certifications', id);
    final result = await db.delete(
      'certifications',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }
}

import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
// lib/data/repositories/portfolio_repository.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:sqflite/sqflite.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/portfolio_model.dart';

class PortfolioRepository {
  final DatabaseService _db;

  PortfolioRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(PortfolioModel portfolio) async {
    AccountSession.instance.requireUser(portfolio.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: portfolio.userId,
    );
    final result = await db.insert(
      'portfolios',
      portfolio.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<PortfolioModel?> findById(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'portfolios', id);
    final rows = await db.query(
      'portfolios',
      where: 'id = ? AND user_id = ? AND deleted_at IS NULL',
      whereArgs: [id, AccountSession.instance.requireUser()],
      limit: 1,
    );
    return rows.isEmpty ? null : PortfolioModel.fromMap(rows.first);
  }

  Future<List<PortfolioModel>> findByUserId(int userId) async {
    AccountSession.instance.requireUser(userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'portfolios',
      where: 'user_id = ? AND deleted_at IS NULL',
      whereArgs: [userId],
      orderBy: 'updated_at DESC',
    );
    return rows.map(PortfolioModel.fromMap).toList();
  }

  Future<int> update(PortfolioModel portfolio) async {
    AccountSession.instance.requireUser(portfolio.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: portfolio.userId,
    );
    await RepositoryScope.owns(db, 'portfolios', portfolio.id);
    final result = await db.update(
      'portfolios',
      portfolio.toMap(),
      where: 'id = ? AND user_id = ? AND deleted_at IS NULL',
      whereArgs: [portfolio.id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'portfolios', id);
    final result = await db.update(
      'portfolios',
      {'deleted_at': DateTime.now().toUtc().toIso8601String()},
      where: 'id = ? AND user_id = ? AND deleted_at IS NULL',
      whereArgs: [id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> restore(int id) async {
    final userId = AccountSession.instance.requireUser();
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'portfolios',
      where: 'id=? AND user_id=? AND deleted_at IS NOT NULL',
      whereArgs: [id, userId],
    );
    if (rows.isEmpty) {
      throw StateError('Deleted record is unavailable for your account.');
    }
    AccountSession.instance.requireUser(userId);
    final result = await db.update(
      'portfolios',
      {'deleted_at': null},
      where: 'id=? AND user_id=?',
      whereArgs: [id, userId],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<PortfolioModel>> deletedForUser(int userId) async {
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'portfolios',
      where: 'user_id=? AND deleted_at IS NOT NULL',
      whereArgs: [userId],
      orderBy: 'deleted_at DESC',
    );
    return rows.map(PortfolioModel.fromMap).toList();
  }
}

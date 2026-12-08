import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
// lib/data/repositories/project_repository.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:sqflite/sqflite.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/project_model.dart';

class ProjectRepository {
  final DatabaseService _db;

  ProjectRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(ProjectModel project) async {
    AccountSession.instance.requireUser(project.userId);

    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: project.userId,
    );
    await RepositoryScope.owns(db, 'portfolios', project.portfolioId);
    final result = await db.insert(
      'projects',
      project.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<ProjectModel?> findById(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'projects', id);
    final rows = await db.query(
      'projects',
      where: 'id = ? AND user_id = ? AND deleted_at IS NULL',
      whereArgs: [id, AccountSession.instance.requireUser()],
      limit: 1,
    );
    return rows.isEmpty ? null : ProjectModel.fromMap(rows.first);
  }

  Future<List<ProjectModel>> findByPortfolioId(
    int portfolioId, {
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'portfolios', portfolioId);
    final hasSearch = searchQuery != null && searchQuery.trim().isNotEmpty;
    final trimmedQuery = searchQuery?.trim();

    final rows = await db.query(
      'projects',
      where: hasSearch
          ? '''
            portfolio_id = ? AND user_id = ? AND deleted_at IS NULL
            AND (
              LOWER(title) LIKE LOWER(?)
              OR LOWER(COALESCE(description, '')) LIKE LOWER(?)
              OR LOWER(COALESCE(tech_stack, '')) LIKE LOWER(?)
            )
          '''
          : 'portfolio_id = ? AND user_id = ? AND deleted_at IS NULL',
      whereArgs: hasSearch
          ? [
              portfolioId,
              AccountSession.instance.requireUser(),
              '%$trimmedQuery%',
              '%$trimmedQuery%',
              '%$trimmedQuery%',
            ]
          : [portfolioId, AccountSession.instance.requireUser()],
      orderBy: 'sort_order ASC, created_at DESC',
      limit: limit,
      offset: offset,
    );
    return rows.map(ProjectModel.fromMap).toList();
  }

  Future<List<ProjectModel>> findFeaturedByUserId(int userId) async {
    AccountSession.instance.requireUser(userId);

    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'projects',
      where:
          'user_id = ? AND is_featured = 1 AND deleted_at IS NULL AND portfolio_id IN (SELECT id FROM portfolios WHERE deleted_at IS NULL)',
      whereArgs: [userId],
      orderBy: 'sort_order ASC',
    );
    return rows.map(ProjectModel.fromMap).toList();
  }

  Future<int> update(ProjectModel project) async {
    AccountSession.instance.requireUser(project.userId);

    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: project.userId,
    );
    await RepositoryScope.owns(db, 'portfolios', project.portfolioId);
    await RepositoryScope.owns(db, 'projects', project.id);
    final result = await db.update(
      'projects',
      project.toMap(),
      where: 'id = ? AND user_id = ? AND deleted_at IS NULL',
      whereArgs: [project.id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'projects', id);
    final result = await db.update(
      'projects',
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
      'projects',
      where: 'id=? AND user_id=? AND deleted_at IS NOT NULL',
      whereArgs: [id, userId],
    );
    if (rows.isEmpty) {
      throw StateError('Deleted record is unavailable for your account.');
    }
    await RepositoryScope.owns(
      db,
      'portfolios',
      rows.single['portfolio_id'] as int,
    );
    AccountSession.instance.requireUser(userId);
    final result = await db.update(
      'projects',
      {'deleted_at': null},
      where: 'id=? AND user_id=?',
      whereArgs: [id, userId],
    );
    LocalChangeBus.changed();
    return result;
  }
}

import 'package:portfolioph/data/services/local_change_bus.dart';
import 'package:portfolioph/data/services/repository_scope.dart';
import 'package:portfolioph/data/services/account_session.dart';
// lib/data/repositories/contact_repository.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:sqflite/sqflite.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/contact_model.dart';

class ContactRepository {
  final DatabaseService _db;

  ContactRepository({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService();

  Future<int> insert(ContactModel contact) async {
    AccountSession.instance.requireUser(contact.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: contact.userId,
    );
    final result = await db.insert(
      'contacts',
      contact.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<List<ContactModel>> findByUserId(int userId) async {
    AccountSession.instance.requireUser(userId);
    final db = await RepositoryScope.open(_db.getDatabase, userId: userId);
    final rows = await db.query(
      'contacts',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'sort_order ASC',
    );
    return rows.map(ContactModel.fromMap).toList();
  }

  Future<int> update(ContactModel contact) async {
    AccountSession.instance.requireUser(contact.userId);
    final db = await RepositoryScope.open(
      _db.getDatabase,
      userId: contact.userId,
    );
    await RepositoryScope.owns(db, 'contacts', contact.id);
    final result = await db.update(
      'contacts',
      contact.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [contact.id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }

  Future<int> delete(int id) async {
    final db = await RepositoryScope.open(_db.getDatabase);
    await RepositoryScope.owns(db, 'contacts', id);
    final result = await db.delete(
      'contacts',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, AccountSession.instance.requireUser()],
    );
    LocalChangeBus.changed();
    return result;
  }
}

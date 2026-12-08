import 'package:sqflite/sqflite.dart';
import 'account_session.dart';

class RepositoryScope {
  static Future<Database> open(
    Future<Database> Function() open, {
    int? userId,
  }) async {
    final session = AccountSession.instance;
    session.requireUser(userId);
    final epoch = session.generation;
    final db = await open();
    session.check(epoch);
    return db;
  }

  static Future<void> owns(Database db, String table, int? id) async {
    final userId = AccountSession.instance.requireUser();
    final epoch = AccountSession.instance.generation;
    final rows = await db.query(
      table,
      columns: ['id'],
      where:
          'id = ? AND user_id = ?${table == 'portfolios' || table == 'projects' ? ' AND deleted_at IS NULL' : ''}',
      whereArgs: [id, userId],
      limit: 1,
    );
    AccountSession.instance.check(epoch);
    AccountSession.instance.requireUser(userId);
    if (rows.isEmpty) {
      throw StateError('Record access denied.');
    }
  }
}

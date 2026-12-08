import 'package:sqflite/sqflite.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/services/repository_scope.dart';

abstract class AppSettingRepository {
  Future<String?> read(int userId, String key);
  Future<void> write(int userId, String key, String value);
}

class AppSettingRepositoryImpl implements AppSettingRepository {
  final DatabaseService database;
  AppSettingRepositoryImpl({DatabaseService? database})
    : database = database ?? DatabaseService();
  void _key(String key) {
    if (key.isEmpty ||
        RegExp('password|token|secret', caseSensitive: false).hasMatch(key)) {
      throw ArgumentError('Credentials require platform secure storage.');
    }
  }

  @override
  Future<String?> read(int userId, String key) async {
    _key(key);
    final db = await RepositoryScope.open(database.getDatabase, userId: userId);
    final rows = await db.query(
      'app_settings',
      where: 'user_id=? AND setting_key=?',
      whereArgs: [userId, key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single['setting_value'] as String;
  }

  @override
  Future<void> write(int userId, String key, String value) async {
    _key(key);
    final db = await RepositoryScope.open(database.getDatabase, userId: userId);
    await db.insert('app_settings', {
      'user_id': userId,
      'setting_key': key,
      'setting_value': value,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

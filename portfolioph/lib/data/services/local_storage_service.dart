import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive installation preferences. Account data uses scoped SQLite;
/// authentication credentials use platform secure storage.
class LocalStorageService {
  void _validate(String key) {
    if (RegExp(
      'password|token|secret|userId|session',
      caseSensitive: false,
    ).hasMatch(key)) {
      throw ArgumentError('Identity and credentials require secure storage.');
    }
  }

  Future<String?> readString(String key) async {
    _validate(key);
    return (await SharedPreferences.getInstance()).getString(key);
  }

  Future<void> writeString(String key, String value) async {
    _validate(key);
    await (await SharedPreferences.getInstance()).setString(key, value);
  }
}

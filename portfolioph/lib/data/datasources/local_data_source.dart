import 'package:portfolioph/data/repositories/app_setting_repository.dart';

/// Account-scoped settings facade; content SQL remains in feature repositories.
abstract class LocalDataSource {
  Future<String?> readSetting(int userId, String key);
  Future<void> writeSetting(int userId, String key, String value);
}

class LocalDataSourceImpl implements LocalDataSource {
  final AppSettingRepository settings;
  LocalDataSourceImpl({AppSettingRepository? settings})
    : settings = settings ?? AppSettingRepositoryImpl();
  @override
  Future<String?> readSetting(int userId, String key) =>
      settings.read(userId, key);
  @override
  Future<void> writeSetting(int userId, String key, String value) =>
      settings.write(userId, key, value);
}

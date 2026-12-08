import 'package:portfolioph/data/services/api_service.dart';

abstract class RemoteDataSource {
  Future<Map<String, dynamic>> pull({required int cursor});
  Future<Map<String, dynamic>> push(Map<String, dynamic> operation);
}

class RemoteDataSourceImpl implements RemoteDataSource {
  final ApiService api;
  RemoteDataSourceImpl({ApiService? api}) : api = api ?? ApiService.instance;
  @override
  Future<Map<String, dynamic>> pull({required int cursor}) =>
      api.request('GET', 'sync?cursor=$cursor&limit=50');
  @override
  Future<Map<String, dynamic>> push(Map<String, dynamic> operation) =>
      api.request('POST', 'sync', body: operation);
}

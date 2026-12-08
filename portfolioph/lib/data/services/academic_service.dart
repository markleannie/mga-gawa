import 'api_service.dart';

class AcademicService {
  final ApiService api;
  AcademicService({ApiService? api}) : api = api ?? ApiService.instance;
  Future<List<Map<String, dynamic>>> progress() async {
    final result = <Map<String, dynamic>>[];
    int? page = 1;
    while (page != null) {
      final response = await api.request('GET', 'academic/progress?page=$page');
      result.addAll((response['data'] as List).cast<Map<String, dynamic>>());
      page = response['next_page'] as int?;
    }
    return result;
  }
}

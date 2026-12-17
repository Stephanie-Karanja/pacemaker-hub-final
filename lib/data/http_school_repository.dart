import '../models/school.dart';
import 'api_client.dart';
import 'school_repository.dart';

class HttpSchoolRepository implements SchoolRepository {
  final ApiClient _api = ApiClient();

  School _parseSchool(Map<String, dynamic> data) {
    return School(
      id: data['id'] as String,
      name: data['name'] as String,
      location: data['location'] as String?,
      totalStudents: data['total_students'] as int?,
      boys: data['boys'] as int?,
      girls: data['girls'] as int?,
      learnerCount: data['learner_count'] as int?,
    );
  }

  @override
  Future<List<School>> getSchools() async {
    final data = await _api.get('/api/schools') as List;
    return data.map((item) => _parseSchool(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<School> addSchool({
    required String name,
    required String location,
    int boys = 0,
    int girls = 0,
  }) async {
    final data = await _api.post('/api/schools', {
      'name': name,
      'location': location,
      'total_students': boys + girls,
      'boys': boys,
      'girls': girls,
    }) as Map<String, dynamic>;

    return _parseSchool(data);
  }

  Future<School> updateSchoolCounts(String schoolId, int boys, int girls) async {
    final data = await _api.put('/api/schools/$schoolId/counts', {
      'boys': boys,
      'girls': girls,
    }) as Map<String, dynamic>;

    return _parseSchool(data);
  }
}

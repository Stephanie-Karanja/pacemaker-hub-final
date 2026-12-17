import '../models/day_attendance.dart';
import '../models/volunteer.dart';
import 'api_client.dart';
import 'attendance_repository.dart';
import 'auth_repository.dart';
import 'volunteer_repository.dart';

class HttpVolunteerRepository implements VolunteerRepository {
  HttpVolunteerRepository({required this.attendance});

  final AttendanceRepository attendance;
  final ApiClient _api = ApiClient();

  Volunteer _parseVolunteer(Map<String, dynamic> data) {
    return Volunteer(
      id: data['id'] as String,
      name: data['name'] as String,
      cohort: (data['cohort'] ?? 1) as int,
      email: (data['email'] ?? '') as String,
      schoolName: (data['school_name'] ?? '') as String,
      phone: (data['phone'] ?? '') as String,
      classes: (data['classes'] ?? '') as String,
      subjects: (data['subjects'] ?? '') as String,
      isActive: data['is_active'] != false,
    );
  }

  @override
  Future<List<Volunteer>> getVolunteers() async {
    try {
      final data = await _api.get('/api/volunteers') as List;
      final list = data.map((item) => _parseVolunteer(item as Map<String, dynamic>)).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    } on ApiException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<List<DayAttendance>> getWeekHours(
      String volunteerId,
      DateTime weekStart,
      ) {
    return attendance.getWeek(volunteerId, weekStart);
  }

  @override
  Future<Volunteer> createVolunteer(NewVolunteer v) async {
    try {
      final data = await _api.post('/api/volunteers', {
        'name': v.name,
        'email': v.email,
        'phone': v.phone,
        'school_name': v.schoolName,
        'cohort': v.cohort,
        'temporary_password': v.temporaryPassword,
      }) as Map<String, dynamic>;

      return _parseVolunteer(data);
    } on ApiException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<void> updateSchool(String volId, String schoolId, String schoolName) async {
    await _api.put('/api/volunteers/$volId/school', {
      'school_id': schoolId,
      'school_name': schoolName,
    });
  }

  @override
  Future<void> updateStatus(String volId, bool isActive) async {
    await _api.put('/api/volunteers/$volId/status', {
      'is_active': isActive,
    });
  }
}

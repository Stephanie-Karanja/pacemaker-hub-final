import '../models/attendance_record.dart';
import '../models/day_attendance.dart';
import 'api_client.dart';
import 'attendance_repository.dart';

class HttpAttendanceRepository implements AttendanceRepository {
  final ApiClient _api = ApiClient();

  AttendanceRecord _parseRecord(Map<String, dynamic> data) {
    final checkInStr = data['check_in'] as String?;
    final checkOutStr = data['check_out'] as String?;
    return AttendanceRecord(
      checkIn: checkInStr != null ? DateTime.parse(checkInStr).toLocal() : null,
      checkOut: checkOutStr != null ? DateTime.parse(checkOutStr).toLocal() : null,
    );
  }

  @override
  Future<AttendanceRecord> getToday(String userId) async {
    final data = await _api.get('/api/attendance/today/$userId');
    return _parseRecord(data as Map<String, dynamic>);
  }

  @override
  Future<AttendanceRecord> checkIn(String userId) async {
    final data = await _api.post('/api/attendance/check-in', {'userId': userId});
    return _parseRecord(data as Map<String, dynamic>);
  }

  @override
  Future<AttendanceRecord> checkOut(String userId) async {
    final data = await _api.post('/api/attendance/check-out', {'userId': userId});
    return _parseRecord(data as Map<String, dynamic>);
  }

  @override
  Future<List<DayAttendance>> getWeek(String userId, DateTime weekStart) async {
    final weekStartStr = weekStart.toIso8601String();
    final data = await _api.get('/api/attendance/week?userId=$userId&weekStart=$weekStartStr');
    final list = data as List;
    return list.map((item) {
      final map = item as Map<String, dynamic>;
      final date = DateTime.parse(map['date'] as String).toLocal();
      final record = _parseRecord(map);
      return DayAttendance(date: date, record: record);
    }).toList();
  }
}

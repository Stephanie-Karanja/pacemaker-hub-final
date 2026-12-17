import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_record.dart';
import '../models/day_attendance.dart';
import '../utils/formatters.dart';
import 'attendance_repository.dart';

class FirestoreAttendanceRepository implements AttendanceRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  @override
  Future<AttendanceRecord> getToday(String userId) async {
    final now = DateTime.now();
    final key = _dateKey(now);
    final doc = await _firestore.collection('users').doc(userId).collection('attendance').doc(key).get();
    if (!doc.exists) return const AttendanceRecord();
    final data = doc.data()!;
    return AttendanceRecord(
      checkIn: data['check_in'] != null ? DateTime.parse(data['check_in'] as String).toLocal() : null,
      checkOut: data['check_out'] != null ? DateTime.parse(data['check_out'] as String).toLocal() : null,
    );
  }

  @override
  Future<AttendanceRecord> checkIn(String userId) async {
    final now = DateTime.now().toUtc();
    final key = _dateKey(now.toLocal());
    final ref = _firestore.collection('users').doc(userId).collection('attendance').doc(key);
    
    final doc = await ref.get();
    if (doc.exists && doc.data()?['check_in'] != null) {
      final data = doc.data()!;
      return AttendanceRecord(
        checkIn: DateTime.parse(data['check_in'] as String).toLocal(),
        checkOut: data['check_out'] != null ? DateTime.parse(data['check_out'] as String).toLocal() : null,
      );
    }

    final recordMap = {'check_in': now.toIso8601String(), 'check_out': null};
    await ref.set(recordMap, SetOptions(merge: true));
    return AttendanceRecord(checkIn: now.toLocal());
  }

  @override
  Future<AttendanceRecord> checkOut(String userId) async {
    final now = DateTime.now().toUtc();
    final key = _dateKey(now.toLocal());
    final ref = _firestore.collection('users').doc(userId).collection('attendance').doc(key);

    final doc = await ref.get();
    if (!doc.exists || doc.data()?['check_in'] == null) {
      throw StateError('Cannot check out before checking in.');
    }

    final data = doc.data()!;
    final checkInTime = DateTime.parse(data['check_in'] as String);

    await ref.update({'check_out': now.toIso8601String()});
    return AttendanceRecord(
      checkIn: checkInTime.toLocal(),
      checkOut: now.toLocal(),
    );
  }

  @override
  Future<List<DayAttendance>> getWeek(String userId, DateTime weekStart) async {
    final days = <DayAttendance>[];
    for (var i = 0; i < 5; i++) {
      final date = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
      final key = _dateKey(date);
      final doc = await _firestore.collection('users').doc(userId).collection('attendance').doc(key).get();
      
      AttendanceRecord record = const AttendanceRecord();
      if (doc.exists) {
        final data = doc.data()!;
        record = AttendanceRecord(
          checkIn: data['check_in'] != null ? DateTime.parse(data['check_in'] as String).toLocal() : null,
          checkOut: data['check_out'] != null ? DateTime.parse(data['check_out'] as String).toLocal() : null,
        );
      }
      days.add(DayAttendance(date: date, record: record));
    }
    return days;
  }
}

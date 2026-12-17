import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../models/day_attendance.dart';
import '../models/volunteer.dart';
import 'attendance_repository.dart';
import 'volunteer_repository.dart';

class FirestoreVolunteerRepository implements VolunteerRepository {
  FirestoreVolunteerRepository({required this.attendance});

  final AttendanceRepository attendance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Volunteer _parseDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Volunteer(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      cohort: (data['cohort'] ?? 1) as int,
      schoolName: (data['schoolName'] ?? data['school_name'] ?? '') as String,
      phone: (data['phone'] ?? '') as String,
      classes: (data['classes'] ?? '') as String,
      subjects: (data['subjects'] ?? '') as String,
    );
  }

  @override
  Future<List<Volunteer>> getVolunteers() async {
    final snap = await _firestore.collection('users').where('role', isEqualTo: 'volunteer').get();
    final list = snap.docs.map(_parseDoc).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  @override
  Future<List<DayAttendance>> getWeekHours(String volunteerId, DateTime weekStart) {
    return attendance.getWeek(volunteerId, weekStart);
  }

  @override
  Future<Volunteer> createVolunteer(NewVolunteer v) async {
    fb.UserCredential cred;
    try {
      cred = await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: v.email.trim(),
        password: v.temporaryPassword,
      );
    } catch (_) {
      cred = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
        email: v.email.trim(),
        password: v.temporaryPassword,
      );
    }
    final authUid = cred.user!.uid;
    final cleanName = v.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_').replaceAll(RegExp(r'_+'), '_');
    final docId = 'volunteer_$cleanName';

    final docData = {
      'id': docId,
      'auth_uid': authUid,
      'name': v.name,
      'email': v.email.trim(),
      'phone': v.phone,
      'schoolName': v.schoolName,
      'school_name': v.schoolName,
      'cohort': v.cohort,
      'role': 'volunteer',
      'mustChangePassword': true,
      'must_change_password': true,
      'is_active': true,
      'classes': '',
      'subjects': '',
    };

    await _firestore.collection('users').doc(docId).set(docData);

    return Volunteer(
      id: docId,
      name: v.name,
      cohort: v.cohort,
      schoolName: v.schoolName,
      phone: v.phone,
    );
  }

  @override
  Future<void> updateSchool(String volunteerId, String schoolId, String schoolName) async {
    await _firestore.collection('users').doc(volunteerId).update({
      'schoolName': schoolName,
      'school_name': schoolName,
      'school_id': schoolId,
    });
  }

  @override
  Future<void> updateStatus(String volunteerId, bool isActive) async {
    await _firestore.collection('users').doc(volunteerId).update({
      'is_active': isActive,
    });
  }
}

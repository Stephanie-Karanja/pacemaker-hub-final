import '../models/day_attendance.dart';
import '../models/profile_details.dart';
import '../models/volunteer.dart';
import 'attendance_repository.dart';
import 'auth_repository.dart';
import 'profile_repository.dart';

/// What coordinators use to look at volunteers. Every coordinator sees
/// every volunteer, not only the ones they registered.
abstract class VolunteerRepository {
  Future<List<Volunteer>> getVolunteers();

  /// A volunteer's Monday to Friday attendance for the week starting on
  /// [weekStart] (a Monday).
  Future<List<DayAttendance>> getWeekHours(String volunteerId, DateTime weekStart);

  /// Creates the volunteer's account with the temporary password the
  /// coordinator chose, and returns the new volunteer. Throws an
  /// [AuthException] if the email is already in use.
  Future<Volunteer> createVolunteer(NewVolunteer volunteer);

  /// Moves the volunteer to another school. Learners already registered
  /// stay at the school where they were created.
  Future<void> updateSchool(String volunteerId, String schoolId, String schoolName);

  /// Blocks login. Existing hours, learners and sessions are kept.
  Future<void> updateStatus(String volunteerId, bool isActive);
}

/// Fake directory for the prototype. The first volunteer is the test
/// login (Gift): his phone, classes and subjects come from what he types
/// on his own Profile, and his check-ins show up in his week.
class MockVolunteerRepository implements VolunteerRepository {
  MockVolunteerRepository({
    required this.profiles,
    required this.attendance,
    required this.auth,
  });

  final ProfileRepository profiles;
  final AttendanceRepository attendance;
  final AuthRepository auth;

  final List<Volunteer> _created = [];
  int _nextId = 1;

  static const _testVolunteerId = 'v1';

  static const List<Volunteer> _others = [
    Volunteer(
      id: 'd1',
      name: 'Glory Vivian',
      cohort: 2,
      schoolName: "St. Paul's Gachororo",
      phone: '0700 000 001',
      classes: 'Grade 5, Grade 8',
      subjects: 'Creative Arts, Pre-Technical Studies',
    ),
    Volunteer(
      id: 'd2',
      name: 'Abigael Wanjiku',
      cohort: 1,
      schoolName: "St. Paul's Gachororo",
      phone: '0700 000 002',
      classes: 'Grade 3',
      subjects: 'English Language Activities',
    ),
    Volunteer(
      id: 'd3',
      name: 'Mirriam',
      cohort: 1,
      schoolName: "St. Paul's Gachororo",
      phone: '0700 000 003',
      classes: 'Grade 4, Grade 5',
      subjects: 'English, Kiswahili',
    ),
    Volunteer(
      id: 'd4',
      name: 'Clariss',
      cohort: 2,
      schoolName: 'Kiwanja Primary',
      phone: '0700 000 004',
      classes: 'Grade 6',
      subjects: 'Mathematics',
    ),
    Volunteer(
      id: 'd5',
      name: 'Aida',
      cohort: 1,
      schoolName: 'Mathare Primary',
      phone: '0700 000 005',
      classes: 'Grade 2, Grade 3',
      subjects: 'Mathematical Activities',
    ),
    Volunteer(
      id: 'd6',
      name: 'Natasha',
      cohort: 2,
      schoolName: 'Githurai Primary',
      phone: '0700 000 006',
      classes: 'Grade 7',
      subjects: 'Integrated Science',
    ),
  ];

  @override
  Future<List<Volunteer>> getVolunteers() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final details = await profiles.getDetails(_testVolunteerId);
    final test = Volunteer(
      id: _testVolunteerId,
      name: 'Gift Lovet',
      cohort: 2,
      schoolName: "St. Paul's Gachororo",
      phone: details.phone,
      classes: details.classes,
      subjects: details.subjects,
    );

    final list = [test, ..._others, ..._created];
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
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
    await Future<void>.delayed(const Duration(milliseconds: 700));

    final id = 'n${_nextId++}';

    // Mock only: give the new volunteer a working login. The real backend
    // does this as part of creating the account.
    final a = auth;
    if (a is MockAuthRepository) {
      a.registerAccount(
        id: id,
        name: v.name,
        email: v.email,
        password: v.temporaryPassword,
      );
    }

    // The phone number the coordinator typed becomes the starting value on
    // the volunteer's Profile, which they can change later.
    await profiles.saveDetails(id, ProfileDetails(phone: v.phone));

    final volunteer = Volunteer(
      id: id,
      name: v.name,
      cohort: v.cohort,
      schoolName: v.schoolName,
      phone: v.phone,
    );
    _created.add(volunteer);
    return volunteer;
  }

  @override
  Future<void> updateSchool(
    String volunteerId,
    String schoolId,
    String schoolName,
  ) async {
    throw const AuthException('School changes need the live backend.');
  }

  @override
  Future<void> updateStatus(String volunteerId, bool isActive) async {
    throw const AuthException('Account changes need the live backend.');
  }
}
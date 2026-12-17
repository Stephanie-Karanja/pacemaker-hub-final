import '../models/tarl_camp.dart';
import 'announcement_repository.dart';
import 'assistant_repository.dart';
import 'attendance_repository.dart';
import 'auth_repository.dart';
import 'coordinator_repository.dart';
import 'firebase_auth_repository.dart';
import 'firestore_announcement_repository.dart';
import 'firestore_attendance_repository.dart';
import 'firestore_coordinator_repository.dart';
import 'firestore_learner_repository.dart';
import 'firestore_profile_repository.dart';
import 'firestore_school_repository.dart';
import 'firestore_session_repository.dart';
import 'firestore_tarl_progress_repository.dart';
import 'firestore_volunteer_repository.dart';
import 'http_assistant_repository.dart';
import 'learner_repository.dart';
import 'profile_repository.dart';
import 'school_repository.dart';
import 'session_repository.dart';
import 'tarl_progress_repository.dart';
import 'tarl_repository.dart';
import 'volunteer_repository.dart';

String currentUserId = 's1';

final AuthRepository authRepository = FirebaseAuthRepository();
final AttendanceRepository attendanceRepository = FirestoreAttendanceRepository();
final VolunteerRepository volunteerRepository = FirestoreVolunteerRepository(
  attendance: attendanceRepository,
);
final SchoolRepository schoolRepository = FirestoreSchoolRepository();
final LearnerRepository learnerRepository = FirestoreLearnerRepository();
final SessionRepository sessionRepository = FirestoreSessionRepository();
final AnnouncementRepository announcementRepository =
    FirestoreAnnouncementRepository();
final ProfileRepository profileRepository = FirestoreProfileRepository();
final AssistantRepository assistantRepository = HttpAssistantRepository();
final TarlProgressRepository tarlProgressRepository =
    FirestoreTarlProgressRepository();
final CoordinatorRepository coordinatorRepository =
    FirestoreCoordinatorRepository();

class ServerTarlRepository implements TarlRepository {
  @override
  Future<TarlCamp> getCamp(String userId) async {
    final vols = await volunteerRepository.getVolunteers();
    final match = vols.where((v) => v.id == userId);
    final schoolName =
        match.isNotEmpty ? match.first.schoolName : "St. Paul's Gachororo";
    return TarlCamp(schoolName: schoolName);
  }
}

final TarlRepository tarlRepository = ServerTarlRepository();

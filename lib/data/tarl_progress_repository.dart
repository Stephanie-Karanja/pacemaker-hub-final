import '../models/school_learner.dart';
import 'learner_repository.dart';
import 'session_repository.dart';
import 'volunteer_repository.dart';

/// What coordinators use to follow TaRL: learners per school, and how each
/// learner is doing session by session.
abstract class TarlProgressRepository {
  /// Every learner enrolled by any volunteer at this school.
  Future<List<SchoolLearner>> getSchoolLearners(String schoolName);

  /// One learner's attendance, progress rating and note for each session,
  /// in session order.
  Future<List<LearnerSession>> getLearnerSessions({
    required String volunteerId,
    required String learnerId,
  });
}

/// Built from the other fake repositories, so what volunteers enrol and
/// record shows up here.
class MockTarlProgressRepository implements TarlProgressRepository {
  MockTarlProgressRepository({
    required this.volunteers,
    required this.learners,
    required this.sessions,
  });

  final VolunteerRepository volunteers;
  final LearnerRepository learners;
  final SessionRepository sessions;

  @override
  Future<List<SchoolLearner>> getSchoolLearners(String schoolName) async {
    final atSchool = (await volunteers.getVolunteers())
        .where((v) => v.schoolName == schoolName);

    final result = <SchoolLearner>[];
    for (final v in atSchool) {
      for (final learner in await learners.getLearners(v.id)) {
        result.add(SchoolLearner(
          learner: learner,
          volunteerId: v.id,
          volunteerName: v.name,
        ));
      }
    }
    result.sort((a, b) => a.learner.name.compareTo(b.learner.name));
    return result;
  }

  @override
  Future<List<LearnerSession>> getLearnerSessions({
    required String volunteerId,
    required String learnerId,
  }) async {
    final all = await sessions.getSessions(volunteerId);
    return [
      for (final s in all)
        LearnerSession(
          number: s.number,
          date: s.date,
          present: s.attendance[learnerId],
          progress: s.progress[learnerId],
          note: s.notes[learnerId] ?? '',
        ),
    ];
  }
}
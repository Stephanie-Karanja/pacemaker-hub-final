import '../models/learner.dart';
import '../models/school_learner.dart';
import '../models/tarl_session.dart';
import 'api_client.dart';
import 'tarl_progress_repository.dart';

class HttpTarlProgressRepository implements TarlProgressRepository {
  final ApiClient _api = ApiClient();

  Gender _parseGender(String str) {
    return str == 'Girl' ? Gender.girl : Gender.boy;
  }

  ReadingLevel _parseLevel(String str) {
    switch (str) {
      case 'Letter level':
        return ReadingLevel.letter;
      case 'Word level':
        return ReadingLevel.word;
      case 'Paragraph':
        return ReadingLevel.paragraph;
      case 'Story':
        return ReadingLevel.story;
      case 'Beginner':
      default:
        return ReadingLevel.beginner;
    }
  }

  Progress? _parseProgress(String? str) {
    if (str == null) return null;
    switch (str) {
      case 'Improving':
        return Progress.improving;
      case 'No change':
        return Progress.noChange;
      case 'Not improving':
        return Progress.notImproving;
      default:
        return null;
    }
  }

  @override
  Future<List<SchoolLearner>> getSchoolLearners(String schoolName) async {
    final encoded = Uri.encodeComponent(schoolName);
    final data = await _api.get('/api/tarl/progress/school/$encoded') as List;

    final result = <SchoolLearner>[];
    for (final item in data) {
      final map = item as Map<String, dynamic>;
      final lMap = map['learner'] as Map<String, dynamic>;

      final learner = Learner(
        id: lMap['id'] as String,
        name: lMap['name'] as String,
        gender: _parseGender(lMap['gender'] as String),
        level: _parseLevel(lMap['level'] as String),
      );

      result.add(SchoolLearner(
        learner: learner,
        volunteerId: map['volunteer_id'] as String,
        volunteerName: map['volunteer_name'] as String,
      ));
    }
    result.sort((a, b) => a.learner.name.compareTo(b.learner.name));
    return result;
  }

  @override
  Future<List<LearnerSession>> getLearnerSessions({
    required String volunteerId,
    required String learnerId,
  }) async {
    final data = await _api.get('/api/tarl/progress/learner?volunteerId=$volunteerId&learnerId=$learnerId') as List;

    return data.map((item) {
      final map = item as Map<String, dynamic>;
      return LearnerSession(
        number: (map['number'] ?? 1) as int,
        date: DateTime.parse(map['date'] as String).toLocal(),
        present: map['present'] as bool?,
        progress: _parseProgress(map['progress'] as String?),
        note: (map['note'] ?? '') as String,
      );
    }).toList();
  }
}

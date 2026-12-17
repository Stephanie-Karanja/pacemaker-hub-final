import '../models/learner.dart';
import 'api_client.dart';
import 'learner_repository.dart';

class HttpLearnerRepository implements LearnerRepository {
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

  Learner _parseLearner(Map<String, dynamic> data) {
    return Learner(
      id: data['id'] as String,
      name: data['name'] as String,
      gender: _parseGender(data['gender'] as String),
      level: _parseLevel(data['level'] as String),
    );
  }

  @override
  Future<List<Learner>> getLearners(String userId) async {
    final data = await _api.get('/api/learners/$userId') as List;
    return data.map((item) => _parseLearner(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<Learner>> enrollLearners(
      String userId,
      List<NewLearner> learners,
      ) async {
    final payload = learners.map((l) => {
      'name': l.name,
      'gender': l.gender.label,
      'level': l.level.label,
    }).toList();

    final data = await _api.post('/api/learners', {
      'userId': userId,
      'learners': payload,
    }) as List;

    return data.map((item) => _parseLearner(item as Map<String, dynamic>)).toList();
  }
}

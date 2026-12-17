import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/learner.dart';
import 'learner_repository.dart';

class FirestoreLearnerRepository implements LearnerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Gender _parseGender(String str) => str == 'Girl' ? Gender.girl : Gender.boy;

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

  @override
  Future<List<Learner>> getLearners(String userId) async {
    final snap = await _firestore.collection('users').doc(userId).collection('learners').get();
    return snap.docs.map((doc) {
      final data = doc.data();
      return Learner(
        id: doc.id,
        name: (data['name'] ?? '') as String,
        gender: _parseGender((data['gender'] ?? 'Boy') as String),
        level: _parseLevel((data['level'] ?? 'Beginner') as String),
      );
    }).toList();
  }

  @override
  Future<List<Learner>> enrollLearners(
      String userId,
      List<NewLearner> learners,
      ) async {
    final col = _firestore.collection('users').doc(userId).collection('learners');
    for (final l in learners) {
      await col.add({
        'name': l.name,
        'gender': l.gender.label,
        'level': l.level.label,
      });
    }
    return getLearners(userId);
  }
}

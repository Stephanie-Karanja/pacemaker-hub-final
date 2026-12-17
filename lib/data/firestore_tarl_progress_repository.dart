import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/learner.dart';
import '../models/school_learner.dart';
import '../models/tarl_session.dart';
import 'tarl_progress_repository.dart';

class FirestoreTarlProgressRepository implements TarlProgressRepository {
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
    final vSnap = await _firestore.collection('users')
        .where('role', isEqualTo: 'volunteer')
        .where('schoolName', isEqualTo: schoolName)
        .get();

    final result = <SchoolLearner>[];
    for (final vDoc in vSnap.docs) {
      final vData = vDoc.data();
      final vId = vDoc.id;
      final vName = (vData['name'] ?? 'Volunteer') as String;

      final lSnap = await _firestore.collection('users').doc(vId).collection('learners').get();
      for (final lDoc in lSnap.docs) {
        final lData = lDoc.data();
        final learner = Learner(
          id: lDoc.id,
          name: (lData['name'] ?? '') as String,
          gender: _parseGender((lData['gender'] ?? 'Boy') as String),
          level: _parseLevel((lData['level'] ?? 'Beginner') as String),
        );
        result.add(SchoolLearner(
          learner: learner,
          volunteerId: vId,
          volunteerName: vName,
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
    final sSnap = await _firestore.collection('users').doc(volunteerId).collection('sessions').orderBy('number').get();
    
    return sSnap.docs.map((doc) {
      final data = doc.data();
      final attMap = Map<String, bool>.from((data['attendance'] as Map?) ?? {});
      final progMap = Map<String, String>.from((data['progress'] as Map?) ?? {});
      final notesMap = Map<String, String>.from((data['notes'] as Map?) ?? {});

      return LearnerSession(
        number: (data['number'] ?? 1) as int,
        date: DateTime.parse(data['date'] as String).toLocal(),
        present: attMap[learnerId],
        progress: _parseProgress(progMap[learnerId]),
        note: notesMap[learnerId] ?? '',
      );
    }).toList();
  }
}

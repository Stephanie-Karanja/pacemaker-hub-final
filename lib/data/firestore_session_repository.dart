import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tarl_session.dart';
import 'session_repository.dart';

class FirestoreSessionRepository implements SessionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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
  Future<List<TarlSession>> getSessions(String userId) async {
    final snap = await _firestore.collection('users').doc(userId).collection('sessions').orderBy('number').get();
    if (snap.docs.isEmpty) return [];

    return snap.docs.map((doc) {
      final data = doc.data();
      final attRaw = Map<String, bool>.from((data['attendance'] as Map?) ?? {});
      final progRaw = Map<String, String>.from((data['progress'] as Map?) ?? {});
      final notesRaw = Map<String, String>.from((data['notes'] as Map?) ?? {});

      final progress = <String, Progress>{};
      progRaw.forEach((k, v) {
        final p = _parseProgress(v);
        if (p != null) progress[k] = p;
      });

      return TarlSession(
        number: (data['number'] ?? 1) as int,
        date: DateTime.parse(data['date'] as String).toLocal(),
        attendance: attRaw,
        progress: progress,
        notes: notesRaw,
      );
    }).toList();
  }

  @override
  Future<void> saveSessions(String userId, List<TarlSession> sessions) async {
    final col = _firestore.collection('users').doc(userId).collection('sessions');
    // Overwrite / save sessions
    for (final s in sessions) {
      final progMap = <String, String>{};
      s.progress.forEach((lId, p) {
        progMap[lId] = p.label;
      });

      await col.doc('session_${s.number}').set({
        'number': s.number,
        'date': s.date.toIso8601String(),
        'attendance': s.attendance,
        'progress': progMap,
        'notes': s.notes,
      });
    }
  }
}

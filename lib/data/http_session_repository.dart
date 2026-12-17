import '../models/tarl_session.dart';
import 'api_client.dart';
import 'session_repository.dart';

class HttpSessionRepository implements SessionRepository {
  final ApiClient _api = ApiClient();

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

  TarlSession _parseSession(Map<String, dynamic> data) {
    final attRaw = (data['attendance'] as Map<String, dynamic>?) ?? {};
    final progRaw = (data['progress'] as Map<String, dynamic>?) ?? {};
    final notesRaw = (data['notes'] as Map<String, dynamic>?) ?? {};

    final attendance = <String, bool>{};
    attRaw.forEach((key, value) {
      if (value is bool) attendance[key] = value;
    });

    final progress = <String, Progress>{};
    progRaw.forEach((key, value) {
      final p = _parseProgress(value as String?);
      if (p != null) progress[key] = p;
    });

    final notes = <String, String>{};
    notesRaw.forEach((key, value) {
      if (value is String) notes[key] = value;
    });

    return TarlSession(
      number: (data['number'] ?? 1) as int,
      date: DateTime.parse(data['date'] as String).toLocal(),
      attendance: attendance,
      progress: progress,
      notes: notes,
    );
  }

  @override
  Future<List<TarlSession>> getSessions(String userId) async {
    final data = await _api.get('/api/sessions/$userId') as List;
    return data.map((item) => _parseSession(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> saveSessions(String userId, List<TarlSession> sessions) async {
    final payload = sessions.map((s) {
      final progMap = <String, String>{};
      s.progress.forEach((lId, p) {
        progMap[lId] = p.label;
      });

      return {
        'number': s.number,
        'date': s.date.toIso8601String(),
        'attendance': s.attendance,
        'progress': progMap,
        'notes': s.notes,
      };
    }).toList();

    await _api.post('/api/sessions', {
      'userId': userId,
      'sessions': payload,
    });
  }
}

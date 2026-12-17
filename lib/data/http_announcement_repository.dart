import '../models/announcement.dart';
import 'announcement_repository.dart';
import 'api_client.dart';
import 'app_session.dart';

class HttpAnnouncementRepository implements AnnouncementRepository {
  final ApiClient _api = ApiClient();

  Audience _parseAudience(String str) {
    switch (str) {
      case 'Cohort 1':
        return Audience.cohort1;
      case 'Cohort 2':
        return Audience.cohort2;
      case 'Everyone':
      default:
        return Audience.everyone;
    }
  }

  Announcement _parseAnnouncement(Map<String, dynamic> data) {
    return Announcement(
      id: data['id'] as String,
      message: data['message'] as String,
      sentAt: DateTime.parse(data['sent_at'] as String).toLocal(),
      audience: _parseAudience(data['audience'] as String),
      isRead: (data['is_read'] ?? false) as bool,
      type: (data['type'] ?? 'coordinator') as String,
    );
  }

  @override
  Future<List<Announcement>> getAnnouncements(String userId) async {
    final data = await _api.get('/api/announcements?userId=$userId') as List;
    final list = data.map((item) => _parseAnnouncement(item as Map<String, dynamic>)).toList();
    list.sort((a, b) => b.sentAt.compareTo(a.sentAt));
    return list;
  }

  @override
  Future<void> markAllRead(String userId) async {
    await _api.post('/api/announcements/read-all', {'userId': userId});
  }

  @override
  Future<Announcement> createAnnouncement({
    required String message,
    required Audience audience,
    DateTime? sendAt,
    String type = 'coordinator',
  }) async {
    final senderId = appSession.current?.id ?? '';
    final data = await _api.post('/api/announcements', {
      'senderId': senderId,
      'message': message,
      'audience': audience.label,
      'type': type,
      'sendAt': sendAt?.toIso8601String(),
    }) as Map<String, dynamic>;

    return _parseAnnouncement(data);
  }

  @override
  Future<List<Announcement>> getAllAnnouncements() async {
    final data = await _api.get('/api/announcements') as List;
    final list = data.map((item) => _parseAnnouncement(item as Map<String, dynamic>)).toList();
    list.sort((a, b) => b.sentAt.compareTo(a.sentAt));
    return list;
  }
}

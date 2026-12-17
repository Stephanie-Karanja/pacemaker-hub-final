import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/announcement.dart';
import 'announcement_repository.dart';
import 'app_session.dart';

class FirestoreAnnouncementRepository implements AnnouncementRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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

  Announcement _parseDoc(DocumentSnapshot doc, String userId) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final readBy = List<String>.from((data['read_by'] as List?) ?? []);
    return Announcement(
      id: doc.id,
      message: (data['message'] ?? '') as String,
      sentAt: DateTime.parse((data['sent_at'] ?? DateTime.now().toIso8601String()) as String).toLocal(),
      audience: _parseAudience((data['audience'] ?? 'Everyone') as String),
      isRead: readBy.contains(userId),
    );
  }

  @override
  Future<List<Announcement>> getAnnouncements(String userId) async {
    final userDoc = await _firestore.collection('users').doc(userId).get();
    final userData = userDoc.data() ?? {};
    final role = userData['role'] as String? ?? 'volunteer';
    final cohort = userData['cohort'] as int?;

    final snap = await _firestore.collection('announcements').orderBy('sent_at', descending: true).get();
    final now = DateTime.now().toUtc();

    final list = <Announcement>[];
    for (final doc in snap.docs) {
      final data = doc.data();
      final status = data['status'] as String? ?? 'sent';
      final sentAtStr = data['sent_at'] as String?;
      final sentAt = sentAtStr != null ? DateTime.parse(sentAtStr).toUtc() : now;

      if (role == 'coordinator' || role == 'super_coordinator') {
        list.add(_parseDoc(doc, userId));
      } else {
        if (status == 'sent' && !sentAt.isAfter(now)) {
          final aud = _parseAudience((data['audience'] ?? 'Everyone') as String);
          if (cohort == null || aud.includes(cohort)) {
            list.add(_parseDoc(doc, userId));
          }
        }
      }
    }
    return list;
  }

  @override
  Future<void> markAllRead(String userId) async {
    final snap = await _firestore.collection('announcements').get();
    for (final doc in snap.docs) {
      final readBy = List<String>.from((doc.data()['read_by'] as List?) ?? []);
      if (!readBy.contains(userId)) {
        readBy.add(userId);
        await doc.reference.update({'read_by': readBy});
      }
    }
  }

  @override
  Future<Announcement> createAnnouncement({
    required String message,
    required Audience audience,
    DateTime? sendAt,
    String type = 'coordinator',
  }) async {
    final senderId = appSession.current?.id ?? 'admin';
    final now = DateTime.now().toUtc();
    final isScheduled = sendAt != null && sendAt.isAfter(now);

    final docRef = await _firestore.collection('announcements').add({
      'sender_id': senderId,
      'message': message,
      'type': type,
      'audience': audience.label,
      'status': isScheduled ? 'scheduled' : 'sent',
      'send_at': (sendAt ?? now).toIso8601String(),
      'sent_at': (sendAt ?? now).toIso8601String(),
      'created_at': now.toIso8601String(),
      'read_by': <String>[],
    });

    final doc = await docRef.get();
    return _parseDoc(doc, senderId);
  }

  @override
  Future<List<Announcement>> getAllAnnouncements() async {
    final snap = await _firestore.collection('announcements').orderBy('sent_at', descending: true).get();
    return snap.docs.map((doc) => _parseDoc(doc, '')).toList();
  }
}

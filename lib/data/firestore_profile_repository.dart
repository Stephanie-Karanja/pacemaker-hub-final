import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/profile_details.dart';
import 'profile_repository.dart';

class FirestoreProfileRepository implements ProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<ProfileDetails> getDetails(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists) return const ProfileDetails();
    final data = doc.data()!;
    final schoolName = data['schoolName'] as String? ?? data['school_name'] as String?;

    var boys = 0;
    var girls = 0;
    if (schoolName != null) {
      final sQuery = await _firestore.collection('schools').where('name', isEqualTo: schoolName).get();
      if (sQuery.docs.isNotEmpty) {
        boys = (sQuery.docs.first.data()['boys'] ?? 0) as int;
        girls = (sQuery.docs.first.data()['girls'] ?? 0) as int;
      }
    }

    return ProfileDetails(
      phone: (data['phone'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      classes: (data['classes'] ?? '') as String,
      subjects: (data['subjects'] ?? '') as String,
      boys: boys,
      girls: girls,
    );
  }

  @override
  Future<void> saveDetails(String userId, ProfileDetails details) async {
    await _firestore.collection('users').doc(userId).update({
      'phone': details.phone,
      'email': details.email,
      'classes': details.classes,
      'subjects': details.subjects,
    });

    final userDoc = await _firestore.collection('users').doc(userId).get();
    final schoolName = userDoc.data()?['schoolName'] as String? ?? userDoc.data()?['school_name'] as String?;

    if (schoolName != null) {
      final schoolQuery = await _firestore.collection('schools').where('name', isEqualTo: schoolName).get();
      for (final doc in schoolQuery.docs) {
        await doc.reference.update({
          'boys': details.boys,
          'girls': details.girls,
          'total_students': details.boys + details.girls,
        });
      }
    }
  }

  Future<void> saveProfileAndSchoolCounts({
    required String userId,
    required ProfileDetails details,
    int? boys,
    int? girls,
  }) async {
    await saveDetails(
      userId,
      ProfileDetails(
        phone: details.phone,
        email: details.email,
        classes: details.classes,
        subjects: details.subjects,
        boys: boys ?? details.boys,
        girls: girls ?? details.girls,
      ),
    );
  }
}

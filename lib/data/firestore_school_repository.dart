import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/school.dart';
import 'school_repository.dart';

class FirestoreSchoolRepository implements SchoolRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<School>> getSchools() async {
    final snap = await _firestore.collection('schools').get();
    if (snap.docs.isEmpty) {
      return const [
        School(id: 'st_pauls_gachororo', name: "St. Paul's Gachororo", location: 'Juja', totalStudents: 993, boys: 504, girls: 489),
        School(id: 'maua_primary', name: 'Maua Primary', location: 'Maua'),
        School(id: 'ku_primary', name: 'KU Primary', location: 'Kenyatta University'),
        School(id: 'kiwanja_primary', name: 'Kiwanja Primary', location: 'Kasarani'),
        School(id: 'mathare_primary', name: 'Mathare Primary', location: 'Mathare'),
        School(id: 'githurai_primary', name: 'Githurai Primary', location: 'Githurai'),
      ];
    }

    return snap.docs.map((doc) {
      final data = doc.data();
      return School(
        id: doc.id,
        name: (data['name'] ?? '') as String,
        location: data['location'] as String?,
        totalStudents: data['total_students'] as int?,
        boys: data['boys'] as int?,
        girls: data['girls'] as int?,
      );
    }).toList();
  }

  Future<School> addSchool({
    required String name,
    required String location,
    int boys = 0,
    int girls = 0,
  }) async {
    final slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_').replaceAll(RegExp(r'_+'), '_');
    final docRef = _firestore.collection('schools').doc(slug);
    await docRef.set({
      'name': name,
      'location': location,
      'total_students': boys + girls,
      'boys': boys,
      'girls': girls,
    });
    return School(
      id: slug,
      name: name,
      location: location,
      totalStudents: boys + girls,
      boys: boys,
      girls: girls,
    );
  }

  Future<School> updateSchoolCounts(String schoolId, int boys, int girls) async {
    final ref = _firestore.collection('schools').doc(schoolId);
    await ref.update({
      'boys': boys,
      'girls': girls,
      'total_students': boys + girls,
    });
    final doc = await ref.get();
    final data = doc.data()!;
    return School(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      location: data['location'] as String?,
      totalStudents: data['total_students'] as int?,
      boys: data['boys'] as int?,
      girls: data['girls'] as int?,
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

// helper to format clean slug IDs
String _cleanId(String prefix, String text) {
  final clean = text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_').replaceAll(RegExp(r'_+'), '_');
  return '${prefix}_$clean';
}

// auto-seed test accounts and schools into cloud firestore on startup
Future<void> seedFirestoreIfNeeded() async {
  final firestore = FirebaseFirestore.instance;
  final auth = fb.FirebaseAuth.instance;

  final accounts = [
    {
      'id': 'super_coordinator_admin',
      'email': 'admin@pacemaker.org',
      'password': 'super123',
      'name': 'admin',
      'role': 'super_coordinator',
      'mustChangePassword': false,
    },
    {
      'id': 'coordinator_judy',
      'email': 'judy@pacemaker.org',
      'password': 'coordinator123',
      'name': 'judy',
      'role': 'coordinator',
      'mustChangePassword': false,
    },
    {
      'id': 'volunteer_gift_lovet',
      'email': 'gift@pacemaker.org',
      'password': 'volunteer123',
      'name': 'gift lovet',
      'role': 'volunteer',
      'schoolName': "st. paul's gachororo",
      'cohort': 2,
      'mustChangePassword': false,
    },
  ];

  for (final acc in accounts) {
    final email = acc['email'] as String;
    final password = acc['password'] as String;
    final docId = acc['id'] as String;

    try {
      fb.UserCredential cred;
      try {
        cred = await auth.createUserWithEmailAndPassword(email: email, password: password);
      } catch (_) {
        cred = await auth.signInWithEmailAndPassword(email: email, password: password);
      }
      final authUid = cred.user!.uid;

      // save user record in firestore with clean document id
      await firestore.collection('users').doc(docId).set({
        ...acc,
        'auth_uid': authUid,
      }, SetOptions(merge: true));
    } catch (e) {
      print('seeding error for $email: $e');
    }
  }

  // seed default schools with slug document ids
  try {
    const schools = [
      {'slug': 'st_pauls_gachororo', 'name': "St. Paul's Gachororo", 'location': 'Juja', 'total_students': 993, 'boys': 504, 'girls': 489},
      {'slug': 'maua_primary', 'name': 'Maua Primary', 'location': 'Maua', 'total_students': 0, 'boys': 0, 'girls': 0},
      {'slug': 'ku_primary', 'name': 'KU Primary', 'location': 'Kenyatta University', 'total_students': 0, 'boys': 0, 'girls': 0},
      {'slug': 'kiwanja_primary', 'name': 'Kiwanja Primary', 'location': 'Kasarani', 'total_students': 0, 'boys': 0, 'girls': 0},
      {'slug': 'mathare_primary', 'name': 'Mathare Primary', 'location': 'Mathare', 'total_students': 0, 'boys': 0, 'girls': 0},
      {'slug': 'githurai_primary', 'name': 'Githurai Primary', 'location': 'Githurai', 'total_students': 0, 'boys': 0, 'girls': 0},
    ];
    for (final s in schools) {
      final slug = s['slug'] as String;
      await firestore.collection('schools').doc(slug).set(s, SetOptions(merge: true));
    }
  } catch (e) {
    print('school seeding error: $e');
  }
}

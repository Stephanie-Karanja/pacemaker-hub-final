import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../models/app_user.dart';
import 'coordinator_repository.dart';

class FirestoreCoordinatorRepository implements CoordinatorRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserRole _parseRole(String str) {
    switch (str.toLowerCase()) {
      case 'coordinator':
        return UserRole.coordinator;
      case 'super_coordinator':
      case 'supercoordinator':
        return UserRole.superCoordinator;
      case 'volunteer':
      default:
        return UserRole.volunteer;
    }
  }

  @override
  Future<List<AppUser>> getCoordinators() async {
    final snap = await _firestore.collection('users').where('role', isEqualTo: 'coordinator').get();
    return snap.docs.map((doc) {
      final data = doc.data();
      return AppUser(
        id: doc.id,
        name: (data['name'] ?? '') as String,
        email: (data['email'] ?? '') as String,
        role: _parseRole((data['role'] ?? 'coordinator') as String),
        mustChangePassword: (data['mustChangePassword'] ?? data['must_change_password'] ?? false) as bool,
      );
    }).toList();
  }

  @override
  Future<AppUser> createCoordinator(NewCoordinator c) async {
    fb.UserCredential cred;
    try {
      cred = await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: c.email.trim(),
        password: c.temporaryPassword,
      );
    } catch (_) {
      cred = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
        email: c.email.trim(),
        password: c.temporaryPassword,
      );
    }
    final authUid = cred.user!.uid;
    final cleanName = c.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_').replaceAll(RegExp(r'_+'), '_');
    final docId = 'coordinator_$cleanName';

    final docData = {
      'id': docId,
      'auth_uid': authUid,
      'name': c.name,
      'email': c.email.trim(),
      'phone': c.phone,
      'role': 'coordinator',
      'mustChangePassword': true,
      'must_change_password': true,
      'is_active': true,
    };

    await _firestore.collection('users').doc(docId).set(docData);

    return AppUser(
      id: docId,
      name: c.name,
      email: c.email.trim(),
      role: UserRole.coordinator,
      mustChangePassword: true,
    );
  }
}

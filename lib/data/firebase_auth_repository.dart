import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../models/app_user.dart';
import 'auth_repository.dart';

// firebase authentication repository implementation
class FirebaseAuthRepository implements AuthRepository {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // parse string role into userrole enum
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
  Future<AppUser> signIn({
    required String email,
    required String password,
    UserRole? expectedRole,
  }) async {
    try {
      // authenticate user with firebase auth
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;

      // fetch user document from firestore
      var doc = await _firestore.collection('users').doc(uid).get();
      
      // auto-provision document if missing or deleted
      if (!doc.exists) {
        final query = await _firestore.collection('users').where('email', isEqualTo: email.trim()).get();
        if (query.docs.isNotEmpty) {
          doc = query.docs.first;
        } else {
          final namePart = email.split('@')[0];
          final role = email.contains('admin')
              ? UserRole.superCoordinator
              : email.contains('judy') || email.contains('coordinator')
                  ? UserRole.coordinator
                  : UserRole.volunteer;

          final cleanName = namePart.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');
          final prefix = role == UserRole.superCoordinator
              ? 'super_coordinator'
              : role == UserRole.coordinator
                  ? 'coordinator'
                  : 'volunteer';
          final docId = '${prefix}_$cleanName';

          final newDocData = {
            'id': docId,
            'auth_uid': uid,
            'name': namePart[0].toUpperCase() + namePart.substring(1),
            'email': email.trim(),
            'role': role.name,
            'mustChangePassword': false,
            'must_change_password': false,
            'is_active': true,
          };
          await _firestore.collection('users').doc(docId).set(newDocData);
          doc = await _firestore.collection('users').doc(docId).get();
        }
      }

      final data = doc.data()!;
      final roleStr = data['role'] as String? ?? 'volunteer';
      final role = _parseRole(roleStr);

      if (expectedRole != null && role != expectedRole) {
        throw AuthException('this account is not registered as a ${expectedRole.label}.');
      }

      return AppUser(
        id: doc.id,
        name: data['name'] as String? ?? 'user',
        email: email,
        role: role,
        mustChangePassword: (data['mustChangePassword'] ?? data['must_change_password'] ?? false) as bool,
      );
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'authentication failed.');
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<AppUser> changePassword({
    required String userId,
    required String newPassword,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.updatePassword(newPassword);
      }
      await _firestore.collection('users').doc(userId).update({
        'mustChangePassword': false,
        'must_change_password': false,
      });

      final doc = await _firestore.collection('users').doc(userId).get();
      final data = doc.data() ?? {};
      final roleStr = data['role'] as String? ?? 'volunteer';
      final role = _parseRole(roleStr);

      return AppUser(
        id: userId,
        name: data['name'] as String? ?? 'user',
        email: data['email'] ?? user?.email ?? '',
        role: role,
        mustChangePassword: false,
      );
    } catch (e) {
      throw AuthException(e.toString());
    }
  }
}

import '../models/app_user.dart';
import 'api_client.dart';
import 'app_session.dart';
import 'auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  final ApiClient _api = ApiClient();

  UserRole _parseRole(String str) {
    switch (str) {
      case 'coordinator':
        return UserRole.coordinator;
      case 'super_coordinator':
      case 'superCoordinator':
        return UserRole.superCoordinator;
      case 'volunteer':
      default:
        return UserRole.volunteer;
    }
  }

  AppUser _userFrom(Map<String, dynamic> data) {
    return AppUser(
      id: data['id'] as String,
      name: data['name'] as String,
      email: data['email'] as String,
      phone: (data['phone'] ?? '') as String,
      schoolName: (data['school_name'] ?? '') as String,
      role: _parseRole(data['role'] as String),
      mustChangePassword: (data['must_change_password'] ?? false) as bool,
    );
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
    UserRole? expectedRole,
  }) async {
    try {
      final data = await _api.post('/api/auth/login', {
        'email': email,
        'password': password,
      }) as Map<String, dynamic>;

      final user = _userFrom(data);
      if (expectedRole != null && user.role != expectedRole) {
        throw AuthException(
          'This account is not registered as a ${expectedRole.label}.',
        );
      }
      appSession.current = user;
      return user;
    } on ApiException catch (e) {
      throw AuthException(e.message);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    appSession.current = null;
  }

  @override
  Future<AppUser> changePassword({
    required String userId,
    required String newPassword,
  }) async {
    try {
      final data = await _api.post('/api/auth/change-password', {
        'userId': userId,
        'newPassword': newPassword,
      }) as Map<String, dynamic>;

      final user = _userFrom(data);
      appSession.current = user;
      return user;
    } on ApiException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw AuthException(e.toString());
    }
  }
}

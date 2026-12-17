import '../models/app_user.dart';
import 'api_client.dart';
import 'auth_repository.dart';
import 'coordinator_repository.dart';

class HttpCoordinatorRepository implements CoordinatorRepository {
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

  AppUser _parseUser(Map<String, dynamic> data) {
    return AppUser(
      id: data['id'] as String,
      name: data['name'] as String,
      email: data['email'] as String,
      phone: (data['phone'] ?? '') as String,
      role: _parseRole(data['role'] as String),
      mustChangePassword: (data['must_change_password'] ?? false) as bool,
    );
  }

  @override
  Future<List<AppUser>> getCoordinators() async {
    final data = await _api.get('/api/coordinators') as List;
    return data.map((item) => _parseUser(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<AppUser> createCoordinator(NewCoordinator c) async {
    try {
      final data = await _api.post('/api/coordinators', {
        'name': c.name,
        'email': c.email,
        'phone': c.phone,
        'temporary_password': c.temporaryPassword,
      }) as Map<String, dynamic>;

      return _parseUser(data);
    } on ApiException catch (e) {
      throw AuthException(e.message);
    }
  }
}

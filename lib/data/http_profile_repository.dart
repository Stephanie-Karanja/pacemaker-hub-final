import '../models/profile_details.dart';
import 'api_client.dart';
import 'profile_repository.dart';

class HttpProfileRepository implements ProfileRepository {
  final ApiClient _api = ApiClient();

  @override
  Future<ProfileDetails> getDetails(String userId) async {
    final data = await _api.get('/api/profile/$userId') as Map<String, dynamic>;
    return ProfileDetails(
      phone: (data['phone'] ?? '') as String,
      classes: (data['classes'] ?? '') as String,
      subjects: (data['subjects'] ?? '') as String,
    );
  }

  @override
  Future<void> saveDetails(String userId, ProfileDetails details) async {
    await _api.put('/api/profile/$userId', {
      'phone': details.phone,
      'classes': details.classes,
      'subjects': details.subjects,
    });
  }

  Future<void> saveProfileAndSchoolCounts({
    required String userId,
    required ProfileDetails details,
    int? boys,
    int? girls,
  }) async {
    await _api.put('/api/profile/$userId', {
      'phone': details.phone,
      'classes': details.classes,
      'subjects': details.subjects,
      if (boys != null) 'boys': boys,
      if (girls != null) 'girls': girls,
    });
  }
}

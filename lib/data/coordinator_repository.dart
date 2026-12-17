import '../models/app_user.dart';

class NewCoordinator {
  const NewCoordinator({
    required this.name,
    required this.email,
    required this.phone,
    required this.temporaryPassword,
  });

  final String name;
  final String email;
  final String phone;
  final String temporaryPassword;
}

abstract class CoordinatorRepository {
  Future<List<AppUser>> getCoordinators();
  Future<AppUser> createCoordinator(NewCoordinator coordinator);
}

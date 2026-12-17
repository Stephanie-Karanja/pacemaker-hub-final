import 'package:flutter/material.dart';

import '../models/app_user.dart';
import 'coordinator/coordinator_dashboard_screen.dart';
import 'super_coordinator/super_coordinator_dashboard_screen.dart';
import 'volunteer/volunteer_shell.dart';

/// The right home screen for a user's role.
Widget homeFor(AppUser user) => switch (user.role) {
  UserRole.volunteer => VolunteerShell(user: user),
  UserRole.coordinator => CoordinatorDashboardScreen(user: user),
  UserRole.superCoordinator => SuperCoordinatorDashboardScreen(user: user),
};

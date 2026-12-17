import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/app_user.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fade_route.dart';
import '../../widgets/red_action_button.dart';
import '../login_screen.dart';
import 'app_notice_screen.dart';
import 'manage_schools_screen.dart';
import 'manage_volunteers_screen.dart';
import 'new_coordinator_screen.dart';

class SuperCoordinatorDashboardScreen extends StatelessWidget {
  const SuperCoordinatorDashboardScreen({super.key, required this.user});

  final AppUser user;

  Future<void> _logout(BuildContext context) async {
    await authRepository.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      fadeRoute(const LoginScreen()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HELLO ${user.name.toUpperCase()},',
                        style: text.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Super Coordinator Dashboard',
                        style: text.bodyMedium?.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.field,
                    foregroundColor: AppColors.ink,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () => _logout(context),
                  child: const Text('LOG OUT'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            RedActionButton(
              label: 'Manage Coordinators',
              icon: Icons.person_add_rounded,
              onTap: () => Navigator.of(context).push(
                fadeRoute(const NewCoordinatorScreen()),
              ),
            ),
            const SizedBox(height: 20),
            RedActionButton(
              label: 'Manage Volunteers',
              icon: Icons.manage_accounts_rounded,
              onTap: () => Navigator.of(context).push(
                fadeRoute(const ManageVolunteersScreen()),
              ),
            ),
            const SizedBox(height: 20),
            RedActionButton(
              label: 'Manage Schools',
              icon: Icons.domain_rounded,
              onTap: () => Navigator.of(context).push(
                fadeRoute(const ManageSchoolsScreen()),
              ),
            ),
            const SizedBox(height: 20),
            RedActionButton(
              label: 'Send App Notice',
              icon: Icons.campaign_rounded,
              onTap: () => Navigator.of(context).push(
                fadeRoute(const AppNoticeScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

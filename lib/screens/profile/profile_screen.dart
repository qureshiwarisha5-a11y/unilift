import 'package:unilift/models/booking.dart'
    show currentUserDepartment, currentUserName, currentUserSemester;
import 'package:unilift/repositories/session.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/screens/application/my_applications_screen.dart';
import 'package:unilift/screens/application/tutor_application_screen.dart';
import 'package:unilift/screens/auth/login_screen.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/danger_button.dart';
import 'package:unilift/widgets/primary_button.dart';
import 'package:unilift/models/tutor_application.dart';
import 'package:unilift/screens/admin/admin_dashboard_screen.dart';
import 'package:unilift/screens/tutor/edit_tutor_profile_screen.dart';
import 'package:unilift/widgets/secondary_button.dart';

class ProfileScreen extends StatelessWidget {
  final bool isAdmin;

  const ProfileScreen({super.key, this.isAdmin = false});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: profileChanged,
      builder: (context, _, _) => _content(context),
    );
  }

  Widget _content(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: AppColors.primary),
                child: const CircleAvatar(
                  radius: 48,
                  backgroundColor: Color(0xFFE6F6F9),
                  child:
                      Icon(Icons.person, size: 48, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 12),
              Text(currentUserName,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Sem $currentUserSemester · $currentUserDepartment',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 32),
              ValueListenableBuilder<int>(
                valueListenable: applicationsChanged,
                builder: (context, _, _) {
                  final isTutor = approvedSubjects().isNotEmpty;
                  return Column(
                    children: [
                      if (isTutor) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accepted,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Tutor',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SecondaryButton(
                          label: 'Edit tutor profile',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EditTutorProfileScreen(),
                            ),
                          ),
                        ),
                      ] else ...[
                        PrimaryButton(
                          label: 'Become a Tutor',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TutorApplicationScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Apply to teach a subject you scored an A in.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                title: const Text('My Applications',
                    style: TextStyle(fontSize: 14)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MyApplicationsScreen(),
                    ),
                  );
                },
              ),
              if (isAdmin || currentUserIsAdmin) ...[
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Admin Dashboard',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminDashboardScreen(),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              DangerButton(
                label: 'Log out',
                onPressed: () async {
                  Session.stop();
                  if (Firebase.apps.isNotEmpty) {
                    await FirebaseAuth.instance.signOut();
                  }
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
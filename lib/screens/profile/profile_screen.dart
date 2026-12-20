import 'package:material_ui/material_ui.dart';
import 'package:unilift/screens/application/my_applications_screen.dart';
import 'package:unilift/screens/application/tutor_application_screen.dart';
import 'package:unilift/screens/auth/login_screen.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/danger_button.dart';
import 'package:unilift/widgets/primary_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              const Text('Ali khan',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Sem 4 · CS',
                  style: TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Become a Tutor',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TutorApplicationScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              const Text('Apply to teach a subject you scored an A in.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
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
              const SizedBox(height: 24),
              DangerButton(
                label: 'Log out',
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
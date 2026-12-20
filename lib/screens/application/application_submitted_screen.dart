// lib/screens/application/application_submitted_screen.dart  (NAYI file)
import 'package:material_ui/material_ui.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/primary_button.dart';
import 'package:unilift/widgets/status_badge.dart';

class ApplicationSubmittedScreen extends StatelessWidget {
  const ApplicationSubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.access_time_filled,
                  size: 88, color: AppColors.pending),
              const SizedBox(height: 16),
              const Text('Application sent',
                  style:
                      TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              const StatusBadge(status: BadgeStatus.pending),
              const SizedBox(height: 16),
              const Text(
                "An admin will review your result. You'll see the status in My Applications.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Back to Profile',
                // Stack: MainShell (Profile tab) > Submitted, is liye ek pop kaafi hai.
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
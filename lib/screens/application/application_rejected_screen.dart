// lib/screens/application/application_rejected_screen.dart  (NAYI file)
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/tutor_application.dart';
import 'package:unilift/screens/application/tutor_application_screen.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/primary_button.dart';
import 'package:unilift/widgets/secondary_button.dart';

class ApplicationRejectedScreen extends StatelessWidget {
  final TutorApplication application;
  const ApplicationRejectedScreen({super.key, required this.application});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cancel, size: 88, color: AppColors.declined),
              const SizedBox(height: 16),
              const Text('Application not approved',
                  style:
                      TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              const Text('Grade A is required for this subject.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              if (application.reviewerNote.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Reviewer note: ${application.reviewerNote}',
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 14, color: AppColors.declined),
                ),
              ],
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Back to My Applications',
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: 'Apply for another subject',
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const TutorApplicationScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
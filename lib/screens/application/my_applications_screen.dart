// lib/screens/application/my_applications_screen.dart  (NAYI file)
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/booking.dart' show currentUserId;
import 'package:unilift/screens/tutor/edit_tutor_profile_screen.dart';
import 'package:unilift/models/tutor_application.dart';
import 'package:unilift/screens/application/application_rejected_screen.dart';
import 'package:unilift/screens/application/tutor_application_screen.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/empty_state.dart';
import 'package:unilift/widgets/primary_button.dart';
import 'package:unilift/widgets/status_badge.dart';
import 'package:unilift/widgets/secondary_button.dart';

class MyApplicationsScreen extends StatelessWidget {
  const MyApplicationsScreen({super.key});

  BadgeStatus _badge(ApplicationStatus s) {
    switch (s) {
      case ApplicationStatus.pending:
        return BadgeStatus.pending;
      case ApplicationStatus.approved:
        return BadgeStatus.approved;
      case ApplicationStatus.rejected:
        return BadgeStatus.rejected;
    }
  }

  Widget _card(BuildContext context, TutorApplication a) {
    final card = Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  a.subject,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusBadge(status: _badge(a.status)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Semester ${a.semester} · Grade ${a.grade}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (a.status == ApplicationStatus.rejected &&
              a.reviewerNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              a.reviewerNote,
              style: const TextStyle(fontSize: 14, color: AppColors.declined),
            ),
          ],
          if (a.status == ApplicationStatus.approved) ...[
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Add to my tutor profile',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EditTutorProfileScreen(),
                ),
              ),
            ),
          ],
          // Pending: koi action nahi
        ],
      ),
    );

    // Rejected card par tap karne se "Application not approved" screen khulti hai
    if (a.status == ApplicationStatus.rejected) {
      return InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ApplicationRejectedScreen(application: a),
          ),
        ),
        child: card,
      );
    }
    return card;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF111111),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Applications',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ValueListenableBuilder<int>(
                  valueListenable: applicationsChanged,
                  builder: (context, _, _) {
                    final mine = dummyApplications
                        .where((a) => a.userId == currentUserId)
                        .toList();
                    if (mine.isEmpty) {
                      return const EmptyState(
                        icon: Icons.description_outlined,
                        title: 'No applications yet',
                        message: 'Apply to teach a subject you scored an A in.',
                      );
                    }
                    return ListView.builder(
                      itemCount: mine.length,
                      itemBuilder: (_, i) => _card(context, mine[i]),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: 'Apply for another subject',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TutorApplicationScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

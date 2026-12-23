import 'package:unilift/repositories/session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/tutor_application.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/theme/app_theme.dart';
import 'package:unilift/widgets/app_text_field.dart';
import 'package:unilift/widgets/danger_button.dart';
import 'package:unilift/widgets/empty_state.dart';
import 'package:unilift/widgets/primary_button.dart';
import 'package:unilift/widgets/proof_thumbnail.dart';
import 'package:unilift/widgets/secondary_button.dart';
import 'package:unilift/widgets/status_badge.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('Applications', style: AppTextStyles.screenTitle),
              ),
              const SizedBox(height: 8),
              const TabBar(
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                tabs: [
                  Tab(text: 'Pending'),
                  Tab(text: 'Approved'),
                  Tab(text: 'Rejected'),
                ],
              ),
              Expanded(
                child: ValueListenableBuilder<int>(
                  valueListenable: applicationsChanged,
                  builder: (context, _, _) => TabBarView(
                    children: [
                      _list(ApplicationStatus.pending, 'pending'),
                      _list(ApplicationStatus.approved, 'approved'),
                      _list(ApplicationStatus.rejected, 'rejected'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(ApplicationStatus status, String name) {
    final items = dummyApplications.where((a) => a.status == status).toList();
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.description_outlined,
        title: 'No $name applications',
        message: 'Applications will appear here.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      itemBuilder: (context, i) => _card(context, items[i]),
    );
  }

  Widget _card(BuildContext context, TutorApplication a) {
    final proof = a.proofBytes;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: Text(a.studentName, style: AppTextStyles.cardName)),
              StatusBadge(
                status: switch (a.status) {
                  ApplicationStatus.pending => BadgeStatus.pending,
                  ApplicationStatus.approved => BadgeStatus.approved,
                  ApplicationStatus.rejected => BadgeStatus.rejected,
                },
              ),
            ],
          ),
          Text('${a.department} · Sem ${a.studentSemester}',
              style: AppTextStyles.secondary),
          const SizedBox(height: 8),
          Text('${a.subject} · Claimed grade ${a.grade}',
              style: AppTextStyles.body),
          const SizedBox(height: 8),
          ProofThumbnail(bytes: proof, width: 72, height: 72),
          if (a.status == ApplicationStatus.rejected &&
              a.reviewerNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(a.reviewerNote,
                style:
                    AppTextStyles.body.copyWith(color: AppColors.declined)),
          ],
          if (a.status == ApplicationStatus.pending) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accepted,
                  elevation: 0,
                  shape: const StadiumBorder(),
                ),
                onPressed: () => guard(context,
                    () => setApplicationStatus(a, ApplicationStatus.approved)),
                child: Text('Approve', style: AppTextStyles.button),
              ),
            ),
            const SizedBox(height: 8),
            DangerButton(
              label: 'Reject',
              onPressed: () async {
                final reason = await showDialog<String>(
                  context: context,
                  builder: (_) => const _RejectDialog(),
                );
                if (reason != null && context.mounted) {
                  await guard(
                      context,
                      () => setApplicationStatus(a, ApplicationStatus.rejected,
                          note: reason));
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Reject application', style: AppTextStyles.cardName),
            const SizedBox(height: 16),
            AppTextField(
                label: 'Reason', hint: 'Why is it rejected?', controller: _reason),
            const SizedBox(height: 16),
            SecondaryButton(
                label: 'Cancel', onPressed: () => Navigator.pop(context)),
            const SizedBox(height: 8),
            PrimaryButton(
              label: 'Reject',
              onPressed: () => Navigator.pop(context, _reason.text.trim()),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:unilift/theme/app_colors.dart';

enum BadgeStatus { pending, accepted, declined, completed, approved, rejected }

class StatusBadge extends StatelessWidget {
  final BadgeStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late final Color color;
    late final String text;
    switch (status) {
      case BadgeStatus.pending:
        color = AppColors.pending;
        text = 'Pending';
        break;
      case BadgeStatus.accepted:
        color = AppColors.accepted;
        text = 'Accepted';
        break;
      case BadgeStatus.declined:
        color = AppColors.declined;
        text = 'Declined';
        break;
      case BadgeStatus.completed:
        color = AppColors.accepted;
        text = 'Completed';
        break;
      case BadgeStatus.approved:
        color = AppColors.accepted;
        text = 'Approved';
        break;
      case BadgeStatus.rejected:
        color = AppColors.declined;
        text = 'Rejected';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

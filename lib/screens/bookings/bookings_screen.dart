// lib/screens/bookings/bookings_screen.dart  (NAYI file)
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/booking.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/danger_button.dart';
import 'package:unilift/widgets/empty_state.dart';
import 'package:unilift/widgets/primary_button.dart';
import 'package:unilift/widgets/secondary_button.dart';
import 'package:unilift/widgets/status_badge.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  bool _asTutor = false; // false = As Student, true = As Tutor

  BadgeStatus _badge(BookingStatus s) {
    switch (s) {
      case BookingStatus.pending:
        return BadgeStatus.pending;
      case BookingStatus.accepted:
        return BadgeStatus.accepted;
      case BookingStatus.declined:
        return BadgeStatus.declined;
    }
  }

  String _fmt(BuildContext context, DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final t = TimeOfDay.fromDateTime(d).format(context);
    return '${d.day} ${months[d.month - 1]} ${d.year}, $t';
  }

  // Screen 9: Calendar reminder confirmation dialog
  // (Kotlin platform channel baad mein yahin se call hoga)
  void _addToCalendar() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle,
                  color: AppColors.accepted, size: 56),
              const SizedBox(height: 12),
              const Text('Reminder added',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('This session is now in your calendar.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'OK',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segment(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
                color: selected ? AppColors.primary : const Color(0xFFD5DBE3)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: selected ? Colors.white : const Color(0xFF111111),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(Booking b) {
    final otherName = _asTutor ? b.studentName : b.tutorName;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(otherName,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              StatusBadge(status: _badge(b.status)),
            ],
          ),
          const SizedBox(height: 4),
          Text(b.subject,
              style: const TextStyle(fontSize: 14, color: AppColors.primary)),
          const SizedBox(height: 4),
          Text(_fmt(context, b.dateTime),
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
          if (_asTutor && b.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Note: ${b.note}', style: const TextStyle(fontSize: 14)),
          ],
          // Actions
          if (_asTutor && b.status == BookingStatus.pending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Accept',
                    onPressed: () =>
                        setBookingStatus(b, BookingStatus.accepted),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DangerButton(
                    label: 'Decline',
                    onPressed: () =>
                        setBookingStatus(b, BookingStatus.declined),
                  ),
                ),
              ],
            ),
          ],
          if (b.status == BookingStatus.accepted) ...[
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Add to calendar',
              onPressed: _addToCalendar,
            ),
          ],
          // Declined: koi action nahi
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text('Bookings',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Row(
                children: [
                  _segment('As Student', !_asTutor,
                      () => setState(() => _asTutor = false)),
                  const SizedBox(width: 12),
                  _segment('As Tutor', _asTutor,
                      () => setState(() => _asTutor = true)),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ValueListenableBuilder<int>(
                  valueListenable: bookingsChanged,
                  builder: (context, _, _) {
                    final list = dummyBookings
                        .where((b) => _asTutor
                            ? b.tutorName == currentUserName
                            : b.studentName == currentUserName)
                        .toList();
                    if (list.isEmpty) {
                      return const EmptyState(
                        icon: Icons.calendar_today_outlined,
                        title: 'No bookings yet',
                        message: 'Your sessions will show up here.',
                      );
                    }
                    return ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) => _card(list[i]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
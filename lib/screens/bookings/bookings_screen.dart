import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:unilift/repositories/session.dart';
// lib/screens/bookings/bookings_screen.dart  (NAYI file)
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:unilift/models/booking.dart';
import 'package:unilift/models/review.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/app_text_field.dart';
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
      case BookingStatus.completed:
        return BadgeStatus.completed;
    }
  }

  String _fmt(BuildContext context, DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final t = TimeOfDay.fromDateTime(d).format(context);
    return '${d.day} ${months[d.month - 1]} ${d.year}, $t';
  }

  static const _calendar = MethodChannel('unilift/calendar');

  // Kotlin (MainActivity) phone ka calendar event form kholta hai
  Future<void> _addToCalendar(Booking b) async {
    final other = _asTutor ? b.studentName : b.tutorName;
    try {
      await _calendar.invokeMethod<void>('addEvent', {
        'title': 'UniLift: ${b.subject} with $other',
        'description': '${b.note}\n${b.meetLink}'.trim(),
        'start': b.dateTime.millisecondsSinceEpoch,
        'end': b.dateTime.add(const Duration(hours: 1)).millisecondsSinceEpoch,
      });
    } catch (_) {
      // Web par ya calendar app na hone par
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Calendar is not available on this device'),
        ),
      );
      return;
    }
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                color: AppColors.accepted,
                size: 56,
              ),
              const SizedBox(height: 12),
              const Text(
                'Calendar opened',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap Save in your calendar to keep this session.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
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

  Future<void> _editLink(Booking b) async {
    final link = await showDialog<String>(
      context: context,
      builder: (_) => _LinkDialog(initial: b.meetLink),
    );
    if (link == null || !mounted) return;
    await guard(context, () => setMeetLink(b, link));
  }

  Future<void> _joinCall(String link) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the meeting link')),
      );
    }
  }

  Future<void> _submitReview(Booking b) async {
    final input = await showDialog<_ReviewInput>(
      context: context,
      builder: (_) => const _ReviewDialog(),
    );
    if (input == null || !mounted) return;
    await guard(
      context,
      () => submitReview(
        bookingId: b.id,
        tutorId: b.tutorId,
        studentId: b.studentId,
        studentName: b.studentName,
        rating: input.rating,
        comment: input.comment,
      ),
    );
  }

  Widget _reviewAction(Booking b) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('reviews')
          .doc(b.id)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text(
            'Could not load review',
            style: TextStyle(fontSize: 12, color: AppColors.declined),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.exists) {
          return const Text(
            'Reviewed',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.accepted,
            ),
          );
        }
        return SecondaryButton(
          label: 'Rate tutor',
          onPressed: () => _submitReview(b),
        );
      },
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
              color: selected ? AppColors.primary : const Color(0xFFD5DBE3),
            ),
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
                  otherName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusBadge(status: _badge(b.status)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            b.subject,
            style: const TextStyle(fontSize: 14, color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(
            _fmt(context, b.dateTime),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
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
                    onPressed: () => guard(
                      context,
                      () => setBookingStatus(b, BookingStatus.accepted),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DangerButton(
                    label: 'Decline',
                    onPressed: () => guard(
                      context,
                      () => setBookingStatus(b, BookingStatus.declined),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (b.status == BookingStatus.accepted) ...[
            const SizedBox(height: 12),
            if (b.meetLink.isNotEmpty) ...[
              PrimaryButton(
                label: 'Join video call',
                onPressed: () => _joinCall(b.meetLink),
              ),
              const SizedBox(height: 8),
            ] else if (!_asTutor) ...[
              const Text(
                'Your tutor has not added a meeting link yet.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
            ],
            if (_asTutor) ...[
              PrimaryButton(
                label: 'Mark as completed',
                onPressed: () => guard(
                  context,
                  () => setBookingStatus(b, BookingStatus.completed),
                ),
              ),
              const SizedBox(height: 8),
              SecondaryButton(
                label: b.meetLink.isEmpty
                    ? 'Add meeting link'
                    : 'Change meeting link',
                onPressed: () => _editLink(b),
              ),
              const SizedBox(height: 8),
            ],
            SecondaryButton(
              label: 'Add to calendar',
              onPressed: () => _addToCalendar(b),
            ),
          ],
          if (!_asTutor && b.status == BookingStatus.completed) ...[
            const SizedBox(height: 12),
            _reviewAction(b),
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
              const Text(
                'Bookings',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _segment(
                    'As Student',
                    !_asTutor,
                    () => setState(() => _asTutor = false),
                  ),
                  const SizedBox(width: 12),
                  _segment(
                    'As Tutor',
                    _asTutor,
                    () => setState(() => _asTutor = true),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('bookings')
                      .where(
                        _asTutor ? 'tutorId' : 'studentId',
                        isEqualTo: currentUserId,
                      )
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const EmptyState(
                        icon: Icons.error_outline,
                        title: 'Could not load bookings',
                        message: 'Please try again.',
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final list =
                        snapshot.data!.docs
                            .map((doc) => Booking.fromMap(doc.id, doc.data()))
                            .toList()
                          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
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

class _ReviewInput {
  final int rating;
  final String comment;

  const _ReviewInput(this.rating, this.comment);
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog();

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  int _rating = 0;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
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
            const Text(
              'Rate tutor',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (index) => IconButton(
                  onPressed: () => setState(() => _rating = index + 1),
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: AppColors.pending,
                    size: 34,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Comment (optional)',
              hint: 'Short comment',
              controller: _comment,
            ),
            const SizedBox(height: 16),
            SecondaryButton(
              label: 'Cancel',
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              label: 'Submit',
              onPressed: _rating == 0
                  ? null
                  : () => Navigator.pop(
                      context,
                      _ReviewInput(_rating, _comment.text.trim()),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkDialog extends StatefulWidget {
  final String initial;
  const _LinkDialog({required this.initial});

  @override
  State<_LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends State<_LinkDialog> {
  late final _link = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  void _save() {
    final link = _link.text.trim();
    if (!link.startsWith('https://meet.google.com/')) {
      setState(() => _error = 'Enter a Google Meet link');
      return;
    }
    Navigator.pop(context, link);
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
            const Text(
              'Meeting link',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Google Meet link',
              hint: 'meet.google.com/abc-defg-hij',
              controller: _link,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(fontSize: 12, color: AppColors.declined),
              ),
            ],
            const SizedBox(height: 16),
            SecondaryButton(
              label: 'Cancel',
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
            PrimaryButton(label: 'Save', onPressed: _save),
          ],
        ),
      ),
    );
  }
}

import 'package:unilift/repositories/session.dart';
// lib/screens/booking/request_booking_screen.dart
import 'package:unilift/utils/nav_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/booking.dart';
import 'package:unilift/models/tutor.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/primary_button.dart'; // agar naam alag hai to yahan badal dein

class RequestBookingScreen extends StatefulWidget {
  final Tutor tutor;
  const RequestBookingScreen({super.key, required this.tutor});

  @override
  State<RequestBookingScreen> createState() => _RequestBookingScreenState();
}

class _RequestBookingScreenState extends State<RequestBookingScreen> {
  final _noteController = TextEditingController();
  String? _subject;
  DateTime? _date;
  TimeOfDay? _time;

  bool get _canSend => _subject != null && _date != null && _time != null;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  // Teal themed pickers
  Widget _tealPicker(BuildContext context, Widget? child) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: const ColorScheme.light(primary: AppColors.primary),
      ),
      child: child!,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      builder: _tealPicker,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 16, minute: 0),
      builder: _tealPicker,
    );
    if (picked != null) setState(() => _time = picked);
  }

  bool _sending = false;

  Future<void> _send() async {
    final d = _date!;
    final t = _time!;
    setState(() => _sending = true);
    final ok = await guard(
      context,
      () => addBooking(
        Booking(
          studentId: currentUserId,
          tutorId: widget.tutor.id,
          studentName: currentUserName,
          tutorName: widget.tutor.name,
          subject: _subject!,
          dateTime: DateTime(d.year, d.month, d.day, t.hour, t.minute),
          note: _noteController.text.trim(),
        ),
      ),
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _sending = false);
      return;
    }
    // Request screen -> Tutor profile -> Main shell
    Navigator.of(context).pop();
    Navigator.of(context).pop();
    shellIndex.value = 2; // Booking tab kholo
  }

  InputDecoration _pillDecoration(String hint, {Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle:
          const TextStyle(fontSize: 14, color: AppColors.textSecondary),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary)),
      );

  // Date / time ke liye tappable pill
  Widget _pickerField({
    required String hint,
    required String? value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value ?? hint,
                style: TextStyle(
                  fontSize: 14,
                  color: value == null
                      ? AppColors.textSecondary
                      : const Color(0xFF111111),
                ),
              ),
            ),
            Icon(icon, size: 20, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final tutor = widget.tutor;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF111111),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Request a session',
                  style:
                      TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),

              // Tutor summary row
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 8,
                        offset: Offset(0, 2)),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: AppColors.primary),
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: const Color(0xFFE6F6F9),
                        child: Text(
                          tutor.name.isNotEmpty
                              ? tutor.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tutor.name,
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700)),
                          Text(tutor.subjects.join(', '),
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _label('Subject'),
              DropdownButtonFormField<String>(
                initialValue: _subject,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary),
                decoration: _pillDecoration('Select subject'),
                borderRadius: BorderRadius.circular(16),
                items: tutor.subjects
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _subject = v),
              ),
              const SizedBox(height: 16),

              _label('Date'),
              _pickerField(
                hint: 'Select date',
                value: _date == null ? null : _fmtDate(_date!),
                icon: Icons.calendar_today_outlined,
                onTap: _pickDate,
              ),
              const SizedBox(height: 16),

              _label('Time'),
              _pickerField(
                hint: 'Select time',
                value: _time?.format(context),
                icon: Icons.access_time,
                onTap: _pickTime,
              ),
              const SizedBox(height: 16),

              _label('Note (optional)'),
              TextField(
                controller: _noteController,
                maxLines: 3,
                decoration: _pillDecoration('Anything the tutor should know?')
                    .copyWith(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Disabled (null onPressed) jab tak subject/date/time na chunein
              PrimaryButton(
                label: 'Send Request',
                onPressed: _canSend && !_sending ? _send : null,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
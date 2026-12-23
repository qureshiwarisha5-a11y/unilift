import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unilift/repositories/session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/booking.dart' show currentUserId;
import 'package:unilift/models/tutor_application.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/theme/app_theme.dart';
import 'package:unilift/utils/dummy_data.dart';
import 'package:unilift/utils/nav_state.dart';
import 'package:unilift/widgets/app_dropdown.dart';
import 'package:unilift/widgets/app_text_field.dart';
import 'package:unilift/widgets/empty_state.dart';
import 'package:unilift/widgets/primary_button.dart';
import 'package:unilift/widgets/secondary_button.dart';
import 'package:unilift/widgets/subject_chip.dart';

/// Current user's approved subjects. Non-empty means the user is a tutor.
List<String> approvedSubjects() => dummyApplications
    .where((a) =>
        a.userId == currentUserId &&
        a.status == ApplicationStatus.approved)
    .map((a) => a.subject)
    .toSet()
    .toList();

class EditTutorProfileScreen extends StatefulWidget {
  const EditTutorProfileScreen({super.key});

  @override
  State<EditTutorProfileScreen> createState() => _EditTutorProfileScreenState();
}

class _EditTutorProfileScreenState extends State<EditTutorProfileScreen> {
  final _subjects = [...savedTutorSubjects];
  final _bio = TextEditingController();
  final _availability = TextEditingController();
  final _rate = TextEditingController();
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    for (final t in dummyTutors.where((t) => t.id == currentUserId)) {
      _bio.text = t.bio;
      _availability.text = t.availability;
      _rate.text = '${t.rate}';
    }
  }

  @override
  void dispose() {
    _bio.dispose();
    _availability.dispose();
    _rate.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final approved = approvedSubjects();
    final ok = await guard(
      context,
      () => FirebaseFirestore.instance
          .collection('tutorProfiles')
          .doc(currentUserId)
          .update({
        'subjects': _subjects.where(approved.contains).toList(),
        'bio': _bio.text.trim(),
        'availability': _availability.text.trim(),
        'rate': int.tryParse(_rate.text.trim()) ?? 0,
      }),
    );
    if (!ok || !mounted) return;
    shellIndex.value = 3; // Profile tab
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  // Same look as AppTextField, which has no multi-line or prefix option.
  Widget _field(String label, TextEditingController controller,
      {int lines = 1, String? prefix, TextInputType? type}) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: color),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.secondary),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          minLines: lines,
          maxLines: lines,
          keyboardType: type,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            prefixText: prefix,
            filled: true,
            fillColor: AppColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            enabledBorder: border(const Color(0xFFE3E7ED)),
            focusedBorder: border(AppColors.primary),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final approved = approvedSubjects();
    final remaining = approved.where((s) => !_subjects.contains(s)).toList();
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: approved.isEmpty
            ? const EmptyState(
                icon: Icons.lock_outline,
                title: 'Not a tutor yet',
                message: 'Get a subject approved first.',
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tutor profile', style: AppTextStyles.screenTitle),
                    const SizedBox(height: 16),
                    Text('Subjects', style: AppTextStyles.secondary),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _subjects
                          .where(approved.contains)
                          .map((s) => SubjectChip(label: s))
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    SecondaryButton(
                      label: '+ Add approved subject',
                      onPressed: remaining.isEmpty
                          ? null
                          : () => setState(() => _adding = true),
                    ),
                    if (_adding && remaining.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      AppDropdown(
                        key: ValueKey(_subjects.length),
                        label: 'Approved subjects',
                        hint: 'Select subject',
                        value: null,
                        items: remaining,
                        onChanged: (v) => setState(() {
                          _subjects.add(v!);
                          _adding = false;
                        }),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _field('Bio', _bio, lines: 3),
                    const SizedBox(height: 16),
                    AppTextField(
                        label: 'Availability', controller: _availability),
                    const SizedBox(height: 16),
                    _field('Hourly rate', _rate,
                        prefix: 'Rs. ', type: TextInputType.number),
                    const SizedBox(height: 24),
                    PrimaryButton(label: 'Save', onPressed: _save),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }
}

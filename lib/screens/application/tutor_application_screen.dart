// lib/screens/application/tutor_application_screen.dart  (purani file ko is se REPLACE karein)
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/tutor_application.dart';
import 'package:unilift/screens/application/application_submitted_screen.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/app_dropdown.dart';
import 'package:unilift/widgets/primary_button.dart';
import 'package:unilift/widgets/secondary_button.dart';

class TutorApplicationScreen extends StatefulWidget {
  const TutorApplicationScreen({super.key});

  @override
  State<TutorApplicationScreen> createState() =>
      _TutorApplicationScreenState();
}

class _TutorApplicationScreenState extends State<TutorApplicationScreen> {
  String? _subject;
  String? _semester;
  String? _grade;
  Uint8List? _proof; // result ka screenshot (lazmi)

  bool get _gradeBad => _grade != null && _grade != 'A';

  // Subject + semester + grade A + screenshot, sab lazmi hain
  bool get _canSubmit =>
      _subject != null && _semester != null && _grade == 'A' && _proof != null;

  Future<void> _pickProof() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() => _proof = bytes);
  }

  void _submit() {
    addApplication(
      TutorApplication(
        subject: _subject!,
        semester: _semester!,
        grade: _grade!,
        proofBytes: _proof,
      ),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ApplicationSubmittedScreen()),
    );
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Apply to teach',
                  style:
                      TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              AppDropdown(
                label: 'Subject',
                hint: 'Select subject',
                value: _subject,
                items: applicationSubjects,
                onChanged: (v) => setState(() => _subject = v),
              ),
              const SizedBox(height: 16),
              AppDropdown(
                label: 'Semester (when you took it)',
                hint: 'Select semester',
                value: _semester,
                items: const ['1', '2', '3', '4', '5', '6', '7', '8'],
                onChanged: (v) => setState(() => _semester = v),
              ),
              const SizedBox(height: 16),
              AppDropdown(
                label: 'Grade',
                hint: 'Select grade',
                value: _grade,
                items: const ['A', 'B', 'C', 'D'],
                onChanged: (v) => setState(() => _grade = v),
              ),
              if (_gradeBad) ...[
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Text(
                    'Grade A is required for this subject.',
                    style: TextStyle(fontSize: 12, color: AppColors.declined),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Result screenshot (lazmi)
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 6),
                child: Text('Result screenshot (required)',
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ),
              SecondaryButton(
                label: _proof == null
                    ? 'Upload result screenshot'
                    : 'Change screenshot',
                onPressed: _pickProof,
              ),
              if (_proof != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    _proof!,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // Note card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F6F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline,
                        size: 20, color: AppColors.primary),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Only students with grade A in this subject can teach it. '
                        'The admin checks your grade from the screenshot.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                label: 'Submit application',
                onPressed: _canSubmit ? _submit : null,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
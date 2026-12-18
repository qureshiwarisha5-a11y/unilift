import 'package:material_ui/material_ui.dart';
import 'package:unilift/screens/home/main_shell.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/app_dropdown.dart';
import 'package:unilift/widgets/app_text_field.dart';
import 'package:unilift/widgets/primary_button.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _semester;
  String? _department;
  bool _hidden = true;

  void _signup() {
    // Backend baad mein: Firebase Auth + users document.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              const Text('Create account',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 24),
              AppTextField(
                  label: 'Full name', hint: 'Your name', controller: _name),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Email',
                hint: 'you@university.edu',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Password',
                hint: 'Create a password',
                controller: _password,
                obscure: _hidden,
                suffix: IconButton(
                  icon: Icon(
                      _hidden ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _hidden = !_hidden),
                ),
              ),
              const SizedBox(height: 16),
              AppDropdown(
                label: 'Semester',
                hint: 'Select semester',
                value: _semester,
                items: List.generate(8, (i) => '${i + 1}'),
                onChanged: (v) => setState(() => _semester = v),
              ),
              const SizedBox(height: 16),
              AppDropdown(
                label: 'Department',
                hint: 'Select department',
                value: _department,
                items: const ['CS', 'SE', 'IT', 'EE', 'BBA'],
                onChanged: (v) => setState(() => _department = v),
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Sign up', onPressed: _signup),
              const SizedBox(height: 20),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text.rich(
                    TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(
                          fontSize: 14, color: AppColors.textSecondary),
                      children: [
                        TextSpan(
                          text: 'Login',
                          style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
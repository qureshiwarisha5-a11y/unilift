import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    if (name.isEmpty ||
        email.isEmpty ||
        _password.text.isEmpty ||
        _semester == null ||
        _department == null) {
      setState(() => _error = 'Please fill all fields');
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: _password.text,
      );
      await result.user!.updateDisplayName(name);
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(result.user!.uid)
            .set({
          'name': name,
          'email': email,
          'department': _department,
          'semester': _semester,
          'isAdmin': false,
        });
      } on FirebaseException catch (e) {
        await result.user!.delete();
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = 'Sign up failed (${e.code})';
        });
        return;
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = switch (e.code) {
          'email-already-in-use' => 'This email already has an account',
          'invalid-email' => 'Enter a valid email',
          'weak-password' => 'Password must be at least 6 characters',
          _ => 'Sign up failed (${e.code})',
        };
      });
    }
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
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12, left: 8),
                  child: Text(_error!,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.declined)),
                ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: _loading ? 'Please wait...' : 'Sign up',
                onPressed: _loading ? null : _signup,
              ),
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
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/screens/home/main_shell.dart';
import 'package:unilift/screens/auth/signup_screen.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/widgets/app_text_field.dart';
import 'package:unilift/widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Pehle se login ho to seedha app kholo.
    if (Firebase.apps.isNotEmpty &&
        FirebaseAuth.instance.currentUser != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openApp());
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _openApp() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  Future<void> _login() async {
    final email = _email.text.trim();
    if (email.isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Wrong email or password');
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: _password.text,
      );
      _openApp();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      const wrong = [
        'invalid-credential',
        'invalid-email',
        'user-not-found',
        'wrong-password',
      ];
      setState(() {
        _loading = false;
        _error = wrong.contains(e.code)
            ? 'Wrong email or password'
            : 'Login failed (${e.code})';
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
              const SizedBox(height: 60),
              const Text('Welcome back',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 32),
              AppTextField(
                label: 'Email',
                hint: 'you@university.edu',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Password',
                hint: 'Enter your password',
                controller: _password,
                obscure: _hidden,
                suffix: IconButton(
                  icon: Icon(
                      _hidden ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _hidden = !_hidden),
                ),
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
                label: _loading ? 'Please wait...' : 'Login',
                onPressed: _loading ? null : _login,
              ),
              const SizedBox(height: 20),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignupScreen()),
                  ),
                  child: const Text.rich(
                    TextSpan(
                      text: 'New here? ',
                      style: TextStyle(
                          fontSize: 14, color: AppColors.textSecondary),
                      children: [
                        TextSpan(
                          text: 'Create account',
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
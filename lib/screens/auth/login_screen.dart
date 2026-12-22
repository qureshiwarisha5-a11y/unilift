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
  bool _error = false;

  void _login() {
    // Backend baad mein: yahan Firebase Auth lagega.
    // Dummy login: ali@university.edu / 123456
    if (_email.text.trim().toLowerCase() != 'ali@university.edu' ||
        _password.text != '123456') {
      setState(() => _error = true);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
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
              if (_error)
                const Padding(
                  padding: EdgeInsets.only(top: 12, left: 8),
                  child: Text('Wrong email or password',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.declined)),
                ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Login', onPressed: _login),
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
import 'package:material_ui/material_ui.dart';
import 'package:unilift/screens/auth/login_screen.dart';
import 'package:unilift/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.school, size: 96, color: Colors.white),
            SizedBox(height: 16),
            Text('Uni Tutoring App',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            SizedBox(height: 8),
            Text('Learn from your classmates',
                style: TextStyle(fontSize: 14, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
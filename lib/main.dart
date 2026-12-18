import 'package:material_ui/material_ui.dart';
import 'package:unilift/screens/splash/splash_screen.dart';
import 'package:unilift/theme/app_theme.dart';

void main() {
  runApp(const UniLiftApp());
}

class UniLiftApp extends StatelessWidget {
  const UniLiftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Uni Tutoring App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}
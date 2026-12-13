import 'package:material_ui/material_ui.dart';
import 'theme/app_theme.dart';
import 'widgets/primary_button.dart';
import 'widgets/secondary_button.dart';
import 'widgets/danger_button.dart';

void main() => runApp(const UniLiftApp());

class UniLiftApp extends StatelessWidget {
  const UniLiftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Uni Tutoring App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PrimaryButton(label: 'Login', onPressed: () {}),
              const SizedBox(height: 12),
              const PrimaryButton(label: 'Disabled'),
              const SizedBox(height: 12),
              SecondaryButton(label: 'Edit profile', onPressed: () {}),
              const SizedBox(height: 12),
              DangerButton(label: 'Log out', onPressed: () {}),
            ],
          ),
        ),
      ),
    );
  }
}
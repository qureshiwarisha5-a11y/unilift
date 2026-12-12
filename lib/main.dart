import 'package:material_ui/material_ui.dart';
import 'theme/app_theme.dart';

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
        body: Center(
          child: Text(
            'Hello UniLift',
            style: AppTextStyles.screenTitle,
          ),
        ),
      ),
    );
  }
}
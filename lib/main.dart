import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/firebase_options.dart';
import 'package:unilift/screens/splash/splash_screen.dart';
import 'package:unilift/theme/app_theme.dart';
import 'package:unilift/utils/favourites_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FavouritesStore.init();
  runApp(const UniLiftApp());
}

class UniLiftApp extends StatelessWidget {
  const UniLiftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniLift',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}

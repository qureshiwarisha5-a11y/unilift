import 'package:unilift/repositories/session.dart';
// lib/screens/home/main_shell.dart  (purani file ko is se REPLACE karein)
import 'package:material_ui/material_ui.dart';
import 'package:unilift/screens/bookings/bookings_screen.dart';
import 'package:unilift/screens/favourites/favourites_screen.dart';
import 'package:unilift/screens/home/home_screen.dart';
import 'package:unilift/screens/profile/profile_screen.dart';
import 'package:unilift/theme/app_colors.dart';
import 'package:unilift/utils/nav_state.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const [
    HomeScreen(),
    FavouritesScreen(),
    BookingsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    Session.start();
    shellIndex.value = 0;
    shellIndex.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    shellIndex.removeListener(_onTabChanged);
    super.dispose();
  }

  void _onTabChanged() {
    if (mounted) setState(() => _index = shellIndex.value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                _item(0, Icons.home_outlined, 'Home'),
                _item(1, Icons.favorite_border, 'Favourites'),
                _item(2, Icons.calendar_today_outlined, 'Booking'),
                _item(3, Icons.person_outline, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int i, IconData icon, String label) {
    final active = _index == i;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => shellIndex.value = i,
        child: Container(
          color: active ? AppColors.primary : Colors.white,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  color: active ? Colors.white : AppColors.textPrimary),
              const SizedBox(height: 2),
              Text(label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: active ? Colors.white : AppColors.textPrimary,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
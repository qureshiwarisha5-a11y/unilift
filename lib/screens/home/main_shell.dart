import 'package:material_ui/material_ui.dart';
import 'package:unilift/screens/favourites/favourites_screen.dart';
import 'package:unilift/screens/home/home_screen.dart';
import 'package:unilift/screens/profile/profile_screen.dart';
import 'package:unilift/theme/app_colors.dart';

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
    _BookingsPlaceholder(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        height: 64,
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
        ),
        child: Row(
          children: [
            _item(0, Icons.home_outlined, 'Home'),
            _item(1, Icons.favorite_border, 'Favourites'),
            _item(2, Icons.calendar_today_outlined, 'Booking'),
            _item(3, Icons.person_outline, 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _item(int i, IconData icon, String label) {
    final active = _index == i;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _index = i),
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

// Member B is screen ko replace karega.
class _BookingsPlaceholder extends StatelessWidget {
  const _BookingsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Bookings (Member B)')),
    );
  }
}
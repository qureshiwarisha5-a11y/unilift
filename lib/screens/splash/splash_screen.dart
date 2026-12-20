import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:unilift/screens/auth/login_screen.dart';
import 'package:unilift/theme/app_colors.dart';

/// Logo image ka sirf teal circle dikhata hai (safed kinare crop ho jate hain).
class _CircleLogo extends StatelessWidget {
  final double size;
  const _CircleLogo({required this.size});

  // Image mein circle ki position (image ke hisaab se fraction).
  // Agar kinaray par thori safedi nazar aaye to _diameter 0.775 se 0.76 kar dein.
  static const double _diameter = 0.775;
  static const double _cx = 0.492;
  static const double _cy = 0.558;

  @override
  Widget build(BuildContext context) {
    final full = size / _diameter;
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: OverflowBox(
          maxWidth: full,
          maxHeight: full,
          alignment: Alignment.topLeft,
          child: Transform.translate(
            offset: Offset(size / 2 - _cx * full, size / 2 - _cy * full),
            child: Image.asset(
              'assets/images/unilift_logo.png',
              width: full,
              height: full,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  Icon(Icons.school, size: size * 0.6, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _loop;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _bottomFade;
  late final Animation<double> _circlesFade;

  static const double _logoSize = 240;

  @override
  void initState() {
    super.initState();

    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _circlesFade = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _enter,
        curve: const Interval(0.1, 0.7, curve: Curves.elasticOut),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.1, 0.4, curve: Curves.easeOut),
    );
    _bottomFade = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
    );

    _enter.forward();

    Future.delayed(const Duration(milliseconds: 3200), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const LoginScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _enter.dispose();
    _loop.dispose();
    super.dispose();
  }

  Widget _circle(double size, int alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withAlpha(alpha),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: Stack(
          children: [
            // Halke decorative circles
            Positioned(
              top: -70,
              left: -70,
              child: FadeTransition(
                  opacity: _circlesFade, child: _circle(220, 20)),
            ),
            Positioned(
              top: 120,
              right: -50,
              child: FadeTransition(
                  opacity: _circlesFade, child: _circle(120, 16)),
            ),
            Positioned(
              bottom: -90,
              right: -60,
              child: FadeTransition(
                  opacity: _circlesFade, child: _circle(260, 20)),
            ),
            Positioned(
              bottom: 140,
              left: -40,
              child: FadeTransition(
                  opacity: _circlesFade, child: _circle(100, 14)),
            ),

            // Logo (soft white glow + float)
            Center(
              child: FadeTransition(
                opacity: _logoFade,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: AnimatedBuilder(
                    animation: _loop,
                    builder: (context, child) {
                      final t = Curves.easeInOut.transform(_loop.value);
                      return Transform.translate(
                        offset: Offset(0, -10 * math.sin(t * math.pi)),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    Colors.white.withAlpha((40 + 40 * t).round()),
                                blurRadius: 40 + 25 * t,
                                spreadRadius: 2 + 8 * t,
                              ),
                            ],
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: const _CircleLogo(size: _logoSize),
                  ),
                ),
              ),
            ),

            // Neeche progress bar aur tagline
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                child: FadeTransition(
                  opacity: _bottomFade,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 140,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 2600),
                            curve: Curves.easeInOut,
                            builder: (context, v, _) => ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: v,
                                minHeight: 5,
                                backgroundColor: Colors.white.withAlpha(50),
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Learn from your classmates',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
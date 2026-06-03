import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:ukl/screens/loginscreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/authServices.dart';
import 'admin/admin_dashboard.dart';
import 'customer/customer_dashboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIcon;
  late Animation<double> _scaleIcon;
  late Animation<double> _fadeTitle1;
  late Animation<double> _slideTitle2;
  late Animation<double> _fadeSubtitle;
  late Animation<Offset> _slideSubtitle;
  late Animation<double> _fadeLoading;
  late Animation<double> _scaleLoading;
  late Animation<double> _fadeOutAll;
  late Animation<double> _fadeTitle2;

  Widget _nextScreen = const LoginScreen();

  @override
  void initState() {
    super.initState();
    _checkAuth();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    _fadeIcon = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
      ),
    );
    _scaleIcon = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.25, curve: Curves.easeOutBack),
      ),
    );
    _fadeTitle1 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.12, 0.45, curve: Curves.easeIn),
      ),
    );
    _slideTitle2 = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.55, curve: Curves.easeOutCubic),
      ),
    );
    _fadeTitle2 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.55, curve: Curves.easeIn),
      ),
    );
    _fadeSubtitle = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.65, curve: Curves.easeIn),
      ),
    );
    _slideSubtitle =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.3, 0.65, curve: Curves.easeOutCubic),
          ),
        );
    _fadeLoading = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 0.75, curve: Curves.easeIn),
      ),
    );
    _scaleLoading = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 0.75, curve: Curves.easeOutBack),
      ),
    );
    // Fade out all elements smoothly before navigate
    _fadeOutAll = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.75, 1.0, curve: Curves.easeInQuart),
      ),
    );

    _controller.forward();

    // Navigate setelah semua animation selesai dan fade out complete
    Timer(const Duration(milliseconds: 3200), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          _buildSmoothPageTransition(_nextScreen),
        ).catchError((e) {
          // Handle error jika navigasi gagal
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Navigation error')));
          }
        });
      }
    });
  }

  Future<void> _checkAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');
      final String? role = prefs.getString('role');

      if (token != null && token.isNotEmpty && role != null) {
        final profileRes = await AuthService().getProfile();
        if (profileRes.success && profileRes.data != null) {
          if (role == 'ADMIN') {
            _nextScreen = const AdminDashboard();
          } else if (role == 'CUSTOMER') {
            _nextScreen = const CustomerDashboard();
          }
        } else {
          // Token expired or profile check failed, clear session
          await prefs.clear();
        }
      }
    } catch (_) {
      // In case of network error, fallback to local session if token exists
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');
      final String? role = prefs.getString('role');
      if (token != null && role != null) {
        if (role == 'ADMIN') {
          _nextScreen = const AdminDashboard();
        } else if (role == 'CUSTOMER') {
          _nextScreen = const CustomerDashboard();
        }
      }
    }
  }

  // Custom smooth page transition
  PageRoute<dynamic> _buildSmoothPageTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 600),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Smooth fade transition tanpa slide
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutQuad),
            ),
            child: child,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFF0F2B4D), Color(0xFF08203A)],
            stops: [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _fadeOutAll,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeOutAll.value.clamp(0.0, 1.0),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Icon tanpa rotasi - smooth scale saja
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _fadeIcon.value.clamp(0.0, 1.0),
                            child: Transform.scale(
                              scale: _scaleIcon.value,
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Colors.white38, Colors.white12],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      blurRadius: 40,
                                      spreadRadius: 10,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.water_drop_rounded,
                                  size: 85,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 25),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _fadeTitle1.value.clamp(0.0, 1.0),
                            child: ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Colors.white, Colors.cyanAccent],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ).createShader(bounds),
                              child: const Text(
                                'PDAM',
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 3,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          final fadeVal = _fadeTitle2.value.clamp(0.0, 1.0);
                          final slideVal = _slideTitle2.value;
                          return Transform.translate(
                            offset: Offset(0, slideVal),
                            child: Opacity(
                              opacity: fadeVal,
                              child: const Text(
                                'SMART MANAGEMENT',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white70,
                                  letterSpacing: 2.5,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _fadeSubtitle.value.clamp(0.0, 1.0),
                            child: SlideTransition(
                              position: _slideSubtitle,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(40),
                                  border: Border.all(
                                    color: Colors.white24,
                                    width: 0.5,
                                  ),
                                ),
                                child: const Text(
                                  'Sistem Manajemen Air Cerdas',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 60),
                      // Custom water drop loading animation
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _fadeLoading.value.clamp(0.0, 1.0),
                            child: Transform.scale(
                              scale: _scaleLoading.value,
                              child: _buildWaterDropLoader(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // Custom water drop loading indicator
  Widget _buildWaterDropLoader() {
    return Column(
      children: [
        SizedBox(
          width: 50,
          height: 50,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background circle
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24, width: 2),
                ),
              ),
              // Animated rotating water drops
              CustomPaint(
                painter: WaterDropLoaderPainter(_controller),
                size: const Size(50, 50),
              ),
              // Center water drop
              Icon(
                Icons.water_drop_rounded,
                size: 24,
                color: Colors.cyanAccent.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'MEMUAT...',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white60,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// Custom painter untuk water drop loading animation
class WaterDropLoaderPainter extends CustomPainter {
  final AnimationController animation;

  WaterDropLoaderPainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Animasi rotating dots (water drops)
    for (int i = 0; i < 3; i++) {
      final angle = (animation.value * 2 * pi) + (i * 2.09);
      final x = center.dx + radius * 0.6 * cos(angle);
      final y = center.dy + radius * 0.6 * sin(angle);

      // Draw animated drop
      final paint = Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.8 - (i * 0.2))
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, y), 4, paint);
    }
  }

  @override
  bool shouldRepaint(WaterDropLoaderPainter oldDelegate) => true;
}

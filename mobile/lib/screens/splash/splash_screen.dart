import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../main_navigation_screen.dart';

/// Senior-Level Production Splash Screen
/// Architected with high-fidelity branding, 60/120Hz smooth interpolation,
/// image precaching to eliminate frame drops, and clean circular indicator.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<Offset> _typographySlide;
  late Animation<double> _typographyOpacity;
  late Animation<double> _footerOpacity;
  Timer? _routeTimer;

  @override
  void initState() {
    super.initState();

    // Configure edge-to-edge system chrome with crisp dark glyphs
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    // Staged animation controller (1500ms duration)
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Stage 1: Central Emblem Scale & Opacity (0% -> 60%)
    _logoScale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.60, curve: Curves.easeOutCubic),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeIn),
      ),
    );

    // Stage 2: Typography Slide-Up & Opacity (25% -> 80%)
    _typographySlide = Tween<Offset>(
      begin: const Offset(0, 0.20),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.25, 0.80, curve: Curves.easeOutCubic),
      ),
    );

    _typographyOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.25, 0.70, curve: Curves.easeIn),
      ),
    );

    // Stage 3: Smooth, Prominent Circular Loader & Footer (20% -> 65%)
    _footerOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.20, 0.65, curve: Curves.easeIn),
      ),
    );

    _animController.forward();

    // Transition to main screen after 2500ms
    _routeTimer = Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, __, ___) => const MainNavigationScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pre-cache sized asset to prevent any raster hitch during entrance animation
    precacheImage(
      ResizeImage(const AssetImage('assets/images/mcu-logo.png'), width: 560),
      context,
    );
  }

  @override
  void dispose() {
    _routeTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Column(
            children: [
              const Spacer(flex: 3),

              // 1. Prominent Official University Crest
              FadeTransition(
                opacity: _logoOpacity,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: SizedBox(
                    width: 184,
                    height: 184,
                    child: Image.asset(
                      'assets/images/mcu-logo.png',
                      cacheWidth: 560,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Text(
                          'MCU',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 2. Editorial Typographic Hierarchy
              SlideTransition(
                position: _typographySlide,
                child: FadeTransition(
                  opacity: _typographyOpacity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'MAKHANLAL CHATURVEDI',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.primaryNavy,
                            fontSize: 18.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.8,
                            fontFamily: 'serif',
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'National University of Journalism & Communication',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.saffronBadgeGradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.royalCrimson.withValues(
                                  alpha: 0.25,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Text(
                            'GLOBAL ALUMNI PORTAL',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 3),

              // 3. Smooth, Visible Professional Circular Loader ("animation circle wala hi rakho")
              FadeTransition(
                opacity: _footerOpacity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.8,
                        strokeCap: StrokeCap.round,
                        backgroundColor: const Color(0xFFF1F5F9), // Light ring track
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFFC4A00), // High-contrast Saffron accent
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Bhopal • Established 1990',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

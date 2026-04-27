// lib/presentation/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
import '../providers/auth_provider.dart';
import '../../core/router/app_router.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    Future.delayed(const Duration(milliseconds: 3000), () {
      if (!mounted) return;
      // If user already logged in → home, else → welcome
      final isLoggedIn = ref.read(authStateProvider).valueOrNull != null;
      context.go(isLoggedIn ? AppRoutes.home : AppRoutes.welcome);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo / icon
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF2ECC71),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2ECC71).withValues(alpha: 0.4),
                    blurRadius: 30, spreadRadius: 5,
                  ),
                ],
              ),
              child: const Center(
                child: Text('🍔', style: TextStyle(fontSize: 52)),
              ),
            ),
            const SizedBox(height: 24),
            const Text('FoodApp',
                style: TextStyle(color: Colors.white, fontSize: 32,
                    fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 8),
            const Text('Delicious food at your doorstep',
                style: TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 60),
            // Spinning loader
            AnimatedBuilder(
              animation: _controller,
              builder: (_, __) => Transform.rotate(
                angle: _controller.value * 2 * math.pi,
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF2ECC71), width: 3,
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: 8, height: 8, margin: const EdgeInsets.only(top: 2),
                      decoration: const BoxDecoration(
                        color: Color(0xFF2ECC71), shape: BoxShape.circle),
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

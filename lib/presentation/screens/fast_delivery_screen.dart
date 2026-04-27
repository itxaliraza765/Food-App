// lib/presentation/screens/fast_delivery_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/onboarding_progress_bar.dart';
import '../../core/router/app_router.dart';

class FastDeliveryScreen extends StatelessWidget {
  const FastDeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 300,
                    child: Image.asset(
                      'assets/images/s5.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Text('🚀',
                          style: TextStyle(fontSize: 120)),
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    'Fast Delivery',
                    style: TextStyle(
                      color: Color(0xFF2ECC71),
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Get your food delivered to your door in 30 minutes or less, guaranteed fresh and hot.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 30),
                  const OnboardingProgressBar(currentIndex: 2),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () => context.go(AppRoutes.login),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2ECC71),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// lib/widgets/onboarding_progress_bar.dart
import 'package:flutter/material.dart';

class OnboardingProgressBar extends StatelessWidget {
  final int currentIndex;
  final int totalScreens;

  const OnboardingProgressBar({
    super.key,
    required this.currentIndex,
    this.totalScreens = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalScreens, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width:  isActive ? 24 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive
                ? const Color(0xFF2ECC71)
                : Colors.white.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

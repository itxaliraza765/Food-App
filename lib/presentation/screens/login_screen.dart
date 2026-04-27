// lib/presentation/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
import '../providers/auth_provider.dart';
import '../../core/router/app_router.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AsyncLoading;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Illustration
              Center(
                child: SizedBox(
                  height: 220,
                  child: Image.asset(
                    'assets/images/login_illustration.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Text('🍔',
                        style: TextStyle(fontSize: 100)),
                  ),
                ),
              ),

              const SizedBox(height: 16),
              const Center(
                child: Text('Welcome Back!',
                    style: TextStyle(color: Colors.white, fontSize: 26,
                        fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text('Sign in to continue',
                    style: TextStyle(color: Colors.white54, fontSize: 14)),
              ),

              const SizedBox(height: 28),

              // Error banner
              ref.watch(authNotifierProvider).whenOrNull(
                error: (e, _) => Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE74C3C).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFFE74C3C).withValues(alpha: 0.4)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.error_outline,
                        color: Color(0xFFE74C3C), size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(e.toString(),
                        style: const TextStyle(
                            color: Color(0xFFE74C3C), fontSize: 13))),
                  ]),
                ),
              ) ?? const SizedBox.shrink(),

              // Facebook
              _SocialButton(
                onTap: isLoading
                    ? null
                    : () => context.push(AppRoutes.facebookLogin),
                icon: const _FacebookIcon(),
                label: 'Continue with Facebook',
              ),
              const SizedBox(height: 12),

              // Google
              _SocialButton(
                onTap: isLoading
                    ? null
                    : () => context.push(AppRoutes.googleLogin),
                icon: CustomPaint(
                    size: const Size(22, 22),
                    painter: _GoogleLogoPainter()),
                label: 'Continue with Google',
              ),

              const SizedBox(height: 20),
              _OrDivider(),
              const SizedBox(height: 20),

              // Phone login
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () => context.push(AppRoutes.phoneLogin),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2ECC71),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(35)),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                      : const Text('Sign in with Contact Number',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ),
              ),

              const SizedBox(height: 24),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account? ",
                        style: TextStyle(
                            fontSize: 14, color: Colors.white60)),
                    GestureDetector(
                      onTap: () => context.push(AppRoutes.signup),
                      child: const Text('Sign Up',
                          style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF2ECC71),
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Social Button ─────────────────────────────────────────────────────────────
class _SocialButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget icon;
  final String label;
  const _SocialButton(
      {required this.onTap, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2C2C2E)),
        ),
        child: Row(children: [
          const SizedBox(width: 18),
          icon,
          const SizedBox(width: 14),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500)),
        ]),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Container(height: 1, color: const Color(0xFF2C2C2E))),
    const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Text('or',
            style: TextStyle(color: Colors.white38, fontSize: 14))),
    Expanded(child: Container(height: 1, color: const Color(0xFF2C2C2E))),
  ]);
}

class _FacebookIcon extends StatelessWidget {
  const _FacebookIcon();
  @override
  Widget build(BuildContext context) => Container(
    width: 26,
    height: 26,
    decoration: const BoxDecoration(
        color: Color(0xFF1877F2), shape: BoxShape.circle),
    child: const Center(
        child: Text('f',
            style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
                fontFamily: 'serif',
                height: 1.2))),
  );
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.38
      ..strokeCap = StrokeCap.butt;
    p.color = const Color(0xFFEA4335);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.80),
        -60 * math.pi / 180, 120 * math.pi / 180, false, p);
    p.color = const Color(0xFFFBBC05);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.80),
        60 * math.pi / 180, 60 * math.pi / 180, false, p);
    p.color = const Color(0xFF34A853);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.80),
        120 * math.pi / 180, 120 * math.pi / 180, false, p);
    p.color = const Color(0xFF4285F4);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.80),
        240 * math.pi / 180, 120 * math.pi / 180, false, p);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(cx, cy - r * 0.19, cx + r * 0.80, cy + r * 0.19),
        topRight: const Radius.circular(3),
        bottomRight: const Radius.circular(3),
      ),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
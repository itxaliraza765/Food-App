// lib/presentation/screens/google_login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
import '../providers/auth_provider.dart';
import '../../core/router/app_router.dart';

class GoogleLoginScreen extends ConsumerWidget {
  const GoogleLoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AsyncLoading;

    Future<void> signIn() async {
      final user = await ref.read(authNotifierProvider.notifier).signInWithGoogle();
      if (user != null && context.mounted) context.go(AppRoutes.home);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 36),

            Center(child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: Colors.white, shape: BoxShape.circle,
                boxShadow: [BoxShadow(
                    color: Colors.white.withValues(alpha: 0.15),
                    blurRadius: 20, spreadRadius: 2)],
              ),
              child: Center(child: CustomPaint(
                  size: const Size(44, 44),
                  painter: _GoogleLogoPainter())),
            )),
            const SizedBox(height: 20),

            const Center(child: Text('Continue with Google',
                style: TextStyle(color: Colors.white, fontSize: 24,
                    fontWeight: FontWeight.w800))),
            const SizedBox(height: 8),
            const Center(child: Text('Sign in using your Google account',
                style: TextStyle(color: Colors.white54, fontSize: 14))),

            if (authState is AsyncError) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE74C3C).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFFE74C3C).withValues(alpha: 0.4)),
                ),
                child: Text(authState.error.toString(),
                    style: const TextStyle(
                        color: Color(0xFFE74C3C), fontSize: 13)),
              ),
            ],

            const SizedBox(height: 48),

            SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton(
                onPressed: isLoading ? null : signIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4285F4),
                  disabledBackgroundColor:
                  const Color(0xFF4285F4).withValues(alpha: 0.6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35)),
                  elevation: 0,
                ),
                child: isLoading
                    ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5))
                    : const Text('Sign In with Google',
                    style: TextStyle(fontSize: 16,
                        fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ),

            const SizedBox(height: 28),
            Center(child: Row(mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? > ",
                      style: TextStyle(fontSize: 14, color: Colors.white60)),
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.signup),
                    child: const Text('Sign Up',
                        style: TextStyle(fontSize: 14,
                            color: Color(0xFF2ECC71),
                            fontWeight: FontWeight.w600)),
                  ),
                ])),
            const SizedBox(height: 30),
          ]),
        ),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width / 2;
    final p  = Paint()
      ..style       = PaintingStyle.stroke
      ..strokeWidth = r * 0.38
      ..strokeCap   = StrokeCap.butt;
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
      Paint()..color = const Color(0xFF4285F4)..style = PaintingStyle.fill,
    );
  }
  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
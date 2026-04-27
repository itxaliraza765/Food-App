// lib/presentation/screens/facebook_login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../../core/router/app_router.dart';

class FacebookLoginScreen extends ConsumerWidget {
  const FacebookLoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AsyncLoading;

    Future<void> signIn() async {
      final user = await ref.read(authNotifierProvider.notifier).signInWithFacebook();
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
              decoration: const BoxDecoration(
                  color: Color(0xFF1877F2), shape: BoxShape.circle),
              child: const Center(child: Text('f',
                  style: TextStyle(color: Colors.white, fontSize: 46,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'serif', height: 1.2))),
            )),
            const SizedBox(height: 20),

            const Center(child: Text('Continue with Facebook',
                style: TextStyle(color: Colors.white, fontSize: 24,
                    fontWeight: FontWeight.w800))),
            const SizedBox(height: 8),
            const Center(child: Text('Sign in using your Facebook account',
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
                  backgroundColor: const Color(0xFF1877F2),
                  disabledBackgroundColor:
                  const Color(0xFF1877F2).withValues(alpha: 0.6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35)),
                  elevation: 0,
                ),
                child: isLoading
                    ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5))
                    : const Text('Sign In with Facebook',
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
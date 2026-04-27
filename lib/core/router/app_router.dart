// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/splash_screen.dart';
import '../../presentation/screens/welcome_screen.dart';
import '../../presentation/screens/food_order_screen.dart';
import '../../presentation/screens/easypayment_screen.dart';
import '../../presentation/screens/fast_delivery_screen.dart';
import '../../presentation/screens/login_screen.dart';
import '../../presentation/screens/signup_screen.dart';
import '../../presentation/screens/facebook_login_screen.dart';
import '../../presentation/screens/google_login_screen.dart';
import '../../presentation/screens/phone_login_screen.dart';
import '../../presentation/screens/otp_screen.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/category_screen.dart';
import '../../presentation/screens/cart_screen.dart';
import '../../presentation/screens/orders_screen.dart';
import '../../presentation/screens/favourites_screen.dart';
import '../../presentation/screens/address_screen.dart';
import '../../presentation/screens/payment_screen.dart';
import '../../presentation/screens/notifications_screen.dart';
import '../../presentation/screens/help_screen.dart';
import '../../presentation/screens/profile_screen.dart';
import '../../presentation/screens/settings_screen.dart';
import '../../presentation/screens/wallet_screen.dart';
import '../../presentation/screens/messages_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const splash        = '/';
  static const welcome       = '/welcome';
  static const onboarding1   = '/onboarding1';
  static const onboarding2   = '/onboarding2';
  static const onboarding3   = '/onboarding3';
  static const foodOrder     = '/onboarding1';
  static const easyPayment   = '/onboarding2';
  static const fastDelivery  = '/onboarding3';
  static const login         = '/login';
  static const signup        = '/signup';
  static const facebookLogin = '/login/facebook';
  static const googleLogin   = '/login/google';
  static const phoneLogin    = '/login/phone';
  static const otp           = '/login/otp';
  static const home          = '/home';
  static const category      = '/category';
  static const cart          = '/cart';
  static const orders        = '/orders';
  static const favourites    = '/favourites';
  static const address       = '/address';
  static const payment       = '/payment';
  static const notifications = '/notifications';
  static const help          = '/help';
  static const profile       = '/profile';
  static const settings      = '/settings';
  static const wallet        = '/wallet';
  static const messages      = '/messages';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final loc = state.matchedLocation;

      const publicRoutes = [
        AppRoutes.splash,   AppRoutes.welcome,
        AppRoutes.onboarding1, AppRoutes.onboarding2, AppRoutes.onboarding3,
        AppRoutes.login,    AppRoutes.signup,
        AppRoutes.facebookLogin, AppRoutes.googleLogin,
        AppRoutes.phoneLogin,    AppRoutes.otp,
      ];

      final isPublic = publicRoutes.contains(loc);

      if (!isLoggedIn && !isPublic) return AppRoutes.login;
      if (isLoggedIn && isPublic && loc != AppRoutes.splash) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash,
          builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.welcome,
          builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: AppRoutes.onboarding1,
          builder: (_, __) => const FoodOrderScreen()),
      GoRoute(path: AppRoutes.onboarding2,
          builder: (_, __) => const EasyPaymentScreen()),
      GoRoute(path: AppRoutes.onboarding3,
          builder: (_, __) => const FastDeliveryScreen()),
      GoRoute(path: AppRoutes.login,
          builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.signup,
          builder: (_, __) => const SignupScreen()),
      GoRoute(path: AppRoutes.facebookLogin,
          builder: (_, __) => const FacebookLoginScreen()),
      GoRoute(path: AppRoutes.googleLogin,
          builder: (_, __) => const GoogleLoginScreen()),
      GoRoute(path: AppRoutes.phoneLogin,
          builder: (_, __) => const PhoneLoginScreen()),
      GoRoute(
        path: AppRoutes.otp,
        builder: (_, state) {
          final extra = state.extra as Map<String, String>? ?? {};
          return OtpScreen(
            verificationId: extra['verificationId'] ?? '',
            phoneNumber:    extra['phoneNumber']    ?? '',
          );
        },
      ),
      GoRoute(path: AppRoutes.home,
          builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: AppRoutes.category,
        builder: (_, state) {
          final category = (state.extra as String?)
              ?? state.uri.queryParameters['name']
              ?? '';
          return CategoryScreen(category: category);
        },
      ),
      GoRoute(path: AppRoutes.cart,
          builder: (_, __) => const CartScreen()),
      GoRoute(path: AppRoutes.orders,
          builder: (_, __) => const OrdersScreen()),
      GoRoute(path: AppRoutes.favourites,
          builder: (_, __) => const FavouritesScreen()),
      GoRoute(path: AppRoutes.address,
          builder: (_, __) => const AddressScreen()),
      GoRoute(path: AppRoutes.payment,
          builder: (_, __) => const PaymentScreen()),
      GoRoute(path: AppRoutes.notifications,
          builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: AppRoutes.help,
          builder: (_, __) => const HelpScreen()),
      GoRoute(path: AppRoutes.profile,
          builder: (_, __) => const ProfileScreen()),
      GoRoute(path: AppRoutes.settings,
          builder: (_, __) => const SettingsScreen()),
      GoRoute(path: AppRoutes.wallet,
          builder: (_, __) => const WalletScreen()),
      GoRoute(path: AppRoutes.messages,
          builder: (_, __) => const MessagesScreen()),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.white38, size: 64),
            const SizedBox(height: 16),
            const Text('Page not found',
                style: TextStyle(color: Colors.white,
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71)),
              child: const Text('Go Home',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    ),
  );
});
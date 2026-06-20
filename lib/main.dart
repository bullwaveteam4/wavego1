import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/di/service_providers.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_colors.dart';
import 'features/onboarding/presentation/splash_screen.dart';
import 'features/auth/presentation/screens/forgot_password_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/otp_screen.dart';
import 'features/auth/presentation/screens/reset_password_screen.dart';
import 'features/auth/presentation/screens/signup_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/booking/presentation/booking_screen.dart';
import 'features/booking/presentation/tracking_screen.dart';
import 'features/rides/presentation/rides_screen.dart';
import 'features/wallet/presentation/wallet_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final StorageService storage = StorageService();
  await storage.init();

  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: <RouteBase>[
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: AppRoutes.signup, builder: (context, state) => const SignupScreen()),
      GoRoute(path: AppRoutes.forgotPassword, builder: (context, state) => const ForgotPasswordScreen()),
      GoRoute(path: AppRoutes.otp, builder: (context, state) {
        final String email = state.extra as String? ?? '';
        return OtpScreen(email: email);
      }),
      GoRoute(path: AppRoutes.resetPassword, builder: (context, state) {
        final Map<String, String> extra = state.extra as Map<String, String>? ?? <String, String>{};
        return ResetPasswordScreen(
          email: extra['email'] ?? '',
          otp: extra['otp'] ?? '',
        );
      }),
      GoRoute(path: AppRoutes.home, builder: (context, state) => const HomeScreen()),
      GoRoute(path: AppRoutes.booking, builder: (context, state) => const BookingScreen()),
      GoRoute(path: AppRoutes.tracking, builder: (context, state) => const TrackingScreen()),
      GoRoute(path: AppRoutes.rides, builder: (context, state) => const RidesScreen()),
      GoRoute(path: AppRoutes.wallet, builder: (context, state) => const WalletScreen()),
      GoRoute(path: AppRoutes.profile, builder: (context, state) => const ProfileScreen()),
    ],
  );

  runApp(ProviderScope(
    overrides: [storageServiceProvider.overrideWithValue(storage)],
    child: MaterialApp.router(
      title: 'WaveGo',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: AppColors.white,
          secondary: AppColors.secondaryDark,
          onSecondary: AppColors.primaryDark,
          surface: AppColors.white,
          surfaceContainerHighest: AppColors.lightSurfaceVariant,
          onSurface: AppColors.lightOnSurface,
        ),
        scaffoldBackgroundColor: AppColors.lightBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.primaryDark,
          elevation: 0,
          centerTitle: true,
          surfaceTintColor: AppColors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.lightSurfaceVariant,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 18,
          ),
          hintStyle: const TextStyle(color: AppColors.lightOnSurfaceVariant),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.lightBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.lightBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.primary, width: 1.8),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 125, 38, 116),
            foregroundColor: AppColors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            shadowColor: AppColors.primary.withAlpha(50),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primaryDark,
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    ),
  ));
}

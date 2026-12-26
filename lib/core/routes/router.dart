import 'dart:io';

import 'package:cal_scanner/core/config/storage_keys.dart';
import 'package:cal_scanner/features/barcode/presentation/screens/barcode_scan_screen.dart';
import 'package:cal_scanner/features/calories/domain/entities/food.dart';
import 'package:cal_scanner/features/calories/presentation/screens/home_screen.dart';
import 'package:cal_scanner/features/calories/presentation/screens/meal_detail_screen.dart';
import 'package:cal_scanner/features/calories/presentation/screens/scan_result_screen.dart';
import 'package:cal_scanner/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:cal_scanner/features/onboarding/presentation/screens/splash.dart';
import 'package:cal_scanner/features/settings/presentation/screens/settings_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_routes.dart';

class AppRouter {
  final SharedPreferences prefs;

  AppRouter({required this.prefs});

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.main,
        name: AppRoutes.main,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.barcode,
        name: AppRoutes.barcode,
        builder: (context, state) => const BarcodeScanScreen(),
      ),
      // The photo to scan and the meal to show are passed as `extra`, so these
      // two screens stay inside the router's stack like every other route.
      GoRoute(
        path: AppRoutes.scan,
        name: AppRoutes.scan,
        builder: (context, state) {
          final image = state.extra;
          if (image is! File) return const HomeScreen();
          return ScanResultScreen(imageFile: image);
        },
      ),
      GoRoute(
        path: AppRoutes.meal,
        name: AppRoutes.meal,
        builder: (context, state) {
          final meal = state.extra;
          if (meal is! Food) return const HomeScreen();
          return MealDetailScreen(meal: meal);
        },
      ),
    ],
    redirect: (context, state) {
      final onboardingDone =
          prefs.getBool(StorageKeys.onboardingComplete) ?? false;
      final isSplash = state.matchedLocation == AppRoutes.splash;
      if (isSplash) return null;
      if (!onboardingDone) return AppRoutes.onboarding;
      return null;
    },
  );
}

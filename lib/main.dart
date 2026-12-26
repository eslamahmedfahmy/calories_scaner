import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/di/service_locator.dart';
import 'features/calories/presentation/cubit/food_log_cubit.dart';
import 'features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'features/onboarding/presentation/cubit/user_targets_cubit.dart';
import 'theme/app_typography.dart';
import 'theme/theme.dart';

const bool enableDevicePreview = bool.fromEnvironment('DEVICE_PREVIEW');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  await configureDependencies(prefs: prefs);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    DevicePreview(
      // Debug builds only, and only when asked for:
      // flutter run --dart-define=DEVICE_PREVIEW=true
      enabled: !kReleaseMode && enableDevicePreview,
      builder: (_) => MyApp(router: sl<GoRouter>()),
    ),
  );
}

class MyApp extends StatelessWidget {
  final GoRouter router;

  const MyApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => sl<FoodLogCubit>()),
            BlocProvider(create: (_) => sl<OnboardingCubit>()),
            BlocProvider(create: (_) => sl<UserTargetsCubit>()),
          ],

          child: MaterialApp.router(
            routerConfig: router,
            locale: DevicePreview.locale(context),
            builder: DevicePreview.appBuilder,
            theme: buildLightTheme().copyWith(
              textTheme: AppTypography.textTheme,
            ),

            debugShowCheckedModeBanner: false,
            title: 'AI Calorie Tracker',
          ),
        );
      },
    );
  }
}

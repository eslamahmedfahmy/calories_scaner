import 'dart:io';

import 'package:cal_scanner/core/extensions/context_extension.dart';
import 'package:cal_scanner/core/extensions/widget_extension.dart';
import 'package:cal_scanner/core/routes/app_routes.dart';
import 'package:cal_scanner/core/utils/pdf_report.dart';
import 'package:cal_scanner/features/calories/presentation/cubit/food_log_cubit.dart';
import 'package:cal_scanner/features/calories/presentation/cubit/food_log_state.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/daily_tracker.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/meal_list.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/weekly_chart.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/weekly_date_picker.dart';
import 'package:cal_scanner/features/onboarding/domain/entities/user_data.dart';
import 'package:cal_scanner/features/onboarding/presentation/cubit/user_targets_cubit.dart';
import 'package:cal_scanner/theme/app_colors.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Reload on every mount: the targets change right after onboarding.
    context.read<UserTargetsCubit>().load();
  }

  Future<void> _openPicker(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (picked == null) return;
    if (!mounted) return;
    context.push(AppRoutes.scan, extra: File(picked.path));
  }

  Future<void> _showAddOptions() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(CupertinoIcons.camera),
              title: const Text('Take a photo'),
              subtitle: const Text('Point the camera at your plate'),
              onTap: () => Navigator.pop(context, 'camera'),
            ),
            ListTile(
              leading: const Icon(CupertinoIcons.photo_on_rectangle),
              title: const Text('Choose from gallery'),
              subtitle: const Text('Use a photo you already have'),
              onTap: () => Navigator.pop(context, 'gallery'),
            ),
            ListTile(
              leading: const Icon(CupertinoIcons.barcode),
              title: const Text('Scan a barcode'),
              subtitle: const Text('Packaged food, from Open Food Facts'),
              onTap: () => Navigator.pop(context, 'barcode'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;

    final router = GoRouter.of(context);
    if (choice == 'camera') await _openPicker(ImageSource.camera);
    if (choice == 'gallery') await _openPicker(ImageSource.gallery);
    if (choice == 'barcode') await router.push(AppRoutes.barcode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Calorie Tracker',
          style: AppTypography.displaySmall.copyWith(fontSize: 19.sp),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(CupertinoIcons.settings),
            onPressed: () => context.push(AppRoutes.settings),
          ),
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(CupertinoIcons.share),
            onPressed: () async {
              final state = context.read<FoodLogCubit>().state;
              final bytes = await PdfReport.buildDaily(
                day: state.selectedDate,
                meals: state.meals,
              );
              await Printing.sharePdf(
                bytes: bytes,
                filename: PdfReport.fileName(state.selectedDate),
              );
            },
          ),
        ],
      ),
      body: BlocListener<FoodLogCubit, FoodLogState>(
        // A confirmed scan or barcode lands here: say so once, then clear it.
        listenWhen: (previous, current) =>
            current.successMessage != null &&
            previous.successMessage != current.successMessage,
        listener: (context, state) {
          context.showSuccessSnackBar(state.successMessage!);
          context.read<FoodLogCubit>().clearMessages();
        },
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<FoodLogCubit, FoodLogState>(
                  builder: (context, state) {
                    return WeekDatePicker(
                      selectedDate: state.selectedDate,
                      onDateSelected: (date) {
                        context.read<FoodLogCubit>().selectDate(date);
                      },
                    );
                  },
                ),

                BlocBuilder<FoodLogCubit, FoodLogState>(
                  builder: (context, state) {
                    if (state.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        BlocBuilder<UserTargetsCubit, UserData?>(
                          builder: (context, targets) {
                            return DailyTracker(
                              calories: state.totalCalories,
                              protein: state.totalProtein,
                              carbs: state.totalCarbs,
                              fat: state.totalFat,
                              targetCalories: targets?.estimatedCalories
                                  .toDouble(),
                              proteinGoal: targets?.proteinGoal.toDouble(),
                              fatGoal: targets?.fatGoal.toDouble(),
                              carbsGoal: targets?.carbsGoal.toDouble(),
                            );
                          },
                        ),
                        SizedBox(height: 30.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Meals',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${state.meals.length} items',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ).paddingSymmetric(horizontal: 20.w),
                        const SizedBox(height: 16),
                        MealList(meals: state.meals),
                        SizedBox(height: 24.h),
                        Text(
                          'Last 7 days (kcal)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ).paddingSymmetric(horizontal: 20.w),
                        const SizedBox(height: 12),
                        WeeklyChart(
                          values: state.weeklyData,
                          endDate: DateTime.now(),
                        ).paddingSymmetric(horizontal: 20.w),
                        SizedBox(height: 90.h),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.kOrange,
        onPressed: _showAddOptions,
        child: Icon(
          CupertinoIcons.camera_viewfinder,
          size: 30.sp,
          color: context.colors.onPrimary,
        ),
      ),
    );
  }
}

// home_screen.dart

import 'dart:io';

import 'package:cal_scanner/core/extensions/context_extension.dart';
import 'package:cal_scanner/core/extensions/widget_extension.dart';
import 'package:cal_scanner/features/calories/presentation/cubit/food_log_cubit.dart';
import 'package:cal_scanner/features/calories/presentation/cubit/food_log_state.dart';
import 'package:cal_scanner/features/calories/presentation/screens/scan_result_screen.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/weekly_date_picker.dart';
import 'package:cal_scanner/theme/app_colors.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:printing/printing.dart';
import '../../../../core/utils/pdf_report.dart';
import '../widgets/daily_tracker.dart';
import '../widgets/weekly_chart.dart';
import '../widgets/meal_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
      body: SafeArea(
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
                      SizedBox(height: 24),
                      DailyTracker(
                        calories: state.totalCalories,
                        protein: state.totalProtein,
                        carbs: state.totalCarbs,
                        fat: state.totalFat,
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.kOrange,
        onPressed: () async {
          final picker = ImagePicker();
          final picked = await picker.pickImage(
            source: ImageSource.camera,
            maxWidth: 1024,
            maxHeight: 1024,
            imageQuality: 80,
          );
          if (picked == null) return;
          final file = File(picked.path);
          if (!context.mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<FoodLogCubit>(),
                child: ScanResultScreen(imageFile: file),
              ),
            ),
          );
        },
        child: Icon(
          CupertinoIcons.camera_viewfinder,
          size: 30.sp,
          color: context.colors.onPrimary,
        ),
      ),
    );
  }
}

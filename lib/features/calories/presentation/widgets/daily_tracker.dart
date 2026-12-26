import 'package:cal_scanner/theme/app_colors.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'macro_indicator.dart';

/// Today's intake against the user's targets.
///
/// [targetCalories] and the macro goals are null when nothing is stored yet
/// (onboarding not finished, or the saved data could not be read). That is
/// shown as an unknown goal rather than a made-up 2000 kcal.
class DailyTracker extends StatelessWidget {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double? targetCalories;
  final double? proteinGoal;
  final double? fatGoal;
  final double? carbsGoal;

  const DailyTracker({
    super.key,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.targetCalories,
    this.proteinGoal,
    this.fatGoal,
    this.carbsGoal,
  });

  @override
  Widget build(BuildContext context) {
    final goal = targetCalories;
    final hasGoal = goal != null && goal > 0;
    final percent = hasGoal ? (calories / goal).clamp(0.0, 1.0) : 0.0;

    return Column(
      children: [
        CircularPercentIndicator(
          backgroundColor: AppColors.kPrimaryGrey,
          radius: 90.sp,
          lineWidth: 14.0,
          percent: percent,
          center: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                calories.toInt().toString(),
                style: AppTypography.displayLarge,
              ),
              SizedBox(height: 5.h),
              Text(
                hasGoal ? 'of ${goal.toInt()} kcal' : 'no goal set yet',
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.kgrey,
                ),
              ),
            ],
          ),
          progressColor: Colors.orange,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            MacroIndicator(
              label: 'Protein',
              value: protein,
              goal: proteinGoal ?? 0,
              color: Colors.green,
            ),
            MacroIndicator(
              label: 'Fats',
              value: fat,
              goal: fatGoal ?? 0,
              color: Colors.orange,
            ),
            MacroIndicator(
              label: 'Carbs',
              value: carbs,
              goal: carbsGoal ?? 0,
              color: Colors.amber,
            ),
          ],
        ),
      ],
    );
  }
}

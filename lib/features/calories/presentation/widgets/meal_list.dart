import 'package:cal_scanner/core/extensions/num_extension.dart';
import 'package:cal_scanner/core/extensions/widget_extension.dart';
import 'package:cal_scanner/core/extensions/context_extension.dart';
import 'package:cal_scanner/core/routes/app_routes.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../domain/entities/food.dart';
import '../cubit/food_log_cubit.dart';
import 'meal_list_item.dart';
import 'package:timeago/timeago.dart' as timeago;

class MealList extends StatelessWidget {
  final List<Food> meals;

  const MealList({required this.meals, super.key});

  @override
  Widget build(BuildContext context) {
    final sortedMeals = List.of(meals)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return meals.isEmpty
        ? Padding(
            padding: EdgeInsets.only(top: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/images/tray.svg',
                  height: 40.h,
                  colorFilter: ColorFilter.mode(
                    context.colors.onSurfaceVariant,
                    BlendMode.srcIn,
                  ),
                ),
                15.kH,
                Padding(
                  padding: pagePadding,
                  child: Text(
                    'Your plate is empty for now\nScan any meal to instantly track calories',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        : ListView.separated(
            padding: pagePadding,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedMeals.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final meal = sortedMeals[index];
              return GestureDetector(
                onLongPress: () => _showDeleteDialog(context, meal),
                onTap: () => context.push(AppRoutes.meal, extra: meal),
                child: MealListItem(
                  meal: meal,
                  timeAgo: timeago
                      .format(meal.timestamp)
                      .replaceAll(' minutes', ' min')
                      .replaceAll(' minute', ' min'),
                ),
              );
            },
          );
  }

  Future<void> _showDeleteDialog(BuildContext context, Food meal) async {
    final cubit = context.read<FoodLogCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Meal'),
        content: const Text('Are you sure you want to delete this meal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final deleted = await cubit.deleteMeal(meal);
    if (!context.mounted) return;
    if (!deleted) {
      context.showErrorSnackBar('Could not delete this meal.');
    }
  }
}

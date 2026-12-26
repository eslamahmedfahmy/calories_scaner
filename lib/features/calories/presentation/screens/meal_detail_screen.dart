import 'package:cal_scanner/app_widgets/buttons/back_button.dart';
import 'package:cal_scanner/core/extensions/capital_first_extension.dart';
import 'package:cal_scanner/core/extensions/context_extension.dart';
import 'package:cal_scanner/core/extensions/widget_extension.dart';
import 'package:cal_scanner/features/calories/presentation/cubit/food_log_cubit.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/food_edit_form.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/macro_item.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/food.dart';
import 'package:timeago/timeago.dart' as timeago;

class MealDetailScreen extends StatefulWidget {
  final Food meal;

  const MealDetailScreen({super.key, required this.meal});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Food _meal = widget.meal;

  Future<void> _deleteMeal(BuildContext context) async {
    final cubit = context.read<FoodLogCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Meal'),
        content: const Text('Are you sure you want to delete this meal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    // Only leave the screen once the delete actually reached storage.
    final deleted = await cubit.deleteMeal(_meal);
    if (!context.mounted) return;
    if (deleted) {
      context.pop();
    } else {
      context.showErrorSnackBar('Could not delete this meal.');
    }
  }

  /// The estimate is a guess, so it stays correctable after it is logged.
  Future<void> _editMeal(BuildContext context) async {
    final cubit = context.read<FoodLogCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: FoodEditForm(
            initial: _meal,
            submitLabel: 'Save changes',
            onSubmit: (food) {
              cubit.updateMeal(food);
              setState(() => _meal = food);
              Navigator.pop(sheetContext);
            },
            onCancel: () => Navigator.pop(sheetContext),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meal = _meal;
    return Scaffold(
      backgroundColor: context.colors.surface,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: context.colors.surface,
        iconTheme: IconThemeData(color: context.colors.onSurface),
        leading: AppBackButton(),
        actions: [
          IconButton(
            tooltip: 'Edit meal',
            icon: Icon(CupertinoIcons.pencil),
            onPressed: () => _editMeal(context),
          ),
          IconButton(
            icon: Icon(CupertinoIcons.delete, color: Colors.red),
            onPressed: () => _deleteMeal(context),
          ).paddingOnly(right: 10),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (meal.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Image.network(
                  meal.imageUrl!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            if (meal.imageUrl != null) SizedBox(height: 24),

            // Large calorie display
            Text(
              meal.name.capitalizeFirst(),
              style: AppTypography.headlineMedium,
            ),
            SizedBox(height: 30),

            Text(
              meal.calories.toStringAsFixed(0),
              style: TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
                height: 1.0,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'calories',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[500],
                fontWeight: FontWeight.w400,
              ),
            ),

            SizedBox(height: 32),

            // Macros card
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  MacroItem(
                    value: '${meal.protein.toStringAsFixed(0)}g',
                    label: 'Protein',
                    color: Colors.blue,
                  ),
                  const SizedBox(
                    height: 40,
                    child: VerticalDivider(width: 1, thickness: 0.5),
                  ),

                  MacroItem(
                    value: '${meal.carbs.toStringAsFixed(0)}g',
                    label: 'Carbs',
                    color: Colors.orange,
                  ),
                  const SizedBox(
                    height: 40,
                    child: VerticalDivider(width: 1, thickness: 0.5),
                  ),
                  MacroItem(
                    value: '${meal.fat.toStringAsFixed(0)}g',
                    label: 'Fat',
                    color: Colors.redAccent,
                  ),
                ],
              ),
            ),

            SizedBox(height: 32),

            // Additional details
            _DetailRow(
              icon: Icons.scale_outlined,
              label: 'Portion',
              value: '${meal.quantity.toStringAsFixed(0)} g',
            ),
            _DetailRow(
              icon: Icons.access_time,
              label: 'Logged',
              value: timeago.format(meal.timestamp),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => _editMeal(context),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit portion or values'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Icon(icon, size: 22, color: context.colors.primary),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: context.colors.onSurface,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

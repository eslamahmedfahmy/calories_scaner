import 'package:cal_scanner/core/extensions/context_extension.dart';
import 'package:cal_scanner/theme/app_colors.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/food.dart';

/// Edits a meal before it is saved, or after.
///
/// The portion is the field that matters: a scan estimates both the food and
/// how much of it is on the plate, and the macros follow the portion, so
/// correcting the grams rescales the calories instead of leaving them stale.
class FoodEditForm extends StatefulWidget {
  final Food initial;
  final String submitLabel;
  final ValueChanged<Food> onSubmit;
  final VoidCallback? onCancel;
  final String? cancelLabel;

  const FoodEditForm({
    super.key,
    required this.initial,
    required this.submitLabel,
    required this.onSubmit,
    this.onCancel,
    this.cancelLabel,
  });

  @override
  State<FoodEditForm> createState() => _FoodEditFormState();
}

class _FoodEditFormState extends State<FoodEditForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _portion;
  late final TextEditingController _calories;
  late final TextEditingController _protein;
  late final TextEditingController _carbs;
  late final TextEditingController _fat;

  /// Nutrition per 100 g, so a portion change can rescale the fields.
  late final double _caloriesPer100;
  late final double _proteinPer100;
  late final double _carbsPer100;
  late final double _fatPer100;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final grams = initial.quantity > 0 ? initial.quantity : 100.0;
    _caloriesPer100 = initial.calories * 100 / grams;
    _proteinPer100 = initial.protein * 100 / grams;
    _carbsPer100 = initial.carbs * 100 / grams;
    _fatPer100 = initial.fat * 100 / grams;

    _name = TextEditingController(text: initial.name);
    _portion = TextEditingController(text: _format(grams));
    _calories = TextEditingController(text: _format(initial.calories));
    _protein = TextEditingController(text: _format(initial.protein));
    _carbs = TextEditingController(text: _format(initial.carbs));
    _fat = TextEditingController(text: _format(initial.fat));
    _portion.addListener(_rescale);
  }

  @override
  void dispose() {
    _portion.removeListener(_rescale);
    _name.dispose();
    _portion.dispose();
    _calories.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    super.dispose();
  }

  static String _format(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  static double _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.')) ?? 0;

  /// Keeps the macros in step with the portion: same food, more or less of it.
  void _rescale() {
    final grams = _parse(_portion.text);
    if (grams <= 0) return;
    final calories = _caloriesPer100 * grams / 100;
    final protein = _proteinPer100 * grams / 100;
    final carbs = _carbsPer100 * grams / 100;
    final fat = _fatPer100 * grams / 100;
    _setIfIdle(_calories, calories);
    _setIfIdle(_protein, protein);
    _setIfIdle(_carbs, carbs);
    _setIfIdle(_fat, fat);
  }

  void _setIfIdle(TextEditingController controller, double value) {
    final text = _format(value);
    if (controller.text != text) controller.text = text;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _name.text.trim();
    final grams = _parse(_portion.text);
    widget.onSubmit(
      Food(
        id: widget.initial.id,
        name: name.isEmpty ? widget.initial.name : name,
        calories: _parse(_calories.text),
        protein: _parse(_protein.text),
        carbs: _parse(_carbs.text),
        fat: _parse(_fat.text),
        quantity: grams,
        imageUrl: widget.initial.imageUrl,
        timestamp: widget.initial.timestamp,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grams = _parse(_portion.text);
    final per100 = grams > 0
        ? '${(_parse(_calories.text) * 100 / grams).round()} kcal per 100 g'
        : '';

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(
            controller: _name,
            label: 'Food',
            keyboardType: TextInputType.text,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Give the meal a name' : null,
          ),
          const SizedBox(height: 12),
          _field(
            controller: _portion,
            label: 'Portion (g)',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              final parsed = _parse(value ?? '');
              if (parsed <= 0) return 'Portion has to be more than 0 g';
              if (parsed > 5000) return 'That is a lot of food for one meal';
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _field(
                  controller: _calories,
                  label: 'Calories',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _field(
                  controller: _protein,
                  label: 'Protein (g)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _field(
                  controller: _carbs,
                  label: 'Carbs (g)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _field(
                  controller: _fat,
                  label: 'Fat (g)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            per100,
            style: AppTypography.bodySmall.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.kOrange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                widget.submitLabel,
                style: AppTypography.headlineMedium.copyWith(
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          if (widget.onCancel != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: widget.onCancel,
              child: Text(
                widget.cancelLabel ?? 'Cancel',
                style: AppTypography.bodyMedium.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTypography.bodyMedium,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: context.colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: context.colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
    );
  }
}

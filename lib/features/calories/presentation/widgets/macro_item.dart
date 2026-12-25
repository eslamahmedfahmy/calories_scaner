import 'package:material_ui/material_ui.dart';

/// One macro figure with its label, used on the meal detail and onboarding
/// summary cards.
class MacroItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final double valueSize;
  final double labelSize;

  const MacroItem({
    super.key,
    required this.value,
    required this.label,
    required this.color,
    this.valueSize = 28,
    this.labelSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: valueSize,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: labelSize, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

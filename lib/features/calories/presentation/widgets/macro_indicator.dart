import 'package:cal_scanner/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class MacroIndicator extends StatelessWidget {
  final String label;
  final double value;
  final double goal;
  final Color color;

  const MacroIndicator({
    super.key,
    required this.label,
    required this.value,
    required this.goal,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // No stored goal means the bar has nothing to fill against: show the
    // intake alone rather than dividing by zero.
    final hasGoal = goal > 0;
    final percent = hasGoal ? (value / goal).clamp(0.0, 1.0) : 0.0;

    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 4),
        LinearPercentIndicator(
          width: 80,
          lineHeight: 8,
          percent: percent,
          backgroundColor: AppColors.kPrimaryGrey,
          progressColor: color,
          padding: EdgeInsets.zero,
          barRadius: const Radius.circular(4),
        ),
        const SizedBox(height: 5),
        Text(
          hasGoal ? '${value.toInt()}/${goal.toInt()}g' : '${value.toInt()} g',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

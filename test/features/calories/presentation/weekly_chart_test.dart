import 'package:cal_scanner/features/calories/presentation/widgets/weekly_chart.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('draws a bar chart for 7 values', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WeeklyChart(
          values: const [0, 100, 200, 0, 300, 50, 70],
          endDate: DateTime(2026, 4, 30),
        ),
      ),
    ));
    expect(find.byType(BarChart), findsOneWidget);
  });

  testWidgets('draws nothing for a wrong-length list', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WeeklyChart(values: const [1, 2], endDate: DateTime(2026, 4, 30)),
      ),
    ));
    expect(find.byType(BarChart), findsNothing);
  });
}

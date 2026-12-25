import 'package:cal_scanner/features/calories/presentation/widgets/daily_tracker.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/macro_indicator.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget wrap(Widget child) => ScreenUtilInit(
  designSize: const Size(360, 690),
  builder: (_, _) => MaterialApp(home: Scaffold(body: child)),
);

void main() {
  testWidgets('with stored targets the ring shows the goal', (tester) async {
    await tester.pumpWidget(
      wrap(
        const DailyTracker(
          calories: 500,
          protein: 20,
          carbs: 40,
          fat: 10,
          targetCalories: 2000,
          proteinGoal: 150,
          fatGoal: 55,
          carbsGoal: 250,
        ),
      ),
    );

    expect(find.text('of 2000 kcal'), findsOneWidget);
    expect(find.text('20/150g'), findsOneWidget);
  });

  testWidgets(
    'without targets nothing is invented and nothing divides by zero',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          const DailyTracker(calories: 500, protein: 20, carbs: 40, fat: 10),
        ),
      );

      expect(find.text('no goal set yet'), findsOneWidget);
      expect(find.text('of 2000 kcal'), findsNothing);
      // Intake only, no "20/0g" and no NaN anywhere.
      expect(find.text('20 g'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a zero goal renders an empty bar instead of NaN', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const MacroIndicator(
          label: 'Protein',
          value: 0,
          goal: 0,
          color: Colors.green,
        ),
      ),
    );

    expect(find.text('0 g'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

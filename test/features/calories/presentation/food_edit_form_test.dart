import 'package:cal_scanner/features/calories/domain/entities/food.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/food_edit_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Food scanned() => Food(
    id: 'scan-1',
    name: 'Chicken shawarma',
    calories: 520,
    protein: 30,
    carbs: 45,
    fat: 22,
    quantity: 100,
    timestamp: DateTime(2026, 12, 15, 13),
  );

  String fieldText(WidgetTester tester, int index) => tester
      .widget<TextFormField>(find.byType(TextFormField).at(index))
      .controller!
      .text;

  Future<Food?> pump(WidgetTester tester) async {
    Food? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: FoodEditForm(
              initial: scanned(),
              submitLabel: 'Add to log',
              onSubmit: (food) => submitted = food,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return submitted;
  }

  testWidgets('starts from the estimate, portion and macros filled in', (
    tester,
  ) async {
    await pump(tester);

    expect(fieldText(tester, 0), 'Chicken shawarma');
    expect(fieldText(tester, 1), '100');
    expect(fieldText(tester, 2), '520');
    expect(find.text('520 kcal per 100 g'), findsOneWidget);
  });

  testWidgets('a bigger portion rescales the macros', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextFormField).at(1), '200');
    await tester.pump();

    expect(fieldText(tester, 2), '1040');
    expect(fieldText(tester, 3), '60');
    expect(fieldText(tester, 4), '90');
    expect(fieldText(tester, 5), '44');
  });

  testWidgets('submitting returns the corrected meal', (tester) async {
    Food? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: FoodEditForm(
              initial: scanned(),
              submitLabel: 'Add to log',
              onSubmit: (food) => submitted = food,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextFormField).at(0), 'Shawarma wrap');
    await tester.enterText(find.byType(TextFormField).at(1), '250');
    await tester.tap(find.text('Add to log'));
    await tester.pump();

    expect(submitted, isNotNull);
    expect(submitted!.name, 'Shawarma wrap');
    expect(submitted!.quantity, 250);
    expect(submitted!.calories, closeTo(1300, 0.01));
    expect(submitted!.protein, closeTo(75, 0.01));
    expect(submitted!.id, 'scan-1');
    expect(submitted!.timestamp, scanned().timestamp);
  });

  testWidgets('a portion of zero is refused', (tester) async {
    Food? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: FoodEditForm(
              initial: scanned(),
              submitLabel: 'Add to log',
              onSubmit: (food) => submitted = food,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextFormField).at(1), '0');
    await tester.tap(find.text('Add to log'));
    await tester.pump();

    expect(submitted, isNull);
    expect(find.text('Portion has to be more than 0 g'), findsOneWidget);
  });
}

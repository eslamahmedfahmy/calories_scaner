import 'package:cal_scanner/core/utils/calorie_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('fallbackEstimateCalories', () {
    test('uses the Mifflin-St Jeor equation per gender', () {
      // BMR 1648.75 at sedentary (1.2) is 1978 kcal.
      expect(
        CalorieCalculator.fallbackEstimateCalories(
          weight: 70,
          height: 175,
          age: 30,
          activityLevel: 'Sedentary',
          gender: 'Male',
        ),
        1978,
      );
      expect(
        CalorieCalculator.fallbackEstimateCalories(
          weight: 70,
          height: 175,
          age: 30,
          activityLevel: 'Sedentary',
          gender: 'Female',
        ),
        1779,
      );
      // Any other gender averages the two BMRs.
      expect(
        CalorieCalculator.fallbackEstimateCalories(
          weight: 70,
          height: 175,
          age: 30,
          activityLevel: 'Sedentary',
          gender: 'Other',
        ),
        1878,
      );
    });

    test('scales with the activity level', () {
      expect(
        CalorieCalculator.fallbackEstimateCalories(
          weight: 70,
          height: 175,
          age: 30,
          activityLevel: 'Very Active',
          gender: 'Male',
        ),
        3132,
      );
    });

    test('an unknown activity level falls back to sedentary', () {
      expect(
        CalorieCalculator.fallbackEstimateCalories(
          weight: 70,
          height: 175,
          age: 30,
          activityLevel: 'nonsense',
          gender: 'Male',
        ),
        1978,
      );
    });
  });

  test('the goal shifts the maintenance figure', () {
    expect(
      CalorieCalculator.calculateCaloriesBasedOnGoal(
        maintenanceCalories: 2000,
        goal: 'Weight Loss',
      ),
      1600,
    );
    expect(
      CalorieCalculator.calculateCaloriesBasedOnGoal(
        maintenanceCalories: 2000,
        goal: 'Muscle Gain',
      ),
      2300,
    );
    expect(
      CalorieCalculator.calculateCaloriesBasedOnGoal(
        maintenanceCalories: 2000,
        goal: 'Maintenance',
      ),
      2000,
    );
  });

  test('macro goals split calories by goal', () {
    expect(
      CalorieCalculator.calculateMacroGoals(
        calories: 2000,
        goal: 'Weight Loss',
      ),
      {'proteinGoal': 150, 'fatGoal': 56, 'carbsGoal': 225},
    );
    expect(
      CalorieCalculator.calculateMacroGoals(
        calories: 2000,
        goal: 'Maintenance',
      ),
      {'proteinGoal': 125, 'fatGoal': 56, 'carbsGoal': 250},
    );
  });

  test('water and protein follow weight and activity', () {
    expect(
      CalorieCalculator.calculateWaterIntake(
        weight: 70,
        activityLevel: 'Sedentary',
      ),
      2310,
    );
    expect(
      CalorieCalculator.calculateWaterIntake(
        weight: 70,
        activityLevel: 'Active',
      ),
      3003,
    );
    expect(
      CalorieCalculator.calculateProteinNeeds(
        weight: 70,
        activityLevel: 'Sedentary',
        goal: 'Weight Loss',
      ),
      140,
    );
    // Active adds 0.2 g/kg on top of the 2.0 g/kg cut target.
    expect(
      CalorieCalculator.calculateProteinNeeds(
        weight: 70,
        activityLevel: 'Active',
        goal: 'Weight Loss',
      ),
      154,
    );
  });
}

import 'dart:io';

import 'package:cal_scanner/core/error/failure.dart';
import 'package:cal_scanner/features/calories/domain/entities/food.dart';
import 'package:cal_scanner/features/calories/domain/repositories/food_repository.dart';
import 'package:cal_scanner/features/calories/domain/usecases/add_food.dart';
import 'package:cal_scanner/features/calories/domain/usecases/delete_food.dart';
import 'package:cal_scanner/features/calories/domain/usecases/detect_food_from_image.dart';
import 'package:cal_scanner/features/calories/domain/usecases/get_daily_food_log.dart';
import 'package:cal_scanner/features/calories/domain/usecases/get_weekly_calories.dart';
import 'package:cal_scanner/features/calories/domain/usecases/update_food.dart';
import 'package:cal_scanner/features/calories/presentation/cubit/food_log_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

Food meal(
  String id, {
  double calories = 100,
  double protein = 10,
  double carbs = 20,
  double fat = 5,
}) => Food(
  id: id,
  name: 'meal $id',
  calories: calories,
  protein: protein,
  carbs: carbs,
  fat: fat,
  quantity: 100,
  timestamp: DateTime(2026, 11, 29, 12),
);

class _FakeFoodRepository implements FoodRepository {
  List<Food> meals = [];
  List<double> weekly = List<double>.filled(7, 0);
  Failure? dailyFailure;
  Failure? weeklyFailure;
  Failure? addFailure;
  Failure? detectFailure;
  Food? detected;
  int dailyCalls = 0;
  int deleteCalls = 0;
  int updateCalls = 0;

  @override
  Future<Either<Failure, List<Food>>> getDailyFoodLog(DateTime date) async {
    dailyCalls++;
    if (dailyFailure != null) return left(dailyFailure!);
    return right(List<Food>.from(meals));
  }

  @override
  Future<Either<Failure, List<double>>> getWeeklyCalories({
    required DateTime endDate,
  }) async {
    if (weeklyFailure != null) return left(weeklyFailure!);
    return right(weekly);
  }

  @override
  Future<Either<Failure, Unit>> addFood(Food food) async {
    if (addFailure != null) return left(addFailure!);
    meals.add(food);
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteFood(Food food) async {
    deleteCalls++;
    meals.removeWhere((m) => m.id == food.id);
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> updateFood(Food food) async {
    updateCalls++;
    meals = meals.map((m) => m.id == food.id ? food : m).toList();
    return right(unit);
  }

  @override
  Future<Either<Failure, Food>> detectFoodFromImage(File image) async {
    if (detectFailure != null) return left(detectFailure!);
    return right(detected!);
  }
}

void main() {
  late _FakeFoodRepository repo;
  late FoodLogCubit cubit;

  FoodLogCubit buildCubit(_FakeFoodRepository repository) => FoodLogCubit(
    GetDailyFoodLog(repository),
    GetWeeklyCalories(repository),
    AddFood(repository),
    DeleteFood(repository),
    UpdateFood(repository),
    DetectFoodFromImage(repository),
  );

  setUp(() {
    repo = _FakeFoodRepository();
    cubit = buildCubit(repo);
  });

  tearDown(() => cubit.close());

  test('loadDailyLog emits loading and then the day totals', () async {
    repo.meals = [
      meal('a', calories: 100),
      meal('b', calories: 200, protein: 20),
    ];
    repo.weekly = [0, 0, 0, 0, 0, 0, 300];

    final states = <bool>[];
    final sub = cubit.stream.listen((state) => states.add(state.isLoading));

    await cubit.loadDailyLog();
    await sub.cancel();

    expect(states.first, isTrue);
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.totalCalories, 300);
    expect(cubit.state.totalProtein, 30);
    expect(cubit.state.weeklyData.last, 300);
  });

  test('a failing daily log surfaces the failure message', () async {
    repo.dailyFailure = const CacheFailure('daily broke');

    await cubit.loadDailyLog();

    expect(cubit.state.error, 'daily broke');
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.meals, isEmpty);
  });

  test('a failing weekly load surfaces the failure message', () async {
    repo.weeklyFailure = const CacheFailure('weekly broke');

    await cubit.loadDailyLog();

    expect(cubit.state.error, 'weekly broke');
    expect(cubit.state.isLoading, isFalse);
  });

  test('logConfirmedMeal stores the meal and reloads the day', () async {
    await cubit.logConfirmedMeal(meal('a', calories: 150));
    await pumpEventQueue();

    expect(cubit.state.meals.map((m) => m.id), ['a']);
    expect(cubit.state.totalCalories, 150);
  });

  test(
    'a failing logConfirmedMeal keeps the meal out and shows the error',
    () async {
      repo.addFailure = const CacheFailure('save broke');

      await cubit.logConfirmedMeal(meal('a'));
      await pumpEventQueue();

      expect(cubit.state.error, 'save broke');
      expect(cubit.state.meals, isEmpty);
    },
  );

  test('selectDate normalises the date and reloads', () async {
    await cubit.selectDate(DateTime(2026, 3, 5, 14, 30));

    expect(cubit.state.selectedDate, DateTime(2026, 3, 5));
    expect(repo.dailyCalls, 1);
  });

  test('deleteMeal and updateMeal reach the repository', () async {
    repo.meals = [meal('a'), meal('b')];

    await cubit.deleteMeal(meal('a'));
    await pumpEventQueue();
    expect(repo.deleteCalls, 1);
    expect(cubit.state.meals.map((m) => m.id), ['b']);

    await cubit.updateMeal(meal('b', calories: 999));
    await pumpEventQueue();
    expect(repo.updateCalls, 1);
    expect(cubit.state.totalCalories, 999);
  });

  test(
    'addMealFromImage shows the scanned meal and saves nothing yet',
    () async {
      repo.detected = meal('scan', calories: 320);

      await cubit.addMealFromImage(File('meal.jpg'));
      await pumpEventQueue();

      expect(cubit.state.isScanning, isFalse);
      expect(cubit.state.scannedMeal?.id, 'scan');
      expect(cubit.state.meals, isEmpty);
      expect(cubit.state.totalCalories, 0);
    },
  );

  test('logConfirmedMeal saves the estimate the user confirmed', () async {
    repo.detected = meal('scan', calories: 320);

    await cubit.addMealFromImage(File('meal.jpg'));
    await pumpEventQueue();

    await cubit.logConfirmedMeal(cubit.state.scannedMeal!);
    await pumpEventQueue();

    expect(cubit.state.meals.map((m) => m.id), contains('scan'));
    expect(cubit.state.totalCalories, 320);
    expect(cubit.state.scannedMeal, isNull);
    expect(cubit.state.successMessage, contains('added'));
  });

  test('discardScan drops the estimate without saving it', () async {
    repo.detected = meal('scan', calories: 320);

    await cubit.addMealFromImage(File('meal.jpg'));
    await pumpEventQueue();
    cubit.discardScan();

    expect(cubit.state.scannedMeal, isNull);
    expect(cubit.state.meals, isEmpty);
  });

  test('a scan with no key asks for one instead of showing an error', () async {
    repo.detectFailure = const MissingApiKeyFailure(
      'Missing GROQ_API_KEY: add your own key in Settings',
    );

    await cubit.addMealFromImage(File('meal.jpg'));
    await pumpEventQueue();

    expect(cubit.state.isScanning, isFalse);
    expect(cubit.state.needsApiKey, isTrue);
  });

  test('a failing scan clears the spinner and shows the error', () async {
    repo.detectFailure = const NetworkFailure('scan broke');

    await cubit.addMealFromImage(File('meal.jpg'));
    await pumpEventQueue();

    expect(cubit.state.isScanning, isFalse);
    expect(cubit.state.scannedMeal, isNull);
    expect(cubit.state.error, 'scan broke');
  });
}

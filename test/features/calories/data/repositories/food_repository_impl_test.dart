import 'dart:io';

import 'package:cal_scanner/core/network/api_service.dart';
import 'package:cal_scanner/features/calories/data/datasources/food_local_datasource.dart';
import 'package:cal_scanner/features/calories/data/datasources/food_remote_datasource.dart';
import 'package:cal_scanner/features/calories/data/repositories/food_repository_impl.dart';
import 'package:cal_scanner/features/calories/domain/entities/food.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Food meal(String id, {double calories = 100, DateTime? at}) => Food(
  id: id,
  name: 'meal $id',
  calories: calories,
  protein: 10,
  carbs: 20,
  fat: 5,
  quantity: 100,
  timestamp: at ?? DateTime(2026, 11, 29, 12),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FoodRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final remote = FoodRemoteDataSource(
      ApiService(
        MockClient(
          (_) async => http.Response(
            '{"choices":[{"message":{"content":"{\\"name\\":\\"Toast\\",\\"calories\\":80}"}}]}',
            200,
          ),
        ),
      ),
      apiKey: 'test-key',
    );
    repo = FoodRepositoryImpl(FoodLocalDataSource(prefs), remote);
  });

  test('addFood stores the meal for its day', () async {
    await repo.addFood(meal('a', calories: 250));

    final stored = await repo.getDailyFoodLog(DateTime(2026, 11, 29));

    expect(stored.getOrElse((_) => []).map((f) => f.id), ['a']);
  });

  test('meals from another day stay out of the daily log', () async {
    await repo.addFood(meal('a', at: DateTime(2026, 11, 29, 9)));
    await repo.addFood(meal('b', at: DateTime(2026, 11, 28, 9)));

    final stored = await repo.getDailyFoodLog(DateTime(2026, 11, 29));

    expect(stored.getOrElse((_) => []).map((f) => f.id), ['a']);
  });

  test('deleteFood removes only that meal', () async {
    await repo.addFood(meal('a'));
    await repo.addFood(meal('b'));

    await repo.deleteFood(meal('a'));
    final stored = await repo.getDailyFoodLog(DateTime(2026, 11, 29));

    expect(stored.getOrElse((_) => []).map((f) => f.id), ['b']);
  });

  test('updateFood replaces the matching meal', () async {
    await repo.addFood(meal('a', calories: 100));
    await repo.addFood(meal('b', calories: 200));

    await repo.updateFood(meal('a', calories: 400));
    final stored = (await repo.getDailyFoodLog(
      DateTime(2026, 11, 29),
    )).getOrElse((_) => []);

    expect(stored.firstWhere((f) => f.id == 'a').calories, 400);
    expect(stored.firstWhere((f) => f.id == 'b').calories, 200);
  });

  test('getWeeklyCalories returns seven daily totals ending today', () async {
    final now = DateTime.now();
    await repo.addFood(meal('a', calories: 100, at: now));
    await repo.addFood(meal('b', calories: 200, at: now));
    await repo.addFood(
      meal('c', calories: 50, at: now.subtract(const Duration(days: 1))),
    );

    final weekly = (await repo.getWeeklyCalories(
      endDate: now,
    )).getOrElse((_) => []);

    expect(weekly, hasLength(7));
    expect(weekly.last, 300);
    expect(weekly[5], 50);
    expect(weekly.take(5), everyElement(0));
  });

  test('detectFoodFromImage returns the remote result', () async {
    final dir = Directory.systemTemp.createTempSync('cal_repo_test');
    final image = File('${dir.path}/meal.jpg')..writeAsBytesSync([1, 2, 3]);

    final result = await repo.detectFoodFromImage(image);

    final food = result.getOrElse((_) => meal('fallback'));
    expect(food.name, 'Toast');
    expect(food.calories, 80);
    dir.deleteSync(recursive: true);
  });
}

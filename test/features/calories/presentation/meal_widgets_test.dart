import 'package:cached_network_image/cached_network_image.dart';
import 'package:cal_scanner/features/calories/data/models/food_model.dart';
import 'package:cal_scanner/features/calories/domain/entities/food.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/meal_list.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/meal_list_item.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Food meal({String? imageUrl}) => Food(
      id: '1', name: 'egg', calories: 70, protein: 6, carbs: 0, fat: 5,
      quantity: 100, imageUrl: imageUrl, timestamp: DateTime(2026, 4, 30, 9),
    );

Widget wrap(Widget child) => ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (_, _) => MaterialApp(home: Scaffold(body: child)),
    );

void main() {
  testWidgets('meal row shows a cached network image when imageUrl is set',
      (tester) async {
    await tester.pumpWidget(wrap(MealListItem(
      meal: meal(imageUrl: 'https://example.com/egg.png'),
      timeAgo: 'now',
    )));
    expect(find.byType(CachedNetworkImage), findsOneWidget);
  });

  testWidgets('meal row has no image widget without imageUrl', (tester) async {
    await tester.pumpWidget(
      wrap(MealListItem(meal: meal(), timeAgo: 'now')),
    );
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('empty meal list shows the SVG plate icon', (tester) async {
    await tester.pumpWidget(wrap(const MealList(meals: [])));
    expect(find.byType(SvgPicture), findsOneWidget);
  });

  test('FoodModel JSON round trip (generated serializer)', () {
    final model = FoodModel.fromDomain(meal(imageUrl: 'https://x/y.png'));
    final back = FoodModel.fromJson(model.toJson());
    expect(back.name, 'egg');
    expect(back.calories, 70);
    expect(back.imageUrl, 'https://x/y.png');
    expect(back.timestamp, DateTime(2026, 4, 30, 9));
  });

  test('FoodModel reads integer numbers as doubles', () {
    final m = FoodModel.fromJson({
      'id': 'a', 'name': 'rice', 'calories': 200, 'protein': 4, 'carbs': 40,
      'fat': 1, 'quantity': 100, 'timestamp': '2026-04-30T09:00:00.000',
    });
    expect(m.calories, 200.0);
    expect(m.imageUrl, isNull);
  });
}

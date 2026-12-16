import 'package:cal_scanner/core/di/service_locator.dart';
import 'package:cal_scanner/core/security/api_key_store.dart';
import 'package:cal_scanner/core/security/secret_storage.dart';
import 'package:cal_scanner/features/calories/domain/entities/food.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/food_edit_form.dart';
import 'package:cal_scanner/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Layout smoke tests: the two new screens at a small phone size, where an
/// overflowing column would be a real bug and a test failure.
void main() {
  setUp(() async {
    await sl.reset();
    sl.registerSingleton<ApiKeyStore>(ApiKeyStore(InMemorySecretStorage()));
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<void> useScreen(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget wrap(Widget child) => ScreenUtilInit(
    designSize: const Size(360, 690),
    builder: (_, _) => MaterialApp(home: child),
  );

  testWidgets('settings fits a 320x568 phone with a key saved', (tester) async {
    await sl<ApiKeyStore>().save('gsk_1234567890abcdef');
    await useScreen(tester, const Size(320, 568));

    await tester.pumpWidget(wrap(const SettingsScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('the edit form fits a 320x568 phone with a long name', (
    tester,
  ) async {
    await useScreen(tester, const Size(320, 568));

    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              FoodEditForm(
                initial: Food(
                  id: '1',
                  name: 'Grilled chicken shawarma plate with garlic sauce',
                  calories: 780,
                  protein: 52,
                  carbs: 61,
                  fat: 33,
                  quantity: 420,
                  timestamp: DateTime(2026, 12, 15),
                ),
                submitLabel: 'Add to log',
                onSubmit: (_) {},
                onCancel: () {},
                cancelLabel: 'Discard this scan',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Add to log'), findsOneWidget);
  });
}

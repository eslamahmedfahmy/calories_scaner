import 'package:cal_scanner/core/di/service_locator.dart';
import 'package:cal_scanner/core/security/api_key_store.dart';
import 'package:cal_scanner/core/security/secret_storage.dart';
import 'package:cal_scanner/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late ApiKeyStore store;

  setUp(() async {
    store = ApiKeyStore(InMemorySecretStorage());
    await sl.reset();
    sl.registerSingleton<ApiKeyStore>(store);
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<void> pumpSettings(WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (_, _) => const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('says there is no key yet', (tester) async {
    await pumpSettings(tester);

    expect(find.text('Not set'), findsOneWidget);
    expect(find.text('Save key'), findsOneWidget);
    expect(find.text('Remove key'), findsNothing);
  });

  testWidgets('saving a key stores it and shows it masked', (tester) async {
    await pumpSettings(tester);

    await tester.enterText(find.byType(TextField), 'gsk_1234567890abcdef');
    await tester.tap(find.text('Save key'));
    await tester.pumpAndSettle();

    expect(await store.read(), 'gsk_1234567890abcdef');
    expect(find.text('Saved'), findsOneWidget);
    expect(find.textContaining('gsk_…cdef'), findsOneWidget);
    expect(find.text('Key saved.'), findsOneWidget);
  });

  testWidgets('removing the key asks first, then clears it', (tester) async {
    await store.save('gsk_1234567890abcdef');
    await pumpSettings(tester);

    await tester.tap(find.text('Remove key'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(await store.hasKey(), isFalse);
    expect(find.text('Not set'), findsOneWidget);
  });

  testWidgets('an empty save is refused with a reason', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Save key'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Paste a key first'), findsOneWidget);
    expect(await store.hasKey(), isFalse);
  });
}

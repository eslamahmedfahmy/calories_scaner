import 'package:cal_scanner/app_widgets/textFields/custom_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget wrap(Widget child) => ScreenUtilInit(
  designSize: const Size(360, 690),
  minTextAdapt: true,
  builder: (_, _) => MaterialApp(home: Scaffold(body: child)),
);

void main() {
  testWidgets('shows its hint and reports typed text', (tester) async {
    final controller = TextEditingController();
    String? changed;

    await tester.pumpWidget(
      wrap(
        CustomTextField(
          controller: controller,
          hintText: 'Search food',
          onChanged: (value) => changed = value,
        ),
      ),
    );

    expect(find.text('Search food'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'apple');

    expect(changed, 'apple');
  });

  testWidgets('masks the text and the eye toggles it', (tester) async {
    final controller = TextEditingController();

    await tester.pumpWidget(
      wrap(
        CustomTextField(
          controller: controller,
          hintText: 'Password',
          isPassword: true,
        ),
      ),
    );

    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isTrue,
    );

    await tester.tap(find.byType(IconButton));
    await tester.pump();

    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isFalse,
    );
  });
}

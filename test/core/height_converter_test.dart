import 'package:cal_scanner/core/utils/height_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feet and inches convert to centimetres', () {
    expect(feetInchesToCm(5, 0), closeTo(152.4, 0.01));
    expect(feetInchesToCm(5, 7), closeTo(170.18, 0.01));
    expect(feetInchesToCm(6, 11), closeTo(210.82, 0.01));
  });

  test('ten inches stays ten inches, not one', () {
    // The old code packed the picker into the double 5.10, which read back as
    // 5 ft 1 in: 154.9 cm for someone who is 177.8 cm tall.
    expect(feetInchesToCm(5, 10), closeTo(177.8, 0.01));
    expect(feetInchesToCm(5, 10), isNot(closeTo(154.94, 0.5)));
  });
}

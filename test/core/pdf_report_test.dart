import 'package:cal_scanner/core/utils/pdf_report.dart';
import 'package:cal_scanner/features/calories/domain/entities/food.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateTime(2026, 4, 30);
  final egg = Food(
    id: '1', name: 'Egg', calories: 70, protein: 6, carbs: 0, fat: 5,
    quantity: 100, timestamp: DateTime(2026, 4, 30, 9, 5),
  );

  test('file name carries the date', () {
    expect(PdfReport.fileName(day), 'cal-ai-2026-04-30.pdf');
  });

  test('builds a valid PDF for a day with meals', () async {
    final bytes = await PdfReport.buildDaily(day: day, meals: [egg]);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(500));
  });

  test('builds a valid PDF for an empty day', () async {
    final bytes = await PdfReport.buildDaily(day: day, meals: const []);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}

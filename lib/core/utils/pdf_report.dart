import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/calories/domain/entities/food.dart';

/// Builds a one-day PDF report: totals first, then one row per meal.
class PdfReport {
  PdfReport._();

  static String fileName(DateTime day) {
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    return 'cal-ai-${day.year}-$m-$d.pdf';
  }

  static Future<Uint8List> buildDaily({
    required DateTime day,
    required List<Food> meals,
  }) async {
    double sum(double Function(Food f) pick) =>
        meals.fold<double>(0, (a, f) => a + pick(f));

    final doc = pw.Document(title: 'Cal AI report', author: 'Cal AI');
    final dateText =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text('Cal AI daily report',
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text(dateText),
          pw.SizedBox(height: 16),
          pw.Text(
            'Total: ${sum((f) => f.calories).round()} kcal  |  '
            'Protein ${sum((f) => f.protein).round()} g  |  '
            'Carbs ${sum((f) => f.carbs).round()} g  |  '
            'Fat ${sum((f) => f.fat).round()} g',
          ),
          pw.SizedBox(height: 16),
          if (meals.isEmpty)
            pw.Text('No meals logged on this day.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Meal', 'Time', 'kcal', 'Protein', 'Carbs', 'Fat'],
              data: [
                for (final f in meals)
                  [
                    f.name,
                    '${f.timestamp.hour.toString().padLeft(2, '0')}:'
                        '${f.timestamp.minute.toString().padLeft(2, '0')}',
                    f.calories.round().toString(),
                    '${f.protein.round()} g',
                    '${f.carbs.round()} g',
                    '${f.fat.round()} g',
                  ],
              ],
            ),
          pw.SizedBox(height: 16),
          pw.Text('Values are AI estimates, not medical advice.',
              style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
    return doc.save();
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/widgets/hourly_intake_chart.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('HourlyIntakeChart edge cases', () {
    testWidgets('omits peak label when all 24 hours are zero', (tester) async {
      final empty = List.generate(
        24,
        (h) => HourlyAverage(hour: h, averageMl: 0, totalMl: 0, entryCount: 0),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HourlyIntakeChart(hourlyAverages: empty),
          ),
        ),
      );

      expect(find.text('Average intake by hour'), findsOneWidget);
      expect(find.textContaining('Peak'), findsNothing);
      expect(find.text('12a'), findsOneWidget);
      expect(find.text('12p'), findsOneWidget);
    });

    testWidgets('formats 12 AM, 12 PM, and afternoon peak hours accurately', (tester) async {
      final noonPeak = List.generate(
        24,
        (h) => HourlyAverage(
          hour: h,
          averageMl: h == 12 ? 600 : 0,
          totalMl: h == 12 ? 600 : 0,
          entryCount: h == 12 ? 2 : 0,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HourlyIntakeChart(hourlyAverages: noonPeak),
          ),
        ),
      );
      expect(find.text('Peak 12 PM (600 ml)'), findsOneWidget);
    });
  });
}

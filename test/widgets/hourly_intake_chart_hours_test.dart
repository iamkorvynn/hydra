import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/widgets/hourly_intake_chart.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('HourlyIntakeChart hour formatting', () {
    testWidgets('formats midnight peak as 12 AM and evening peak as PM', (tester) async {
      final midnight = List.generate(
        24,
        (h) => HourlyAverage(
          hour: h,
          averageMl: h == 0 ? 300 : 0,
          totalMl: h == 0 ? 300 : 0,
          entryCount: h == 0 ? 1 : 0,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HourlyIntakeChart(hourlyAverages: midnight),
          ),
        ),
      );
      expect(find.text('Peak 12 AM (300 ml)'), findsOneWidget);

      final evening = List.generate(
        24,
        (h) => HourlyAverage(
          hour: h,
          averageMl: h == 19 ? 500 : 0,
          totalMl: h == 19 ? 500 : 0,
          entryCount: h == 19 ? 1 : 0,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HourlyIntakeChart(hourlyAverages: evening),
          ),
        ),
      );
      expect(find.text('Peak 7 PM (500 ml)'), findsOneWidget);
    });
  });
}

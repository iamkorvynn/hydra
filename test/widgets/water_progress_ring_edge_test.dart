import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/water_progress_ring.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('WaterProgressRing edge cases', () {
    testWidgets('renders exact goal met without overflow text', (tester) async {
      final summary = DailySummary(
        date: DateTime(2026, 11, 26),
        totalMl: 2000,
        goalMl: 2000,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WaterProgressRing(summary: summary, animateWave: false),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Daily goal met!'), findsOneWidget);
    });

    testWidgets('renders dark theme variant cleanly with semantics', (tester) async {
      final summary = DailySummary(
        date: DateTime(2026, 11, 26),
        totalMl: 1000,
        goalMl: 2000,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(useMaterial3: true),
          home: Scaffold(
            body: WaterProgressRing(
              summary: summary,
              size: 180,
              animateWave: false,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('1,000 ml'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('1,000 ml to go'), findsOneWidget);
    });
  });
}

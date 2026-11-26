import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/water_progress_ring.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('WaterProgressRing', () {
    testWidgets('renders 0 ml and remaining goal when empty', (tester) async {
      final summary = DailySummary(
        date: DateTime(2026, 11, 26),
        totalMl: 0,
        goalMl: 2000,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: WaterProgressRing(summary: summary, animateWave: false),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('0 ml'), findsOneWidget);
      expect(find.text('of 2,000 ml'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('2,000 ml to go'), findsOneWidget);
    });

    testWidgets('renders goal met status when goal reached', (tester) async {
      final summary = DailySummary(
        date: DateTime(2026, 11, 26),
        totalMl: 2250,
        goalMl: 2000,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: WaterProgressRing(summary: summary, animateWave: false),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('2,250 ml'), findsOneWidget);
      expect(find.text('113%'), findsOneWidget);
      expect(find.text('Goal met • +250 ml extra'), findsOneWidget);
    });
  });
}

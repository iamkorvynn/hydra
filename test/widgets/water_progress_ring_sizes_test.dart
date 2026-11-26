import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/water_progress_ring.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('WaterProgressRing responsive sizing', () {
    for (final size in [140.0, 180.0, 228.0, 280.0]) {
      testWidgets('renders cleanly at size=$size without RenderFlex overflow', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: WaterProgressRing(
                  size: size,
                  animateWave: false,
                  summary: DailySummary(
                    date: DateTime(2026, 11, 26),
                    totalMl: 1250,
                    goalMl: 2000,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('1,250 ml'), findsOneWidget);
        expect(find.text('63%'), findsOneWidget);
      });
    }
  });
}

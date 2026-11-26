import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/widgets/best_days_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('BestDaysCard 5-row leaderboard', () {
    testWidgets('renders ranks 1 through 5 with accurate volumes', (tester) async {
      final days = List.generate(
        5,
        (i) => DailySummary(
          date: DateTime(2026, 11, 20 + i),
          totalMl: 2500 - i * 200,
          goalMl: 2000,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: BestDaysCard(bestDays: days)),
          ),
        ),
      );

      for (var rank = 1; rank <= 5; rank++) {
        expect(find.text('$rank'), findsOneWidget);
      }
      expect(find.text('2,500 ml'), findsOneWidget);
      expect(find.text('1,700 ml'), findsOneWidget);
    });
  });
}

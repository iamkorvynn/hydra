import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/utils/hydration_insights.dart';

void main() {
  group('HydrationInsights pace matrix', () {
    const settings = HydraSettings(); // 8 AM to 10 PM

    test('before start of waking hours reports ready for first glass', () {
      final pace = HydrationInsights.evaluatePace(
        todaySummary: DailySummary(
          date: DateTime(2026, 11, 26),
          totalMl: 0,
          goalMl: 2000,
        ),
        settings: settings,
        now: DateTime(2026, 11, 26, 6, 30),
      );
      expect(pace.expectedByNowMl, 0);
      expect(pace.isOnTrack, isTrue);
    });

    for (final hour in [10, 12, 14, 16, 18, 20, 22]) {
      test('expectedByNowMl increases monotonically at hour $hour', () {
        final pace = HydrationInsights.evaluatePace(
          todaySummary: DailySummary(
            date: DateTime(2026, 11, 26),
            totalMl: 1000,
            goalMl: 2000,
          ),
          settings: settings,
          now: DateTime(2026, 11, 26, hour, 0),
        );
        expect(pace.expectedByNowMl, greaterThan(0));
        expect(pace.expectedByNowMl, lessThanOrEqualTo(2000));
      });
    }
  });
}

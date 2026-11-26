import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/hydration_insights.dart';
import 'package:hydra/widgets/pace_banner_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PaceBannerCard', () {
    testWidgets('displays milestone label, target, and next reminder time', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PaceBannerCard(
              pace: const HydrationPace(
                expectedByNowMl: 1000,
                actualMl: 1200,
                isOnTrack: true,
                label: 'On track with your daily pace',
              ),
              nextReminderAt: DateTime(2026, 11, 26, 16, 0),
              milestoneLabel: '7-day streak!',
            ),
          ),
        ),
      );

      expect(find.text('7-day streak!'), findsOneWidget);
      expect(find.text('Target by now: 1,000 ml'), findsOneWidget);
      expect(find.byIcon(Icons.alarm_rounded), findsOneWidget);
    });

    testWidgets('displays Off badge when reminders are disabled', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PaceBannerCard(
              pace: HydrationPace(
                expectedByNowMl: 0,
                actualMl: 0,
                isOnTrack: true,
                label: 'Ready for your first glass',
              ),
            ),
          ),
        ),
      );

      expect(find.text('Ready for your first glass'), findsOneWidget);
      expect(find.text('Off'), findsOneWidget);
      expect(find.byIcon(Icons.alarm_off_rounded), findsOneWidget);
    });
  });
}

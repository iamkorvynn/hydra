import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:hydra/widgets/best_days_card.dart';
import 'package:hydra/widgets/empty_state_view.dart';
import 'package:hydra/widgets/hourly_intake_chart.dart';
import 'package:hydra/widgets/stat_card.dart';
import 'package:hydra/widgets/trend_badge_card.dart';
import 'package:hydra/widgets/weekly_bar_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Displays 7/30-day totals, averages, best day, trends, weekly bars, and hourly intake.
class PatternsScreen extends StatelessWidget {
  const PatternsScreen({
    super.key,
    required this.controller,
  });

  final HydraController controller;

  @override
  Widget build(BuildContext context) {
    final patterns = controller.patterns;
    final goalMl = controller.settings.dailyGoalMl;
    final bestDay = patterns.allTimeBestDay;
    final sevenDayBest = patterns.sevenDay.bestDay;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TrendBadgeCard(
            title: '7-day summary',
            stats: patterns.sevenDay,
            trend: patterns.sevenDayTrend,
          ),
          const SizedBox(height: 12),
          TrendBadgeCard(
            title: '30-day summary',
            stats: patterns.thirtyDay,
            trend: patterns.thirtyDayTrend,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.star_rounded,
                  accentColor: HydraColors.streakAmber,
                  label: 'Best day ever',
                  value: bestDay != null
                      ? HydraCalculator.formatMl(bestDay.totalMl)
                      : '0 ml',
                  subtitle: bestDay != null
                      ? HydraDateUtils.formatMonthDay(bestDay.date)
                      : 'No logs yet',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.bolt_rounded,
                  accentColor: HydraColors.tierMet,
                  label: '7-day peak',
                  value: sevenDayBest != null
                      ? HydraCalculator.formatMl(sevenDayBest.totalMl)
                      : '0 ml',
                  subtitle: sevenDayBest != null
                      ? HydraDateUtils.formatMonthDay(sevenDayBest.date)
                      : 'No logs yet',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.percent_rounded,
                  label: '30-day hit rate',
                  value: '${((patterns.thirtyDay.daysMet / 30) * 100).round()}%',
                  subtitle: '${patterns.thirtyDay.daysMet} of 30 days met',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.local_drink_outlined,
                  label: 'Logged entries',
                  value: '${controller.allEntries.length}',
                  subtitle: 'Total sessions recorded',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          WeeklyBarChart(
            series: patterns.weeklySeries,
            goalMl: goalMl,
          ),
          const SizedBox(height: 16),
          HourlyIntakeChart(hourlyAverages: patterns.hourlyAverages),
          const SizedBox(height: 16),
          BestDaysCard(bestDays: controller.topBestDays),
          if (controller.allEntries.isEmpty) ...[
            const SizedBox(height: 16),
            const EmptyStateView(
              icon: Icons.insights_rounded,
              title: 'No hydration patterns yet',
              subtitle:
                  'Charts and trends automatically populate as you log your water intake.',
            ),
          ],
        ],
      ),
    );
  }
}

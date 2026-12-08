import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/models/hydration_patterns.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/date_utils.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:hydra/widgets/best_days_card.dart';
import 'package:hydra/widgets/empty_state_view.dart';
import 'package:hydra/widgets/hourly_intake_chart.dart';
import 'package:hydra/widgets/monthly_heatmap_card.dart';
import 'package:hydra/widgets/stat_card.dart';
import 'package:hydra/widgets/trend_badge_card.dart';
import 'package:hydra/widgets/weekly_bar_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Displays monthly heatmap, 7/30-day averages, best day highlight, trends, and charts.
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
    final colorScheme = Theme.of(context).colorScheme;
    final sevenAvg = patterns.sevenDay.averageDailyMl.round();
    final thirtyAvg = patterns.thirtyDay.averageDailyMl.round();
    final thirtyPct = goalMl > 0 ? ((thirtyAvg / goalMl) * 100).round() : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Hydration Patterns', style: HydraTypography.pageTitle),
          const SizedBox(height: 3),
          Text(
            'Monthly consistency & intake trends',
            style: HydraTypography.pageSubtitle.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          MonthlyHeatmapCard(
            month: controller.now,
            goalMl: goalMl,
            summaryLookup: controller.summaryForDay,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.trending_up_rounded,
                  accentColor: HydraColors.oceanBlue,
                  label: '7-Day Average',
                  value: HydraCalculator.formatMl(sevenAvg),
                  subtitle: _trendSubtitle(patterns.sevenDayTrend),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.water_drop_outlined,
                  accentColor: colorScheme.primary,
                  label: '30-Day Average',
                  value: HydraCalculator.formatMl(thirtyAvg),
                  subtitle: '$thirtyPct% of daily goal',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _BestDayHighlightCard(bestDay: bestDay, goalMl: goalMl),
          const SizedBox(height: 14),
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

  String _trendSubtitle(HydrationTrend trend) {
    final pct = trend.deltaPercent.round();
    if (trend.direction == TrendDirection.up) {
      return '+$pct% vs prior week';
    }
    if (trend.direction == TrendDirection.down) {
      return '$pct% vs prior week';
    }
    return 'Steady vs prior week';
  }
}

class _BestDayHighlightCard extends StatelessWidget {
  const _BestDayHighlightCard({
    required this.bestDay,
    required this.goalMl,
  });

  final DailySummary? bestDay;
  final int goalMl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final pct = bestDay != null && goalMl > 0
        ? ((bestDay!.totalMl / goalMl) * 100).round()
        : 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark
            ? HydraColors.darkSurface
            : HydraColors.lightSurfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? HydraColors.oceanBlue.withValues(alpha: 0.35)
              : HydraColors.lightPrimaryFixedDim.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? HydraColors.oceanBlue : HydraColors.deepOcean,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.emoji_events_rounded,
              color: isDark ? Colors.white : const Color(0xFF91D7EE),
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Best Day',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  bestDay != null
                      ? '${HydraDateUtils.formatMonthDay(bestDay!.date)} · ${HydraCalculator.formatMl(bestDay!.totalMl)}'
                      : 'No peak recorded yet',
                  style: HydraTypography.sectionTitle.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 2),
                Text(
                  bestDay != null
                      ? '$pct% of daily goal'
                      : 'Log intake to unlock your highlight',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.water_drop_outlined,
            size: 28,
            color: colorScheme.primary.withValues(alpha: 0.25),
          ),
        ],
      ),
    );
  }
}

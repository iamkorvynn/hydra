import 'dart:math' as math;

import 'package:hydra/models/daily_summary.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/theme/hydra_typography.dart';
import 'package:hydra/utils/hydration_calculator.dart';
import 'package:material_ui/material_ui.dart';

/// Animated circular water-fill gauge showing today's intake vs daily goal.
class WaterProgressRing extends StatefulWidget {
  const WaterProgressRing({
    super.key,
    required this.summary,
    this.size = 228,
    this.animateWave = true,
  });

  final DailySummary summary;
  final double size;
  final bool animateWave;

  @override
  State<WaterProgressRing> createState() => _WaterProgressRingState();
}

class _WaterProgressRingState extends State<WaterProgressRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    if (widget.animateWave) {
      _waveController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant WaterProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animateWave != oldWidget.animateWave) {
      if (widget.animateWave) {
        _waveController.repeat();
      } else {
        _waveController.stop();
      }
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final summary = widget.summary;
    final targetProgress = summary.clampedProgress;
    final tierColor = HydraColors.colorForRatio(
      summary.progressRatio,
      brightness: colorScheme.brightness,
    );

    return Semantics(
      label:
          '${summary.totalMl} of ${summary.goalMl} milliliters consumed, ${summary.percentage} percent',
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: targetProgress),
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
          builder: (context, animatedProgress, _) {
            return AnimatedBuilder(
              animation: _waveController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _WaterRingPainter(
                    progress: animatedProgress,
                    wavePhase: _waveController.value * 2 * math.pi,
                    trackColor: colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.55),
                    ringColor: summary.isGoalMet
                        ? HydraColors.tierMet
                        : colorScheme.primary,
                    waterBackColor: tierColor.withValues(alpha: 0.22),
                    waterFrontColor: tierColor.withValues(alpha: 0.36),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: (summary.isGoalMet
                                        ? HydraColors.tierMet
                                        : colorScheme.primary)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${summary.percentage}%',
                                style: HydraTypography.chipLabel.copyWith(
                                  color: summary.isGoalMet
                                      ? HydraColors.tierMet
                                      : colorScheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              HydraCalculator.formatMl(summary.totalMl),
                              style: HydraTypography.ringValue.copyWith(
                                color: colorScheme.onSurface,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              'of ${HydraCalculator.formatMl(summary.goalMl)}',
                              style: HydraTypography.ringGoal.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              HydraCalculator.statusText(summary),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: summary.isGoalMet
                                        ? HydraColors.tierMet
                                        : colorScheme.secondary,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _WaterRingPainter extends CustomPainter {
  _WaterRingPainter({
    required this.progress,
    required this.wavePhase,
    required this.trackColor,
    required this.ringColor,
    required this.waterBackColor,
    required this.waterFrontColor,
  });

  final double progress;
  final double wavePhase;
  final Color trackColor;
  final Color ringColor;
  final Color waterBackColor;
  final Color waterFrontColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 14.0;
    final outerRadius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final innerRadius = outerRadius - strokeWidth / 2 - 4;

    // Inner water fill clipped to a circle.
    if (progress > 0.005) {
      final clipPath = Path()
        ..addOval(Rect.fromCircle(center: center, radius: innerRadius));
      canvas.save();
      canvas.clipPath(clipPath);

      final bottom = center.dy + innerRadius;
      final top = center.dy - innerRadius;
      final baseWaterY = bottom - (bottom - top) * progress;
      final amplitude = progress >= 0.99 ? 2.5 : 6.0;

      _drawWave(
        canvas: canvas,
        left: center.dx - innerRadius,
        right: center.dx + innerRadius,
        bottom: bottom + 4,
        baseY: baseWaterY,
        amplitude: amplitude,
        phase: wavePhase + math.pi * 0.8,
        color: waterBackColor,
      );
      _drawWave(
        canvas: canvas,
        left: center.dx - innerRadius,
        right: center.dx + innerRadius,
        bottom: bottom + 4,
        baseY: baseWaterY,
        amplitude: amplitude,
        phase: wavePhase,
        color: waterFrontColor,
      );
      canvas.restore();
    }

    // Track ring.
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, outerRadius, trackPaint);

    // Active progress arc.
    if (progress > 0) {
      final arcPaint = Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        arcPaint,
      );
    }
  }

  void _drawWave({
    required Canvas canvas,
    required double left,
    required double right,
    required double bottom,
    required double baseY,
    required double amplitude,
    required double phase,
    required Color color,
  }) {
    final width = right - left;
    final path = Path()..moveTo(left, bottom);
    const steps = 36;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = left + width * t;
      final y = baseY + math.sin(t * 2 * math.pi + phase) * amplitude;
      path.lineTo(x, y);
    }
    path
      ..lineTo(right, bottom)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _WaterRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.waterFrontColor != waterFrontColor;
  }
}

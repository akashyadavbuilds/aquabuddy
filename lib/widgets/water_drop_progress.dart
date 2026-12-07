// lib/widgets/water_drop_progress.dart
import 'package:flutter/material.dart';
import 'circular_progress_painter.dart';
import '../theme/app_theme.dart';
import '../utils/unit_converter.dart';

class WaterDropProgress extends StatelessWidget {
  final int consumedMl;
  final int goalMl;
  final bool isOz;
  final double size;

  const WaterDropProgress({
    super.key,
    required this.consumedMl,
    required this.goalMl,
    required this.isOz,
    this.size = 220,
  });

  @override
  Widget build(BuildContext context) {
    final targetProgress = goalMl > 0 ? consumedMl / goalMl : 0.0;
    final percent = (targetProgress * 100).clamp(0, 100).round();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;
    final trackColor =
        isDark ? AppColors.darkSurface : AppColors.primary.withAlpha(30);

    final consumedDisplay = UnitConverter.formatAmountRaw(consumedMl, isOz);
    final goalDisplay = UnitConverter.formatAmount(goalMl, isOz);
    final unitLabel = isOz ? 'oz' : 'ml';
    final goalMet = targetProgress >= 1.0;

    return Semantics(
      label:
          'Daily hydration progress: $consumedDisplay $unitLabel of $goalDisplay, $percent percent',
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: targetProgress.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (context, animatedProgress, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(size, size),
                  painter: CircularProgressPainter(
                    progress: animatedProgress,
                    trackColor: trackColor,
                    progressColor: goalMet ? AppColors.success : primaryColor,
                    strokeWidth: 16,
                  ),
                ),
                child!,
              ],
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.water_drop_rounded,
                color: goalMet ? AppColors.success : primaryColor,
                size: 32,
              ),
              const SizedBox(height: 4),
              Text(
                consumedDisplay,
                style: TextStyle(
                  fontSize: size * 0.13,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Text(
                unitLabel,
                style: TextStyle(
                  fontSize: size * 0.065,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface.withAlpha(140),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: size * 0.07,
                  fontWeight: FontWeight.w600,
                  color: goalMet ? AppColors.success : primaryColor,
                ),
              ),
              Text(
                'of $goalDisplay',
                style: TextStyle(
                  fontSize: size * 0.055,
                  color: Theme.of(context).colorScheme.onSurface.withAlpha(100),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

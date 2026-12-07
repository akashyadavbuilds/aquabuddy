// lib/screens/statistics/statistics_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/water_provider.dart';
import '../../providers/settings_provider.dart';
import '../../models/app_settings.dart';
import '../../theme/app_theme.dart';
import '../../utils/unit_converter.dart';
import '../../utils/date_utils.dart';
import '../../widgets/stat_card.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final waterProvider = context.watch<WaterProvider>();
    final settings = context.watch<SettingsProvider>().settings;
    final isOz = settings.unit == WaterUnit.oz;
    final goalMl = settings.dailyGoalMl;

    if (waterProvider.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final last7Days = AquaDateUtils.lastNDays(7);
    final last7Totals = waterProvider.last7DayTotals;
    final avgMl = waterProvider.averageDailyMl;
    final daysAchieved = waterProvider.daysGoalAchieved(goalMl);
    final streak = waterProvider.currentStreak(goalMl);
    final goalPercent = goalMl > 0 ? (avgMl / goalMl * 100).round() : 0;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 104),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '7-Day Overview',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),

            // Bar chart
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                child: last7Totals.every((t) => t == 0)
                    ? const _ChartEmptyState()
                    : _HydrationChart(
                        days: last7Days,
                        totals: last7Totals,
                        goalMl: goalMl,
                        isOz: isOz,
                        primaryColor: primaryColor,
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // Stats grid
            Text(
              'Summary',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                StatCard(
                  title: 'Daily Average',
                  value: UnitConverter.formatAmount(avgMl.round(), isOz),
                  subtitle: 'Active days (7d)',
                  icon: Icons.bar_chart_rounded,
                  iconColor: primaryColor,
                ),
                StatCard(
                  title: 'Goal Completion',
                  value: '$goalPercent%',
                  subtitle: 'Avg vs. daily goal',
                  icon: Icons.track_changes_rounded,
                  iconColor: AppColors.warning,
                ),
                StatCard(
                  title: 'Days Achieved',
                  value: '$daysAchieved / 7',
                  subtitle: 'Last 7 days',
                  icon: Icons.check_circle_rounded,
                  iconColor: AppColors.success,
                ),
                StatCard(
                  title: 'Current Streak',
                  value: '$streak ${streak == 1 ? "day" : "days"}',
                  subtitle: 'Consecutive goal days',
                  icon: Icons.local_fire_department_rounded,
                  iconColor: Colors.orange,
                ),
              ],
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _HydrationChart extends StatelessWidget {
  final List<DateTime> days;
  final List<int> totals;
  final int goalMl;
  final bool isOz;
  final Color primaryColor;

  const _HydrationChart({
    required this.days,
    required this.totals,
    required this.goalMl,
    required this.isOz,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = [
      ...totals.map((t) => t.toDouble()),
      goalMl.toDouble() * 1.2,
    ].reduce((a, b) => a > b ? a : b);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: maxValue,
          minY: 0,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) =>
                  isDark ? AppColors.darkSurface : AppColors.primary,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final dayLabel = AquaDateUtils.toShortDisplay(days[groupIndex]);
                final amount =
                    UnitConverter.formatAmount(totals[groupIndex], isOz);
                return BarTooltipItem(
                  '$dayLabel\n$amount',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(20),
              strokeWidth: 1,
            ),
            horizontalInterval: maxValue / 4,
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                interval: maxValue / 4,
                getTitlesWidget: (value, meta) {
                  final label = isOz
                      ? '${UnitConverter.mlToOzRounded(value)}oz'
                      : '${value.round()}ml';
                  return Text(
                    label,
                    style: TextStyle(
                      fontSize: 9,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withAlpha(120),
                    ),
                    textAlign: TextAlign.right,
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= days.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      AquaDateUtils.toChartDay(days[idx]),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withAlpha(160),
                      ),
                    ),
                  );
                },
              ),
            ),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          barGroups: List.generate(days.length, (i) {
            final total = totals[i].toDouble();
            final goalReached = totals[i] >= goalMl;
            final isToday = AquaDateUtils.isSameDay(days[i], DateTime.now());
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: total == 0 ? 0.0 : total,
                  color: goalReached
                      ? AppColors.success
                      : isToday
                          ? primaryColor
                          : primaryColor.withAlpha(isDark ? 180 : 160),
                  width: 22,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ],
            );
          }),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: goalMl.toDouble(),
                color: AppColors.warning.withAlpha(180),
                strokeWidth: 1.5,
                dashArray: [6, 4],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                  labelResolver: (line) =>
                      'Goal: ${UnitConverter.formatAmount(goalMl, isOz)}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartEmptyState extends StatelessWidget {
  const _ChartEmptyState();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(50),
            ),
            const SizedBox(height: 8),
            Text(
              'No data for the last 7 days.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withAlpha(100),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

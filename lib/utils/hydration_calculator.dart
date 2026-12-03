// lib/utils/hydration_calculator.dart
import '../models/water_entry.dart';
import 'date_utils.dart';

class HydrationCalculator {
  /// Total ml consumed for a given day.
  static int dailyTotalMl(List<WaterEntry> entries, DateTime day) {
    return entries
        .where((e) => AquaDateUtils.isSameDay(e.timestamp, day))
        .fold(0, (sum, e) => sum + e.amountMl);
  }

  /// Progress as a fraction 0.0–1.0 (can exceed 1.0).
  static double progress(int consumedMl, int goalMl) {
    if (goalMl <= 0) return 0;
    return consumedMl / goalMl;
  }

  /// Progress clamped to 0–100%.
  static int progressPercent(int consumedMl, int goalMl) {
    return (progress(consumedMl, goalMl) * 100).clamp(0, 100).round();
  }

  /// Remaining ml (0 if goal already reached).
  static int remainingMl(int consumedMl, int goalMl) {
    return (goalMl - consumedMl).clamp(0, goalMl);
  }

  /// Average daily intake over provided per-day totals (ignoring days with 0).
  static double averageDailyMl(List<int> dailyTotals) {
    final nonZero = dailyTotals.where((t) => t > 0).toList();
    if (nonZero.isEmpty) return 0;
    return nonZero.reduce((a, b) => a + b) / nonZero.length;
  }

  /// Number of days (from list) where goal was met.
  static int daysGoalAchieved(List<int> dailyTotals, int goalMl) {
    return dailyTotals.where((t) => t >= goalMl).length;
  }

  /// Current streak: consecutive days (ending today or yesterday) where goal met.
  static int currentStreak(Map<String, int> dailyTotalsMap, int goalMl) {
    final today = AquaDateUtils.startOfDay(DateTime.now());
    int streak = 0;
    DateTime current = today;

    // Check if today has an entry first; if not, start from yesterday.
    final todayKey = AquaDateUtils.toDayKey(today);
    final todayTotal = dailyTotalsMap[todayKey] ?? 0;
    if (todayTotal < goalMl) {
      current = today.subtract(const Duration(days: 1));
    }

    while (true) {
      final key = AquaDateUtils.toDayKey(current);
      final total = dailyTotalsMap[key] ?? 0;
      if (total >= goalMl) {
        streak++;
        current = current.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  /// Group entries by date key (yyyy-MM-dd), sorted newest first.
  static Map<String, List<WaterEntry>> groupByDate(List<WaterEntry> entries) {
    final map = <String, List<WaterEntry>>{};
    for (final entry in entries) {
      final key = AquaDateUtils.toDayKey(entry.timestamp);
      map.putIfAbsent(key, () => []).add(entry);
    }
    // Sort each group newest first
    for (final key in map.keys) {
      map[key]!.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }
    return map;
  }

  /// Per-day totals for the last 7 days (oldest to newest).
  static List<int> last7DayTotals(
    List<WaterEntry> entries,
    List<DateTime> days,
  ) {
    return days.map((d) => dailyTotalMl(entries, d)).toList();
  }
}

// test/hydration_calculator_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:aquabuddy/models/water_entry.dart';
import 'package:aquabuddy/utils/hydration_calculator.dart';
import 'package:aquabuddy/utils/date_utils.dart';

void main() {
  final today = DateTime.now();
  final yesterday = today.subtract(const Duration(days: 1));
  final twoDaysAgo = today.subtract(const Duration(days: 2));

  WaterEntry makeEntry(String id, int amountMl, DateTime timestamp) {
    return WaterEntry(id: id, amountMl: amountMl, timestamp: timestamp);
  }

  group('HydrationCalculator.dailyTotalMl', () {
    test('sums entries for the same day', () {
      final entries = [
        makeEntry('1', 250, today),
        makeEntry('2', 500, today),
        makeEntry('3', 100, yesterday),
      ];
      expect(HydrationCalculator.dailyTotalMl(entries, today), equals(750));
      expect(
          HydrationCalculator.dailyTotalMl(entries, yesterday), equals(100));
    });

    test('returns 0 for a day with no entries', () {
      final entries = [makeEntry('1', 250, yesterday)];
      expect(HydrationCalculator.dailyTotalMl(entries, today), equals(0));
    });

    test('returns 0 for empty list', () {
      expect(HydrationCalculator.dailyTotalMl([], today), equals(0));
    });
  });

  group('HydrationCalculator.progress', () {
    test('calculates correct fraction', () {
      expect(HydrationCalculator.progress(1000, 2000), equals(0.5));
      expect(HydrationCalculator.progress(2000, 2000), equals(1.0));
      expect(HydrationCalculator.progress(2500, 2000), equals(1.25));
    });

    test('returns 0 when goal is 0', () {
      expect(HydrationCalculator.progress(500, 0), equals(0.0));
    });
  });

  group('HydrationCalculator.progressPercent', () {
    test('returns percent clamped to 100', () {
      expect(HydrationCalculator.progressPercent(1000, 2000), equals(50));
      expect(HydrationCalculator.progressPercent(2000, 2000), equals(100));
      expect(HydrationCalculator.progressPercent(2500, 2000), equals(100));
      expect(HydrationCalculator.progressPercent(0, 2000), equals(0));
    });
  });

  group('HydrationCalculator.remainingMl', () {
    test('calculates remaining correctly', () {
      expect(HydrationCalculator.remainingMl(1500, 2000), equals(500));
      expect(HydrationCalculator.remainingMl(2000, 2000), equals(0));
      expect(HydrationCalculator.remainingMl(2500, 2000), equals(0));
      expect(HydrationCalculator.remainingMl(0, 2000), equals(2000));
    });
  });

  group('HydrationCalculator.averageDailyMl', () {
    test('calculates average ignoring zero days', () {
      expect(
        HydrationCalculator.averageDailyMl([1000, 0, 2000, 0, 1500]),
        closeTo(1500.0, 0.01),
      );
    });

    test('returns 0 when all days are zero', () {
      expect(HydrationCalculator.averageDailyMl([0, 0, 0]), equals(0.0));
    });

    test('returns 0 for empty list', () {
      expect(HydrationCalculator.averageDailyMl([]), equals(0.0));
    });
  });

  group('HydrationCalculator.daysGoalAchieved', () {
    test('counts days where total >= goal', () {
      expect(
        HydrationCalculator.daysGoalAchieved([1500, 2000, 2500, 0, 2000], 2000),
        equals(3),
      );
    });

    test('returns 0 when no day meets the goal', () {
      expect(
        HydrationCalculator.daysGoalAchieved([100, 200, 300], 2000),
        equals(0),
      );
    });
  });

  group('HydrationCalculator.currentStreak', () {
    test('calculates streak for consecutive days', () {
      final todayKey = AquaDateUtils.toDayKey(today);
      final yesterdayKey = AquaDateUtils.toDayKey(yesterday);
      final twoDaysKey = AquaDateUtils.toDayKey(twoDaysAgo);

      final map = {
        todayKey: 2000,
        yesterdayKey: 2500,
        twoDaysKey: 1800, // below goal
      };
      // streak ends at twoDaysAgo since < 2000
      expect(HydrationCalculator.currentStreak(map, 2000), equals(2));
    });

    test('returns 0 when today goal not met and yesterday not met', () {
      final todayKey = AquaDateUtils.toDayKey(today);
      final yesterdayKey = AquaDateUtils.toDayKey(yesterday);
      final map = {todayKey: 500, yesterdayKey: 500};
      expect(HydrationCalculator.currentStreak(map, 2000), equals(0));
    });

    test('returns 0 for empty map', () {
      expect(HydrationCalculator.currentStreak({}, 2000), equals(0));
    });
  });

  group('HydrationCalculator.groupByDate', () {
    test('groups entries by date key', () {
      final entries = [
        makeEntry('1', 250, today),
        makeEntry('2', 500, today),
        makeEntry('3', 100, yesterday),
      ];
      final grouped = HydrationCalculator.groupByDate(entries);
      expect(grouped.length, equals(2));
      expect(
        grouped[AquaDateUtils.toDayKey(today)]!.length,
        equals(2),
      );
      expect(
        grouped[AquaDateUtils.toDayKey(yesterday)]!.length,
        equals(1),
      );
    });

    test('returns empty map for empty entries', () {
      expect(HydrationCalculator.groupByDate([]), isEmpty);
    });
  });
}

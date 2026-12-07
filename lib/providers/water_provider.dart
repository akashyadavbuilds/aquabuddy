// lib/providers/water_provider.dart
import 'package:flutter/material.dart';
import '../models/water_entry.dart';
import '../repositories/water_repository.dart';
import '../utils/hydration_calculator.dart';
import '../utils/date_utils.dart';

class WaterProvider extends ChangeNotifier {
  final WaterRepository _repo;

  List<WaterEntry> _entries = [];
  bool _loading = true;
  String? _error;

  // For undo support
  WaterEntry? _lastDeleted;

  List<WaterEntry> get entries => List.unmodifiable(_entries);
  bool get loading => _loading;
  String? get error => _error;
  WaterEntry? get lastDeleted => _lastDeleted;

  WaterProvider({WaterRepository? repo})
      : _repo = repo ?? SqliteWaterRepository();

  Future<void> init() async {
    try {
      _entries = await _repo.getAllEntries();
      _loading = false;
      _error = null;
    } catch (e) {
      _loading = false;
      _error = 'Failed to load water records: $e';
    }
    notifyListeners();
  }

  // --- Today's data ---

  List<WaterEntry> get todayEntries {
    final today = DateTime.now();
    return _entries
        .where((e) => AquaDateUtils.isSameDay(e.timestamp, today))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  int get todayTotalMl =>
      HydrationCalculator.dailyTotalMl(_entries, DateTime.now());

  // --- CRUD ---

  Future<bool> addEntry(int amountMl) async {
    if (amountMl <= 0) return false;
    final entry = WaterEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      amountMl: amountMl,
      timestamp: DateTime.now(),
    );
    try {
      await _repo.insertEntry(entry);
      _entries.insert(0, entry);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to save entry: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEntry(String id) async {
    final idx = _entries.indexWhere((e) => e.id == id);
    if (idx == -1) return false;

    final entry = _entries[idx];
    _lastDeleted = entry;
    try {
      await _repo.deleteEntry(id);
      _entries.removeWhere((e) => e.id == id);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _lastDeleted = null;
      _error = 'Failed to delete entry: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> undoDelete() async {
    final entry = _lastDeleted;
    if (entry == null) return;
    _lastDeleted = null;
    try {
      await _repo.insertEntry(entry);
      _entries.add(entry);
      _entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _error = null;
    } catch (e) {
      _error = 'Failed to restore entry: $e';
    }
    notifyListeners();
  }

  // --- Statistics helpers ---

  Map<String, List<WaterEntry>> get groupedByDate =>
      HydrationCalculator.groupByDate(_entries);

  /// Sorted date keys (newest first).
  List<String> get sortedDateKeys {
    final keys = groupedByDate.keys.toList();
    keys.sort((a, b) => b.compareTo(a));
    return keys;
  }

  int dailyTotalForDate(DateTime day) =>
      HydrationCalculator.dailyTotalMl(_entries, day);

  List<int> get last7DayTotals {
    final days = AquaDateUtils.lastNDays(7);
    return HydrationCalculator.last7DayTotals(_entries, days);
  }

  double get averageDailyMl =>
      HydrationCalculator.averageDailyMl(last7DayTotals);

  int daysGoalAchieved(int goalMl) =>
      HydrationCalculator.daysGoalAchieved(last7DayTotals, goalMl);

  int currentStreak(int goalMl) {
    final allDayTotals = <String, int>{};
    for (final key in groupedByDate.keys) {
      final entries = groupedByDate[key]!;
      allDayTotals[key] = entries.fold(0, (sum, e) => sum + e.amountMl);
    }
    return HydrationCalculator.currentStreak(allDayTotals, goalMl);
  }
}

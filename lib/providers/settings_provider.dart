// lib/providers/settings_provider.dart
import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';
import '../services/notification_service.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repo;
  final NotificationService _notificationService;

  AppSettings _settings = const AppSettings();
  bool _loading = true;
  bool _notificationPermissionGranted = false;

  AppSettings get settings => _settings;
  bool get loading => _loading;
  bool get notificationPermissionGranted => _notificationPermissionGranted;

  SettingsProvider({
    SettingsRepository? repo,
    NotificationService? notificationService,
  })  : _repo = repo ?? SettingsRepository(),
        _notificationService =
            notificationService ?? NotificationService();

  Future<void> init() async {
    _settings = await _repo.load();
    _notificationPermissionGranted =
        await _notificationService.isPermissionGranted();
    _loading = false;
    notifyListeners();
  }

  Future<void> setDailyGoal(int goalMl) async {
    if (goalMl <= 0) return;
    _settings = _settings.copyWith(dailyGoalMl: goalMl);
    await _repo.save(_settings);
    notifyListeners();
  }

  Future<void> setUnit(WaterUnit unit) async {
    _settings = _settings.copyWith(unit: unit);
    await _repo.save(_settings);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await _repo.save(_settings);
    notifyListeners();
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    if (enabled && !_notificationPermissionGranted) {
      final granted = await _notificationService.requestPermission();
      _notificationPermissionGranted = granted;
      if (!granted) {
        notifyListeners();
        return;
      }
    }
    _settings = _settings.copyWith(remindersEnabled: enabled);
    await _repo.save(_settings);
    await _notificationService.scheduleReminders(_settings);
    notifyListeners();
  }

  Future<void> setReminderStartTime(TimeOfDay time) async {
    _settings = _settings.copyWith(reminderStartTime: time);
    await _repo.save(_settings);
    if (_settings.remindersEnabled) {
      await _notificationService.scheduleReminders(_settings);
    }
    notifyListeners();
  }

  Future<void> setReminderEndTime(TimeOfDay time) async {
    _settings = _settings.copyWith(reminderEndTime: time);
    await _repo.save(_settings);
    if (_settings.remindersEnabled) {
      await _notificationService.scheduleReminders(_settings);
    }
    notifyListeners();
  }

  Future<void> setReminderInterval(ReminderInterval interval) async {
    _settings = _settings.copyWith(reminderInterval: interval);
    await _repo.save(_settings);
    if (_settings.remindersEnabled) {
      await _notificationService.scheduleReminders(_settings);
    }
    notifyListeners();
  }

  Future<void> refreshPermissionStatus() async {
    _notificationPermissionGranted =
        await _notificationService.isPermissionGranted();
    notifyListeners();
  }
}

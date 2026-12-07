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
  String? _lastError;
  int _scheduleGeneration = 0;

  AppSettings get settings => _settings;
  bool get loading => _loading;
  bool get notificationPermissionGranted => _notificationPermissionGranted;
  String? get lastError => _lastError;

  SettingsProvider({
    SettingsRepository? repo,
    NotificationService? notificationService,
  })  : _repo = repo ?? SettingsRepository(),
        _notificationService = notificationService ?? NotificationService();

  Future<void> init() async {
    _settings = await _repo.load();
    try {
      _notificationPermissionGranted =
          await _notificationService.isPermissionGranted();
    } catch (_) {
      _notificationPermissionGranted = false;
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> _persistSettings(AppSettings snapshot) async {
    try {
      await _repo.save(snapshot);
      _lastError = null;
    } catch (e) {
      _lastError = 'Could not save settings: $e';
      notifyListeners();
    }
  }

  Future<void> _rescheduleReminders(AppSettings snapshot) async {
    final generation = ++_scheduleGeneration;
    try {
      // Yield briefly so back-to-back updates coalesce to the latest snapshot.
      await Future<void>.delayed(Duration.zero);
      if (generation != _scheduleGeneration) return;
      await _notificationService.scheduleReminders(snapshot);
      _lastError = null;
    } catch (e) {
      if (generation != _scheduleGeneration) return;
      _lastError = 'Failed to update reminder schedule: $e';
      notifyListeners();
    }
  }

  Future<void> setDailyGoal(int goalMl) async {
    if (goalMl <= 0) return;
    _settings = _settings.copyWith(dailyGoalMl: goalMl);
    notifyListeners();
    await _persistSettings(_settings);
  }

  Future<void> setUnit(WaterUnit unit) async {
    if (_settings.unit == unit) return;
    _settings = _settings.copyWith(unit: unit);
    notifyListeners();
    await _persistSettings(_settings);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
    await _persistSettings(_settings);
  }

  Future<bool> setRemindersEnabled(bool enabled) async {
    if (enabled && !_notificationPermissionGranted) {
      final granted = await _notificationService.requestPermission();
      _notificationPermissionGranted = granted;
      if (!granted) {
        _settings = _settings.copyWith(remindersEnabled: false);
        notifyListeners();
        await _persistSettings(_settings);
        return false;
      }
    }
    _settings = _settings.copyWith(remindersEnabled: enabled);
    notifyListeners();
    await _persistSettings(_settings);
    await _rescheduleReminders(_settings);
    return true;
  }

  Future<void> setReminderStartTime(TimeOfDay time) async {
    _settings = _settings.copyWith(reminderStartTime: time);
    notifyListeners();
    await _persistSettings(_settings);
    if (_settings.remindersEnabled) {
      await _rescheduleReminders(_settings);
    }
  }

  Future<void> setReminderEndTime(TimeOfDay time) async {
    _settings = _settings.copyWith(reminderEndTime: time);
    notifyListeners();
    await _persistSettings(_settings);
    if (_settings.remindersEnabled) {
      await _rescheduleReminders(_settings);
    }
  }

  Future<void> setReminderInterval(ReminderInterval interval) async {
    if (_settings.reminderInterval == interval) return;
    _settings = _settings.copyWith(reminderInterval: interval);
    notifyListeners();
    await _persistSettings(_settings);
    if (_settings.remindersEnabled) {
      await _rescheduleReminders(_settings);
    }
  }

  Future<void> setReminderSound(ReminderSound sound) async {
    if (_settings.reminderSound == sound) return;
    _settings = _settings.copyWith(reminderSound: sound);
    notifyListeners();
    await _persistSettings(_settings);
    if (_settings.remindersEnabled) {
      await _rescheduleReminders(_settings);
    }
  }

  Future<void> previewReminderVoice([ReminderSound? sound]) async {
    await _notificationService.previewSound(sound ?? _settings.reminderSound);
  }

  Future<bool> sendTestReminder() async {
    final ok = await _notificationService
        .showTestNotification(_settings.reminderSound);
    await refreshPermissionStatus();
    return ok;
  }

  Future<bool> requestNotificationPermission() async {
    final granted = await _notificationService.requestPermission();
    _notificationPermissionGranted = granted;
    notifyListeners();
    return granted;
  }

  Future<void> refreshPermissionStatus() async {
    try {
      final granted = await _notificationService.isPermissionGranted();
      if (granted != _notificationPermissionGranted) {
        _notificationPermissionGranted = granted;
        notifyListeners();
      }
    } catch (_) {}
  }
}

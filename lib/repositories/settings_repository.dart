// lib/repositories/settings_repository.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  static const _keyDailyGoal = 'daily_goal_ml';
  static const _keyUnit = 'unit';
  static const _keyThemeMode = 'theme_mode';
  static const _keyRemindersEnabled = 'reminders_enabled';
  static const _keyReminderStartHour = 'reminder_start_hour';
  static const _keyReminderStartMin = 'reminder_start_min';
  static const _keyReminderEndHour = 'reminder_end_hour';
  static const _keyReminderEndMin = 'reminder_end_min';
  static const _keyReminderInterval = 'reminder_interval';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      dailyGoalMl: prefs.getInt(_keyDailyGoal) ?? 2000,
      unit: WaterUnit.values[prefs.getInt(_keyUnit) ?? 0],
      themeMode: ThemeMode.values[prefs.getInt(_keyThemeMode) ?? 0],
      remindersEnabled: prefs.getBool(_keyRemindersEnabled) ?? false,
      reminderStartTime: TimeOfDay(
        hour: prefs.getInt(_keyReminderStartHour) ?? 8,
        minute: prefs.getInt(_keyReminderStartMin) ?? 0,
      ),
      reminderEndTime: TimeOfDay(
        hour: prefs.getInt(_keyReminderEndHour) ?? 22,
        minute: prefs.getInt(_keyReminderEndMin) ?? 0,
      ),
      reminderInterval: ReminderInterval.values[
          prefs.getInt(_keyReminderInterval) ??
              ReminderInterval.sixtyMin.index],
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyDailyGoal, settings.dailyGoalMl);
    await prefs.setInt(_keyUnit, settings.unit.index);
    await prefs.setInt(_keyThemeMode, settings.themeMode.index);
    await prefs.setBool(_keyRemindersEnabled, settings.remindersEnabled);
    await prefs.setInt(
        _keyReminderStartHour, settings.reminderStartTime.hour);
    await prefs.setInt(
        _keyReminderStartMin, settings.reminderStartTime.minute);
    await prefs.setInt(_keyReminderEndHour, settings.reminderEndTime.hour);
    await prefs.setInt(_keyReminderEndMin, settings.reminderEndTime.minute);
    await prefs.setInt(
        _keyReminderInterval, settings.reminderInterval.index);
  }
}

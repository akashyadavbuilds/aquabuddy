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
  static const _keyReminderSound = 'reminder_sound';

  int _safeIndex(int? index, int length, int fallback) {
    if (index == null || index < 0 || index >= length) return fallback;
    return index;
  }

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final goal = prefs.getInt(_keyDailyGoal) ?? 2000;
    return AppSettings(
      dailyGoalMl: goal > 0 ? goal : 2000,
      unit: WaterUnit.values[
          _safeIndex(prefs.getInt(_keyUnit), WaterUnit.values.length, 0)],
      themeMode: ThemeMode.values[
          _safeIndex(prefs.getInt(_keyThemeMode), ThemeMode.values.length, 0)],
      remindersEnabled: prefs.getBool(_keyRemindersEnabled) ?? false,
      reminderStartTime: TimeOfDay(
        hour: (prefs.getInt(_keyReminderStartHour) ?? 8).clamp(0, 23),
        minute: (prefs.getInt(_keyReminderStartMin) ?? 0).clamp(0, 59),
      ),
      reminderEndTime: TimeOfDay(
        hour: (prefs.getInt(_keyReminderEndHour) ?? 22).clamp(0, 23),
        minute: (prefs.getInt(_keyReminderEndMin) ?? 0).clamp(0, 59),
      ),
      reminderInterval: ReminderInterval.values[_safeIndex(
        prefs.getInt(_keyReminderInterval),
        ReminderInterval.values.length,
        ReminderInterval.sixtyMin.index,
      )],
      reminderSound: ReminderSound.values[_safeIndex(
        prefs.getInt(_keyReminderSound),
        ReminderSound.values.length,
        ReminderSound.voiceFriendly.index,
      )],
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyDailyGoal, settings.dailyGoalMl);
    await prefs.setInt(_keyUnit, settings.unit.index);
    await prefs.setInt(_keyThemeMode, settings.themeMode.index);
    await prefs.setBool(_keyRemindersEnabled, settings.remindersEnabled);
    await prefs.setInt(_keyReminderStartHour, settings.reminderStartTime.hour);
    await prefs.setInt(_keyReminderStartMin, settings.reminderStartTime.minute);
    await prefs.setInt(_keyReminderEndHour, settings.reminderEndTime.hour);
    await prefs.setInt(_keyReminderEndMin, settings.reminderEndTime.minute);
    await prefs.setInt(_keyReminderInterval, settings.reminderInterval.index);
    await prefs.setInt(_keyReminderSound, settings.reminderSound.index);
  }
}

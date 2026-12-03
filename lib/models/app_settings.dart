// lib/models/app_settings.dart
import 'package:flutter/material.dart';

enum WaterUnit { ml, oz }

enum ReminderInterval { thirtyMin, sixtyMin, ninetyMin, twoHours }

extension WaterUnitExtension on WaterUnit {
  String get label => this == WaterUnit.ml ? 'ml' : 'oz';

  String get fullLabel =>
      this == WaterUnit.ml ? 'Millilitres (ml)' : 'US Fluid Ounces (oz)';
}

extension ReminderIntervalExtension on ReminderInterval {
  int get minutes {
    switch (this) {
      case ReminderInterval.thirtyMin:
        return 30;
      case ReminderInterval.sixtyMin:
        return 60;
      case ReminderInterval.ninetyMin:
        return 90;
      case ReminderInterval.twoHours:
        return 120;
    }
  }

  String get label {
    switch (this) {
      case ReminderInterval.thirtyMin:
        return 'Every 30 minutes';
      case ReminderInterval.sixtyMin:
        return 'Every hour';
      case ReminderInterval.ninetyMin:
        return 'Every 90 minutes';
      case ReminderInterval.twoHours:
        return 'Every 2 hours';
    }
  }
}

class AppSettings {
  final int dailyGoalMl;
  final WaterUnit unit;
  final ThemeMode themeMode;
  final bool remindersEnabled;
  final TimeOfDay reminderStartTime;
  final TimeOfDay reminderEndTime;
  final ReminderInterval reminderInterval;

  const AppSettings({
    this.dailyGoalMl = 2000,
    this.unit = WaterUnit.ml,
    this.themeMode = ThemeMode.system,
    this.remindersEnabled = false,
    this.reminderStartTime = const TimeOfDay(hour: 8, minute: 0),
    this.reminderEndTime = const TimeOfDay(hour: 22, minute: 0),
    this.reminderInterval = ReminderInterval.sixtyMin,
  });

  AppSettings copyWith({
    int? dailyGoalMl,
    WaterUnit? unit,
    ThemeMode? themeMode,
    bool? remindersEnabled,
    TimeOfDay? reminderStartTime,
    TimeOfDay? reminderEndTime,
    ReminderInterval? reminderInterval,
  }) {
    return AppSettings(
      dailyGoalMl: dailyGoalMl ?? this.dailyGoalMl,
      unit: unit ?? this.unit,
      themeMode: themeMode ?? this.themeMode,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderStartTime: reminderStartTime ?? this.reminderStartTime,
      reminderEndTime: reminderEndTime ?? this.reminderEndTime,
      reminderInterval: reminderInterval ?? this.reminderInterval,
    );
  }
}

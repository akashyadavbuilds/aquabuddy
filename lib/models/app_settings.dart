// lib/models/app_settings.dart
import 'package:flutter/material.dart';

enum WaterUnit { ml, oz }

enum ReminderInterval { thirtyMin, sixtyMin, ninetyMin, twoHours }

enum ReminderSound {
  voiceFriendly,
  voiceGentle,
  waterChime,
  systemDefault,
}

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

extension ReminderSoundExtension on ReminderSound {
  String get label {
    switch (this) {
      case ReminderSound.voiceFriendly:
        return 'Friendly Voice';
      case ReminderSound.voiceGentle:
        return 'Calm Voice';
      case ReminderSound.waterChime:
        return 'Water Chime';
      case ReminderSound.systemDefault:
        return 'System Default';
    }
  }

  String get description {
    switch (this) {
      case ReminderSound.voiceFriendly:
        return '"Time to drink water! Stay hydrated with AquaBuddy."';
      case ReminderSound.voiceGentle:
        return '"Gentle reminder from AquaBuddy. Take a sip of water now."';
      case ReminderSound.waterChime:
        return 'Soft water droplet chime';
      case ReminderSound.systemDefault:
        return 'Phone default notification tone';
    }
  }

  String? get rawResourceName {
    switch (this) {
      case ReminderSound.voiceFriendly:
        return 'voice_hydrate';
      case ReminderSound.voiceGentle:
        return 'voice_gentle';
      case ReminderSound.waterChime:
        return 'water_chime';
      case ReminderSound.systemDefault:
        return null;
    }
  }

  /// Distinct Android NotificationChannel ID per sound so changing sound in
  /// Settings takes effect immediately on Android 8+.
  String get channelId {
    switch (this) {
      case ReminderSound.voiceFriendly:
        return 'aquabuddy_voice_friendly_v2';
      case ReminderSound.voiceGentle:
        return 'aquabuddy_voice_gentle_v2';
      case ReminderSound.waterChime:
        return 'aquabuddy_water_chime_v2';
      case ReminderSound.systemDefault:
        return 'aquabuddy_system_default_v2';
    }
  }

  String get channelName => 'Hydration Reminders ($label)';
}

class AppSettings {
  final int dailyGoalMl;
  final WaterUnit unit;
  final ThemeMode themeMode;
  final bool remindersEnabled;
  final TimeOfDay reminderStartTime;
  final TimeOfDay reminderEndTime;
  final ReminderInterval reminderInterval;
  final ReminderSound reminderSound;

  const AppSettings({
    this.dailyGoalMl = 2000,
    this.unit = WaterUnit.ml,
    this.themeMode = ThemeMode.system,
    this.remindersEnabled = false,
    this.reminderStartTime = const TimeOfDay(hour: 8, minute: 0),
    this.reminderEndTime = const TimeOfDay(hour: 22, minute: 0),
    this.reminderInterval = ReminderInterval.sixtyMin,
    this.reminderSound = ReminderSound.voiceFriendly,
  });

  bool get isReminderWindowValid {
    final startMinutes = reminderStartTime.hour * 60 + reminderStartTime.minute;
    final endMinutes = reminderEndTime.hour * 60 + reminderEndTime.minute;
    return startMinutes < endMinutes;
  }

  AppSettings copyWith({
    int? dailyGoalMl,
    WaterUnit? unit,
    ThemeMode? themeMode,
    bool? remindersEnabled,
    TimeOfDay? reminderStartTime,
    TimeOfDay? reminderEndTime,
    ReminderInterval? reminderInterval,
    ReminderSound? reminderSound,
  }) {
    return AppSettings(
      dailyGoalMl: dailyGoalMl ?? this.dailyGoalMl,
      unit: unit ?? this.unit,
      themeMode: themeMode ?? this.themeMode,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderStartTime: reminderStartTime ?? this.reminderStartTime,
      reminderEndTime: reminderEndTime ?? this.reminderEndTime,
      reminderInterval: reminderInterval ?? this.reminderInterval,
      reminderSound: reminderSound ?? this.reminderSound,
    );
  }
}

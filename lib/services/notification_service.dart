// lib/services/notification_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/app_settings.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const MethodChannel _audioChannel =
      MethodChannel('com.codingja.aquabuddy/audio');

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const String _channelDesc =
      'Periodic reminders to drink water throughout the day.';

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    await _configureLocalTimeZone();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  Future<void> _configureLocalTimeZone() async {
    try {
      final tzName =
          await _audioChannel.invokeMethod<String>('getLocalTimezone');
      if (tzName != null && tzName.isNotEmpty) {
        tz.setLocalLocation(tz.getLocation(tzName));
        return;
      }
    } catch (e) {
      debugPrint('Timezone channel fallback: $e');
    }

    // Offset-based offline fallback when platform channel is unavailable.
    final nowOffsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
    for (final location in tz.timeZoneDatabase.locations.values) {
      if (location.currentTimeZone.offset == nowOffsetMs) {
        tz.setLocalLocation(location);
        return;
      }
    }
    tz.setLocalLocation(tz.UTC);
  }

  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }
    return false;
  }

  Future<bool> isPermissionGranted() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.areNotificationsEnabled();
      return granted ?? false;
    }
    return false;
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  NotificationDetails _buildDetails(ReminderSound sound) {
    final rawName = sound.rawResourceName;
    final androidDetails = AndroidNotificationDetails(
      sound.channelId,
      sound.channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      sound:
          rawName != null ? RawResourceAndroidNotificationSound(rawName) : null,
      audioAttributesUsage: AudioAttributesUsage.notification,
    );
    return NotificationDetails(android: androidDetails);
  }

  Future<void> previewSound(ReminderSound sound) async {
    try {
      await _audioChannel.invokeMethod<bool>(
        'playRawSound',
        {'name': sound.rawResourceName},
      );
    } catch (e) {
      debugPrint('Audio preview error: $e');
    }
  }

  Future<void> stopPreview() async {
    try {
      await _audioChannel.invokeMethod<bool>('stopSound');
    } catch (_) {}
  }

  Future<bool> showTestNotification(ReminderSound sound) async {
    if (!_initialized) {
      await initialize();
    }
    var granted = await isPermissionGranted();
    if (!granted) {
      granted = await requestPermission();
    }
    if (!granted) return false;

    final details = _buildDetails(sound);
    await _plugin.show(
      9999,
      '💧 AquaBuddy Reminder',
      'Time to drink water! Stay hydrated with AquaBuddy.',
      details,
    );
    return true;
  }

  Future<void> scheduleReminders(AppSettings settings) async {
    if (!_initialized) {
      await initialize();
    }
    await cancelAll();
    if (!settings.remindersEnabled) return;

    final permGranted = await isPermissionGranted();
    if (!permGranted) return;

    final startMinutes = settings.reminderStartTime.hour * 60 +
        settings.reminderStartTime.minute;
    final endMinutes =
        settings.reminderEndTime.hour * 60 + settings.reminderEndTime.minute;
    final intervalMinutes = settings.reminderInterval.minutes;

    if (startMinutes >= endMinutes) return;

    final details = _buildDetails(settings.reminderSound);
    final now = DateTime.now();

    int id = 0;
    // Schedule up to 60 notifications across the next 7 days.
    for (int dayOffset = 0; dayOffset < 7 && id < 60; dayOffset++) {
      for (int minutes = startMinutes;
          minutes < endMinutes && id < 60;
          minutes += intervalMinutes) {
        final hour = minutes ~/ 60;
        final minute = minutes % 60;
        final scheduled = DateTime(
          now.year,
          now.month,
          now.day + dayOffset,
          hour,
          minute,
        );
        // Skip times in the past
        if (scheduled.isBefore(now.add(const Duration(minutes: 1)))) {
          continue;
        }

        final tzScheduled = tz.TZDateTime.from(scheduled, tz.local);

        await _plugin.zonedSchedule(
          id++,
          '💧 Time to Hydrate!',
          "Don't forget to drink water and stay healthy.",
          tzScheduled,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }
}

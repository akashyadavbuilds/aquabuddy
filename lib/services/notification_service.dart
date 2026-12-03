// lib/services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import '../models/app_settings.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const String _channelId = 'aquabuddy_reminders';
  static const String _channelName = 'Hydration Reminders';
  static const String _channelDesc =
      'Periodic reminders to drink water throughout the day.';

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    // Use UTC as fallback; actual device local time will be used via TZDateTime.now
    tz.setLocalLocation(tz.UTC);

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);
    _initialized = true;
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

  Future<void> scheduleReminders(AppSettings settings) async {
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

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
    );
    const details = NotificationDetails(android: androidDetails);

    final now = DateTime.now();

    int id = 0;
    // Schedule 7 days worth, up to 60 notifications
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

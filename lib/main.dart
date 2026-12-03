import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/water_provider.dart';
import 'providers/settings_provider.dart';
import 'repositories/water_repository.dart';
import 'repositories/settings_repository.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'screens/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('FLUTTER ERROR: ${details.exceptionAsString()}');
  };

  final notificationService = NotificationService();

  try {
    await notificationService.initialize();
    debugPrint('Notification initialized successfully');
  } catch (e, stack) {
    debugPrint('NOTIFICATION ERROR: $e');
    debugPrintStack(stackTrace: stack);
  }

  try {
    final waterRepo = SqliteWaterRepository();
    final settingsRepo = SettingsRepository();

    final settingsProvider = SettingsProvider(
      repo: settingsRepo,
      notificationService: notificationService,
    );

    await settingsProvider.init();

    if (settingsProvider.settings.remindersEnabled) {
      try {
        await notificationService.scheduleReminders(
          settingsProvider.settings,
        );
      } catch (e) {
        debugPrint('REMINDER ERROR: $e');
      }
    }

    final waterProvider = WaterProvider(repo: waterRepo);
    await waterProvider.init();

    debugPrint('Providers initialized successfully');

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settingsProvider),
          ChangeNotifierProvider.value(value: waterProvider),
        ],
        child: const AquaBuddyApp(),
      ),
    );
  } catch (e, stack) {
    debugPrint('APP INITIALIZATION ERROR: $e');
    debugPrintStack(stackTrace: stack);

    runApp(
      InitializationErrorApp(error: e.toString()),
    );
  }
}

class AquaBuddyApp extends StatelessWidget {
  const AquaBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;

    return MaterialApp(
      title: 'AquaBuddy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: settings.themeMode,
      home: const AppShell(),
    );
  }
}

class InitializationErrorApp extends StatelessWidget {
  final String error;

  const InitializationErrorApp({
    super.key,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 55,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                const Text(
                  'AquaBuddy Initialization Failed',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SelectableText(error),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/*
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/water_provider.dart';
import 'providers/settings_provider.dart';
import 'repositories/water_repository.dart';
import 'repositories/settings_repository.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'screens/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification service
  final notificationService = NotificationService();
  await notificationService.initialize();

  // Initialize repositories and providers
  final waterRepo = SqliteWaterRepository();
  final settingsRepo = SettingsRepository();

  final settingsProvider = SettingsProvider(
    repo: settingsRepo,
    notificationService: notificationService,
  );
  await settingsProvider.init();

  // Schedule notifications if enabled
  if (settingsProvider.settings.remindersEnabled) {
    await notificationService.scheduleReminders(settingsProvider.settings);
  }

  final waterProvider = WaterProvider(repo: waterRepo);
  await waterProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: waterProvider),
      ],
      child: const AquaBuddyApp(),
    ),
  );
}

class AquaBuddyApp extends StatelessWidget {
  const AquaBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    return MaterialApp(
      title: 'Aqua Buddy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: settings.themeMode,
      home: const AppShell(),
    );
  }
}
*/

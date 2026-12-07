// lib/screens/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/app_settings.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/toast_helper.dart';
import '../../utils/unit_converter.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  static const String _appVersion = '1.2.0';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<SettingsProvider>().refreshPermissionStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;
    final isOz = settings.unit == WaterUnit.oz;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 104),
        children: [
          if (settingsProvider.lastError != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withAlpha(80)),
              ),
              child: Text(
                settingsProvider.lastError!,
                style: const TextStyle(fontSize: 12, color: Colors.red),
              ),
            ),
          ],

          // Measurement
          const _SectionHeader(title: 'Measurement'),
          _SettingsCard(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _LeadingIcon(
                          icon: Icons.straighten_rounded,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Display Unit',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                'Updates home, history & charts immediately',
                                style: TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<WaterUnit>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment<WaterUnit>(
                            value: WaterUnit.ml,
                            label: Text('Millilitres (ml)'),
                          ),
                          ButtonSegment<WaterUnit>(
                            value: WaterUnit.oz,
                            label: Text('Fluid Oz (oz)'),
                          ),
                        ],
                        selected: {settings.unit},
                        onSelectionChanged: (selection) {
                          if (selection.isNotEmpty) {
                            settingsProvider.setUnit(selection.first);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              _GoalTile(
                goalMl: settings.dailyGoalMl,
                isOz: isOz,
                onTap: () => _showGoalDialog(context, settings, isOz),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Appearance
          const _SectionHeader(title: 'Appearance'),
          _SettingsCard(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _LeadingIcon(
                          icon: Icons.palette_outlined,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 14),
                        const Text(
                          'Theme',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            label: Text('System'),
                            icon: Icon(Icons.brightness_auto_rounded, size: 16),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            label: Text('Light'),
                            icon: Icon(Icons.light_mode_rounded, size: 16),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                            icon: Icon(Icons.dark_mode_rounded, size: 16),
                          ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (selection) {
                          if (selection.isNotEmpty) {
                            settingsProvider.setThemeMode(selection.first);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Reminders & Voice
          const _SectionHeader(title: 'Reminders & Voice'),
          _SettingsCard(
            children: [
              SwitchListTile(
                secondary: _LeadingIcon(
                  icon: Icons.notifications_outlined,
                  color: primaryColor,
                ),
                title: const Text(
                  'Hydration Reminders',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  settingsProvider.notificationPermissionGranted
                      ? (settings.remindersEnabled
                          ? 'Active • ${settings.reminderInterval.label}'
                          : 'Paused')
                      : 'Notification permission required',
                  style: TextStyle(
                    fontSize: 12,
                    color: settingsProvider.notificationPermissionGranted
                        ? (settings.remindersEnabled
                            ? AppColors.success
                            : Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withAlpha(140))
                        : Colors.orange,
                  ),
                ),
                value: settings.remindersEnabled,
                onChanged: (val) async {
                  final ok = await settingsProvider.setRemindersEnabled(val);
                  if (!context.mounted) return;
                  if (val && !ok) {
                    ToastHelper.showMessage(
                      context,
                      'Please allow notification permission to enable reminders.',
                      isError: true,
                    );
                  }
                },
              ),
              if (!settingsProvider.notificationPermissionGranted) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Grant notification permission so AquaBuddy can remind you to drink water.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withAlpha(150),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.tonal(
                        onPressed: () async {
                          final granted = await settingsProvider
                              .requestNotificationPermission();
                          if (!context.mounted) return;
                          ToastHelper.showMessage(
                            context,
                            granted
                                ? 'Notification permission granted!'
                                : 'Permission denied. Enable it in System Settings.',
                            isSuccess: granted,
                            isError: !granted,
                          );
                        },
                        child: const Text('Allow'),
                      ),
                    ],
                  ),
                ),
              ],
              if (settings.remindersEnabled) ...[
                const Divider(height: 1),
                _TimeTile(
                  title: 'Start Time',
                  time: settings.reminderStartTime,
                  icon: Icons.wb_sunny_outlined,
                  onTap: () => _pickTime(
                    context,
                    settings.reminderStartTime,
                    (t) => settingsProvider.setReminderStartTime(t),
                  ),
                ),
                const Divider(height: 1),
                _TimeTile(
                  title: 'End Time',
                  time: settings.reminderEndTime,
                  icon: Icons.nightlight_outlined,
                  onTap: () => _pickTime(
                    context,
                    settings.reminderEndTime,
                    (t) => settingsProvider.setReminderEndTime(t),
                  ),
                ),
                if (!settings.isReminderWindowValid) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Text(
                      'Start time must be earlier than end time for reminders to schedule.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red.shade400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                const Divider(height: 1),
                _OptionTile(
                  title: 'Reminder Interval',
                  subtitle: settings.reminderInterval.label,
                  icon: Icons.timer_outlined,
                  onTap: () =>
                      _showIntervalPicker(context, settings.reminderInterval),
                ),
              ],
              const Divider(height: 1),
              ListTile(
                leading: _LeadingIcon(
                  icon: Icons.record_voice_over_rounded,
                  color: primaryColor,
                ),
                title: const Text(
                  'Reminder Voice & Sound',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  settings.reminderSound.label,
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.volume_up_rounded,
                        color: primaryColor,
                        size: 20,
                      ),
                      tooltip: 'Preview reminder voice',
                      onPressed: () => settingsProvider.previewReminderVoice(),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 20),
                  ],
                ),
                onTap: () => _showVoicePicker(context, settings.reminderSound),
              ),
              const Divider(height: 1),
              ListTile(
                leading: _LeadingIcon(
                  icon: Icons.notifications_active_outlined,
                  color: primaryColor,
                ),
                title: const Text(
                  'Send Test Notification',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  'Hear "${settings.reminderSound.label}" as a live alert',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.play_arrow_rounded, size: 22),
                onTap: () async {
                  final sent = await settingsProvider.sendTestReminder();
                  if (!context.mounted) return;
                  ToastHelper.showMessage(
                    context,
                    sent
                        ? 'Test reminder sent (${settings.reminderSound.label})!'
                        : 'Grant notification permission to test reminders.',
                    isSuccess: sent,
                    isError: !sent,
                  );
                },
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'Note: Android battery optimization or Doze mode may delay background reminders on some devices. Reminders reschedule automatically when you open the app.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color:
                        Theme.of(context).colorScheme.onSurface.withAlpha(130),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // About
          const _SectionHeader(title: 'About'),
          _SettingsCard(
            children: [
              const _InfoTile(
                title: 'App Name',
                value: 'AquaBuddy',
                icon: Icons.water_drop_outlined,
              ),
              const Divider(height: 1),
              const _InfoTile(
                title: 'Version',
                value: _appVersion,
                icon: Icons.info_outline_rounded,
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '⚕️ Disclaimer: Water intake goals shown in this app are customizable for general wellness tracking and do not constitute medical advice. Consult a healthcare professional for personalised hydration guidance.',
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        Theme.of(context).colorScheme.onSurface.withAlpha(130),
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '🔒 Privacy: AquaBuddy works 100% offline. No personal data is collected or transmitted to any server.',
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        Theme.of(context).colorScheme.onSurface.withAlpha(130),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _showIntervalPicker(BuildContext context, ReminderInterval current) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _PickerSheet<ReminderInterval>(
        title: 'Reminder Interval',
        options: ReminderInterval.values
            .map((i) => _Option(label: i.label, value: i))
            .toList(),
        selected: current,
        onSelect: (i) =>
            context.read<SettingsProvider>().setReminderInterval(i),
      ),
    );
  }

  void _showVoicePicker(BuildContext context, ReminderSound current) {
    final settingsProvider = context.read<SettingsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Text(
                  'Reminder Voice & Sound',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 8),
              ...ReminderSound.values.map(
                (sound) => ListTile(
                  leading: Icon(
                    sound == ReminderSound.voiceFriendly ||
                            sound == ReminderSound.voiceGentle
                        ? Icons.record_voice_over_rounded
                        : sound == ReminderSound.waterChime
                            ? Icons.water_drop_rounded
                            : Icons.notifications_rounded,
                    color: sound == current ? primaryColor : null,
                  ),
                  title: Text(
                    sound.label,
                    style: TextStyle(
                      fontWeight:
                          sound == current ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  subtitle: Text(
                    sound.description,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.play_circle_outline_rounded,
                          color: primaryColor,
                        ),
                        tooltip: 'Preview ${sound.label}',
                        onPressed: () =>
                            settingsProvider.previewReminderVoice(sound),
                      ),
                      if (sound == current)
                        Icon(Icons.check_rounded, color: primaryColor),
                    ],
                  ),
                  onTap: () {
                    settingsProvider.setReminderSound(sound);
                    settingsProvider.previewReminderVoice(sound);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    TimeOfDay initial,
    void Function(TimeOfDay) onPicked,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null && mounted) {
      onPicked(picked);
    }
  }

  void _showGoalDialog(BuildContext context, AppSettings settings, bool isOz) {
    final unit = isOz ? 'oz' : 'ml';
    final currentDisplay = isOz
        ? UnitConverter.mlToOzRounded(settings.dailyGoalMl.toDouble())
            .toString()
        : settings.dailyGoalMl.toString();
    final controller = TextEditingController(text: currentDisplay);
    final formKey = GlobalKey<FormState>();
    final presetsMl = [1500, 2000, 2500, 3000];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Daily Goal'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Goal in $unit',
                  suffixText: unit,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter a value';
                  final d = double.tryParse(v);
                  if (d == null || d <= 0) {
                    return 'Enter a valid positive amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: presetsMl.map((ml) {
                  final label = UnitConverter.formatAmount(ml, isOz);
                  return ActionChip(
                    label: Text(label, style: const TextStyle(fontSize: 12)),
                    onPressed: () {
                      controller.text = UnitConverter.formatAmountRaw(ml, isOz);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final amountMl =
                  UnitConverter.parseTwoMl(controller.text, isOz) ??
                      settings.dailyGoalMl;
              context.read<SettingsProvider>().setDailyGoal(amountMl);
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.secondary
              : AppColors.primary,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: children,
      ),
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _LeadingIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _OptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;
    return ListTile(
      leading: _LeadingIcon(icon: icon, color: primaryColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }
}

class _GoalTile extends StatelessWidget {
  final int goalMl;
  final bool isOz;
  final VoidCallback onTap;

  const _GoalTile({
    required this.goalMl,
    required this.isOz,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;
    return ListTile(
      leading: _LeadingIcon(icon: Icons.flag_rounded, color: primaryColor),
      title: const Text('Daily Goal',
          style: TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(
        UnitConverter.formatAmount(goalMl, isOz),
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }
}

class _TimeTile extends StatelessWidget {
  final String title;
  final TimeOfDay time;
  final IconData icon;
  final VoidCallback onTap;

  const _TimeTile({
    required this.title,
    required this.time,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;
    final timeStr = time.format(context);
    return ListTile(
      leading: _LeadingIcon(icon: icon, color: primaryColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(timeStr, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _InfoTile({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;
    return ListTile(
      leading: _LeadingIcon(icon: icon, color: primaryColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Text(
        value,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withAlpha(160),
          fontSize: 13,
        ),
      ),
    );
  }
}

class _Option<T> {
  final String label;
  final T value;
  const _Option({required this.label, required this.value});
}

class _PickerSheet<T> extends StatelessWidget {
  final String title;
  final List<_Option<T>> options;
  final T selected;
  final void Function(T) onSelect;

  const _PickerSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Text(
                title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            ...options.map(
              (opt) => ListTile(
                title: Text(opt.label),
                trailing: opt.value == selected
                    ? Icon(Icons.check_rounded, color: primaryColor)
                    : null,
                onTap: () {
                  onSelect(opt.value);
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

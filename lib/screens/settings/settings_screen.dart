// lib/screens/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../models/app_settings.dart';
import '../../theme/app_theme.dart';
import '../../utils/unit_converter.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;
    final isOz = settings.unit == WaterUnit.oz;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          // Units
          _SectionHeader(title: 'Measurement'),
          _SettingsCard(
            children: [
              _OptionTile(
                title: 'Display Unit',
                subtitle: settings.unit.fullLabel,
                icon: Icons.straighten_rounded,
                onTap: () => _showUnitPicker(context, settings.unit),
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
          _SectionHeader(title: 'Appearance'),
          _SettingsCard(
            children: [
              _OptionTile(
                title: 'Theme',
                subtitle: _themeName(settings.themeMode),
                icon: Icons.palette_outlined,
                onTap: () =>
                    _showThemePicker(context, settings.themeMode),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Reminders
          _SectionHeader(title: 'Reminders'),
          _SettingsCard(
            children: [
              SwitchListTile(
                secondary: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: (Theme.of(context).brightness == Brightness.dark
                            ? AppColors.secondary
                            : AppColors.primary)
                        .withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color:
                        Theme.of(context).brightness == Brightness.dark
                            ? AppColors.secondary
                            : AppColors.primary,
                    size: 20,
                  ),
                ),
                title: const Text(
                  'Hydration Reminders',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  settingsProvider.notificationPermissionGranted
                      ? 'Notifications enabled'
                      : 'Notification permission required',
                  style: TextStyle(
                    fontSize: 12,
                    color: settingsProvider.notificationPermissionGranted
                        ? AppColors.success
                        : Colors.orange,
                  ),
                ),
                value: settings.remindersEnabled,
                onChanged: (val) =>
                    settingsProvider.setRemindersEnabled(val),
              ),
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
                const Divider(height: 1),
                _OptionTile(
                  title: 'Reminder Interval',
                  subtitle: settings.reminderInterval.label,
                  icon: Icons.timer_outlined,
                  onTap: () => _showIntervalPicker(
                      context, settings.reminderInterval),
                ),
              ],
              if (!settingsProvider.notificationPermissionGranted) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'To receive reminders, grant notification permission in System Settings.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withAlpha(130),
                    ),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 20),

          // About
          _SectionHeader(title: 'About'),
          _SettingsCard(
            children: [
              _InfoTile(
                title: 'App Name',
                value: 'AquaBuddy',
                icon: Icons.water_drop_outlined,
              ),
              const Divider(height: 1),
              _InfoTile(
                title: 'Version',
                value: '1.0.0',
                icon: Icons.info_outline_rounded,
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '⚕️ Disclaimer: Water intake goals shown in this app are for general guidance only and do not constitute medical advice. Consult a healthcare professional for personalised hydration recommendations.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withAlpha(130),
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '🔒 Privacy: AquaBuddy works fully offline. No personal data is ever sent to any server.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withAlpha(130),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _themeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System default';
    }
  }

  void _showUnitPicker(BuildContext context, WaterUnit current) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _PickerSheet(
        title: 'Display Unit',
        options: WaterUnit.values
            .map((u) => _Option(label: u.fullLabel, value: u))
            .toList(),
        selected: current,
        onSelect: (u) =>
            context.read<SettingsProvider>().setUnit(u as WaterUnit),
      ),
    );
  }

  void _showThemePicker(BuildContext context, ThemeMode current) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _PickerSheet(
        title: 'Theme',
        options: [
          _Option(label: 'System default', value: ThemeMode.system),
          _Option(label: 'Light', value: ThemeMode.light),
          _Option(label: 'Dark', value: ThemeMode.dark),
        ],
        selected: current,
        onSelect: (m) =>
            context.read<SettingsProvider>().setThemeMode(m as ThemeMode),
      ),
    );
  }

  void _showIntervalPicker(
      BuildContext context, ReminderInterval current) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _PickerSheet(
        title: 'Reminder Interval',
        options: ReminderInterval.values
            .map((i) => _Option(label: i.label, value: i))
            .toList(),
        selected: current,
        onSelect: (i) => context
            .read<SettingsProvider>()
            .setReminderInterval(i as ReminderInterval),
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
    if (picked != null) {
      onPicked(picked);
    }
  }

  void _showGoalDialog(
      BuildContext context, AppSettings settings, bool isOz) {
    final unit = isOz ? 'oz' : 'ml';
    final currentDisplay = isOz
        ? UnitConverter.mlToOzRounded(settings.dailyGoalMl.toDouble())
            .toString()
        : settings.dailyGoalMl.toString();
    final controller =
        TextEditingController(text: currentDisplay);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Daily Goal'),
        content: Form(
          key: formKey,
          child: TextFormField(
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
              if (d == null || d <= 0) return 'Enter a valid positive amount';
              return null;
            },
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
              final amountMl = UnitConverter.parseTwoMl(
                      controller.text, isOz) ??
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
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: primaryColor.withAlpha(30),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: primaryColor, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w500)),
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
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: primaryColor.withAlpha(30),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.flag_rounded, color: primaryColor, size: 20),
      ),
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
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: primaryColor.withAlpha(30),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: primaryColor, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w500)),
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
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: primaryColor.withAlpha(30),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: primaryColor, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w500)),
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

class _Option {
  final String label;
  final Object value;
  _Option({required this.label, required this.value});
}

class _PickerSheet extends StatelessWidget {
  final String title;
  final List<_Option> options;
  final Object selected;
  final void Function(Object) onSelect;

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
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Text(
                title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700),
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

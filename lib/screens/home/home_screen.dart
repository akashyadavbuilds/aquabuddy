// lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/water_provider.dart';
import '../../providers/settings_provider.dart';
import '../../models/app_settings.dart';
import '../../theme/app_theme.dart';
import '../../utils/unit_converter.dart';
import '../../utils/date_utils.dart';
import '../../utils/toast_helper.dart';
import '../../widgets/water_drop_progress.dart';
import '../../widgets/quick_add_button.dart';
import '../../widgets/entry_list_tile.dart';
import '../../widgets/add_water_dialog.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _addWater(BuildContext context, int amountMl) async {
    final waterProvider = context.read<WaterProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final previousTotal = waterProvider.todayTotalMl;
    final ok = await waterProvider.addEntry(amountMl);
    if (!context.mounted) return;
    if (!ok) {
      ToastHelper.showMessage(
        context,
        waterProvider.error ?? 'Failed to log water intake.',
        isError: true,
      );
      return;
    }

    final goalMl = settingsProvider.settings.dailyGoalMl;
    final newTotal = waterProvider.todayTotalMl;
    if (newTotal >= goalMl && previousTotal < goalMl) {
      ToastHelper.showMessage(
        context,
        '🎉 Daily goal achieved! Great job staying hydrated!',
        isSuccess: true,
      );
    }
  }

  void _showCustomDialog(BuildContext context, bool isOz) {
    showDialog(
      context: context,
      builder: (_) => AddWaterDialog(
        isOz: isOz,
        onAdd: (ml) => _addWater(context, ml),
      ),
    );
  }

  Future<void> _deleteEntry(BuildContext context, String id) async {
    final waterProvider = context.read<WaterProvider>();
    final deleted = await waterProvider.deleteEntry(id);
    if (!context.mounted) return;
    if (!deleted) {
      ToastHelper.showMessage(
        context,
        waterProvider.error ?? 'Failed to delete entry.',
        isError: true,
      );
      return;
    }
    ToastHelper.showUndoDeleteToast(context, waterProvider);
  }

  @override
  Widget build(BuildContext context) {
    final waterProvider = context.watch<WaterProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;
    final isOz = settings.unit == WaterUnit.oz;
    final todayEntries = waterProvider.todayEntries;
    final totalMl = waterProvider.todayTotalMl;
    final goalMl = settings.dailyGoalMl;
    final remainingMl = (goalMl - totalMl).clamp(0, goalMl);
    final goalReached = totalMl >= goalMl;

    const quickAmounts = [150, 250, 500];

    return Scaffold(
      appBar: AppBar(
        title: const Text('AquaBuddy'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(
              Icons.water_drop,
              color: goalReached
                  ? AppColors.success
                  : (Theme.of(context).brightness == Brightness.dark
                      ? AppColors.secondary
                      : AppColors.primary),
            ),
          ),
        ],
      ),
      body: waterProvider.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => waterProvider.init(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (waterProvider.error != null) ...[
                      _ErrorBanner(
                        message: waterProvider.error!,
                        onRetry: () => waterProvider.init(),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Greeting
                    Text(
                      '${AquaDateUtils.friendlyGreeting()} 👋',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      AquaDateUtils.toDisplayDate(DateTime.now()),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withAlpha(140),
                          ),
                    ),
                    const SizedBox(height: 24),

                    // Progress Circle
                    Center(
                      child: WaterDropProgress(
                        consumedMl: totalMl,
                        goalMl: goalMl,
                        isOz: isOz,
                        size: 220,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Stats row
                    if (goalReached)
                      const _GoalAchievedBanner()
                    else
                      _StatsRow(
                        remainingMl: remainingMl,
                        isOz: isOz,
                        goalMl: goalMl,
                      ),

                    const SizedBox(height: 24),

                    // Quick add buttons
                    Text(
                      'Quick Add',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ...quickAmounts.map((ml) {
                          final label = UnitConverter.formatAmount(ml, isOz);
                          return QuickAddButton(
                            label: label,
                            onTap: () => _addWater(context, ml),
                          );
                        }),
                        QuickAddButton(
                          label: 'Custom',
                          onTap: () => _showCustomDialog(context, isOz),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // Recent entries
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Today's Log",
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (todayEntries.isNotEmpty)
                          Text(
                            UnitConverter.formatAmount(totalMl, isOz),
                            style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.secondary
                                  : AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    if (todayEntries.isEmpty)
                      const _EmptyState()
                    else
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: todayEntries
                                .take(5)
                                .map(
                                  (e) => EntryListTile(
                                    entry: e,
                                    isOz: isOz,
                                    onDelete: () => _deleteEntry(context, e.id),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),

                    if (todayEntries.length > 5)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Center(
                          child: Text(
                            '+${todayEntries.length - 5} more entries — see History',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withAlpha(130),
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: Colors.red),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int remainingMl;
  final bool isOz;
  final int goalMl;

  const _StatsRow({
    required this.remainingMl,
    required this.isOz,
    required this.goalMl,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: _InfoItem(
                label: 'Remaining',
                value: UnitConverter.formatAmount(remainingMl, isOz),
                icon: Icons.hourglass_bottom_rounded,
                color: AppColors.warning,
              ),
            ),
            Container(
              width: 1,
              height: 36,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(30),
            ),
            Expanded(
              child: _InfoItem(
                label: 'Daily Goal',
                value: UnitConverter.formatAmount(goalMl, isOz),
                icon: Icons.flag_rounded,
                color: primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _InfoItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurface.withAlpha(130),
          ),
        ),
      ],
    );
  }
}

class _GoalAchievedBanner extends StatelessWidget {
  const _GoalAchievedBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.success.withAlpha(30),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withAlpha(80)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_rounded, color: AppColors.success, size: 22),
          SizedBox(width: 10),
          Flexible(
            child: Text(
              "🎉 Daily goal achieved! You're well hydrated!",
              style: TextStyle(
                color: AppColors.success,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.water_drop_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(60),
            ),
            const SizedBox(height: 12),
            Text(
              'No water logged yet today.',
              style: TextStyle(
                fontSize: 15,
                color: Theme.of(context).colorScheme.onSurface.withAlpha(100),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap a quick-add button to get started!',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurface.withAlpha(70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

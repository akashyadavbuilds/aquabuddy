// lib/screens/history/history_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/water_provider.dart';
import '../../providers/settings_provider.dart';
import '../../models/app_settings.dart';
import '../../theme/app_theme.dart';
import '../../utils/unit_converter.dart';
import '../../utils/date_utils.dart';
import '../../widgets/entry_list_tile.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  void _deleteEntry(BuildContext context, String id) {
    context.read<WaterProvider>().deleteEntry(id).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Entry deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => context.read<WaterProvider>().undoDelete(),
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final waterProvider = context.watch<WaterProvider>();
    final settings = context.watch<SettingsProvider>().settings;
    final isOz = settings.unit == WaterUnit.oz;

    if (waterProvider.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final sortedKeys = waterProvider.sortedDateKeys;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
      ),
      body: sortedKeys.isEmpty
          ? _EmptyState()
          : ListView.builder(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              itemCount: sortedKeys.length,
              itemBuilder: (context, index) {
                final key = sortedKeys[index];
                final day = AquaDateUtils.fromDayKey(key);
                final entries = waterProvider.groupedByDate[key] ?? [];
                final dayTotal =
                    entries.fold(0, (sum, e) => sum + e.amountMl);
                final goalMl = settings.dailyGoalMl;
                final goalReached = dayTotal >= goalMl;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Date header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AquaDateUtils.isSameDay(day, DateTime.now())
                                ? 'Today'
                                : AquaDateUtils.isSameDay(
                                    day,
                                    DateTime.now()
                                        .subtract(const Duration(days: 1)),
                                  )
                                    ? 'Yesterday'
                                    : AquaDateUtils.toDisplayDate(day),
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withAlpha(160),
                                ),
                          ),
                          Row(
                            children: [
                              if (goalReached)
                                const Padding(
                                  padding: EdgeInsets.only(right: 6),
                                  child: Icon(
                                    Icons.check_circle,
                                    color: AppColors.success,
                                    size: 16,
                                  ),
                                ),
                              Text(
                                UnitConverter.formatAmount(dayTotal, isOz),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: goalReached
                                      ? AppColors.success
                                      : (Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.secondary
                                          : AppColors.primary),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          child: Column(
                            children: entries
                                .map(
                                  (e) => EntryListTile(
                                    entry: e,
                                    isOz: isOz,
                                    onDelete: () =>
                                        _deleteEntry(context, e.id),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_rounded,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withAlpha(50),
          ),
          const SizedBox(height: 16),
          Text(
            'No history yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withAlpha(100),
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking water on the Home tab.',
            style: TextStyle(
              fontSize: 13,
              color:
                  Theme.of(context).colorScheme.onSurface.withAlpha(70),
            ),
          ),
        ],
      ),
    );
  }
}

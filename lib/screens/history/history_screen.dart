// lib/screens/history/history_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/water_provider.dart';
import '../../providers/settings_provider.dart';
import '../../models/app_settings.dart';
import '../../theme/app_theme.dart';
import '../../utils/unit_converter.dart';
import '../../utils/date_utils.dart';
import '../../utils/toast_helper.dart';
import '../../widgets/entry_list_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime? _selectedDate;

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

  Future<void> _pickFilterDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = AquaDateUtils.startOfDay(picked);
      });
    }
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

    final allSortedKeys = waterProvider.sortedDateKeys;
    final filteredKeys = _selectedDate == null
        ? allSortedKeys
        : allSortedKeys
            .where((k) => k == AquaDateUtils.toDayKey(_selectedDate!))
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          if (_selectedDate != null)
            IconButton(
              icon: const Icon(Icons.filter_alt_off_rounded),
              tooltip: 'Show all dates',
              onPressed: () => setState(() => _selectedDate = null),
            ),
          IconButton(
            icon: const Icon(Icons.calendar_today_rounded),
            tooltip: 'Filter by date',
            onPressed: () => _pickFilterDate(context),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_selectedDate != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Row(
                children: [
                  InputChip(
                    avatar: const Icon(Icons.calendar_today_rounded, size: 16),
                    label: Text(AquaDateUtils.toDisplayDate(_selectedDate!)),
                    onDeleted: () => setState(() => _selectedDate = null),
                  ),
                ],
              ),
            ),
          Expanded(
            child: filteredKeys.isEmpty
                ? _EmptyState(selectedDate: _selectedDate)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 104),
                    itemCount: filteredKeys.length,
                    itemBuilder: (context, index) {
                      final key = filteredKeys[index];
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
                                          DateTime.now().subtract(
                                              const Duration(days: 1)),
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
                                      UnitConverter.formatAmount(
                                          dayTotal, isOz),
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
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final DateTime? selectedDate;
  const _EmptyState({this.selectedDate});

  @override
  Widget build(BuildContext context) {
    final hasFilter = selectedDate != null;
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 72),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasFilter ? Icons.event_busy_rounded : Icons.history_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(50),
            ),
            const SizedBox(height: 16),
            Text(
              hasFilter
                  ? 'No records on ${AquaDateUtils.toShortDisplay(selectedDate!)}'
                  : 'No history yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color:
                        Theme.of(context).colorScheme.onSurface.withAlpha(100),
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilter
                  ? 'Clear the date filter to view all entries.'
                  : 'Start tracking water on the Home tab.',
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

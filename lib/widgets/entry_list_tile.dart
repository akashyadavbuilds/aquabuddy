// lib/widgets/entry_list_tile.dart
import 'package:flutter/material.dart';
import '../models/water_entry.dart';
import '../theme/app_theme.dart';
import '../utils/unit_converter.dart';
import '../utils/date_utils.dart';

class EntryListTile extends StatelessWidget {
  final WaterEntry entry;
  final bool isOz;
  final VoidCallback? onDelete;
  final bool showDate;

  const EntryListTile({
    super.key,
    required this.entry,
    required this.isOz,
    this.onDelete,
    this.showDate = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: primaryColor.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.water_drop_outlined,
              color: primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  UnitConverter.formatAmount(entry.amountMl, isOz),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                Text(
                  showDate
                      ? '${AquaDateUtils.toShortDisplay(entry.timestamp)} at ${AquaDateUtils.toTimeDisplay(entry.timestamp)}'
                      : AquaDateUtils.toTimeDisplay(entry.timestamp),
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withAlpha(130),
                  ),
                ),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: Colors.red.withAlpha(180),
                size: 20,
              ),
              onPressed: onDelete,
              tooltip: 'Delete entry',
            ),
        ],
      ),
    );
  }
}

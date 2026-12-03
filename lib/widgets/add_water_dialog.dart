// lib/widgets/add_water_dialog.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/unit_converter.dart';

class AddWaterDialog extends StatefulWidget {
  final bool isOz;
  final void Function(int amountMl) onAdd;

  const AddWaterDialog({
    super.key,
    required this.isOz,
    required this.onAdd,
  });

  @override
  State<AddWaterDialog> createState() => _AddWaterDialogState();
}

class _AddWaterDialogState extends State<AddWaterDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    final amountMl = UnitConverter.parseTwoMl(
      _controller.text,
      widget.isOz,
    );
    if (amountMl == null || amountMl <= 0) {
      setState(() => _errorText = 'Enter a valid amount greater than 0');
      return;
    }
    widget.onAdd(amountMl);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.secondary : AppColors.primary;
    final unitLabel = widget.isOz ? 'oz' : 'ml';

    return AlertDialog(
      title: const Text('Add Custom Amount'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Amount in $unitLabel',
                suffixText: unitLabel,
                errorText: _errorText,
              ),
              onChanged: (_) => setState(() => _errorText = null),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an amount';
                }
                final v = double.tryParse(value.trim());
                if (v == null) return 'Enter a valid number';
                if (v <= 0) return 'Amount must be greater than 0';
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: primaryColor),
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

/// Simple dialog to set/update the monthly budget goal
/// (Key Feature: Budget Tracking).
class SetBudgetDialog extends StatefulWidget {
  final double currentBudget;
  final ValueChanged<double> onSave;

  const SetBudgetDialog({
    super.key,
    required this.currentBudget,
    required this.onSave,
  });

  @override
  State<SetBudgetDialog> createState() => _SetBudgetDialogState();
}

class _SetBudgetDialogState extends State<SetBudgetDialog> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentBudget > 0
          ? widget.currentBudget.toStringAsFixed(2)
          : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Monthly Budget'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Budget amount',
            prefixText: '\$ ',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            final parsed = double.tryParse(value ?? '');
            if (parsed == null || parsed < 0) return 'Enter a valid amount';
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            widget.onSave(double.parse(_controller.text));
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

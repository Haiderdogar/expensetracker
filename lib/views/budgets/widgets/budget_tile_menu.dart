import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../providers/budget_provider.dart';
import '../../../widgets/app_surfaces.dart';
import '../budgets_ui_providers.dart';

class BudgetTileMenu extends ConsumerWidget {
  const BudgetTileMenu({super.key, required this.progress});

  final BudgetProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      onSelected: (action) => _handleAction(context, ref, action),
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'edit',
          child: MenuAction(Icons.edit_outlined, 'Edit'),
        ),
        PopupMenuItem(
          value: 'delete',
          child: MenuAction(
            Icons.delete_outline_rounded,
            'Delete',
            destructive: true,
          ),
        ),
      ],
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    String action,
  ) async {
    if (action == 'edit') return _edit(context, ref);
    return _delete(context, ref);
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _EditBudgetDialog(
        categoryName: progress.categoryName,
        initialAmount: Formatters.amountInput(progress.budget.amount),
      ),
    );

    if (!context.mounted || result == null || result.isEmpty) return;

    final parsedAmount = double.tryParse(result);
    if (parsedAmount == null || !parsedAmount.isFinite || parsedAmount <= 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid positive number')),
        );
      }
      return;
    }

    try {
      await ref
          .read(budgetsProvider.notifier)
          .upsert(progress.budget.copyWith(amount: parsedAmount));
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Budget updated')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update: $error')));
      }
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmAction(
      context,
      title: 'Delete budget?',
      message:
          'Remove the limit for ${progress.categoryName}? Your transactions will stay in your history.',
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(budgetsProvider.notifier).delete(progress.budget.id);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Budget deleted')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to delete: $error')));
      }
    }
  }
}

class _EditBudgetDialog extends StatefulWidget {
  const _EditBudgetDialog({
    required this.categoryName,
    required this.initialAmount,
  });

  final String categoryName;
  final String initialAmount;

  @override
  State<_EditBudgetDialog> createState() => _EditBudgetDialogState();
}

class _EditBudgetDialogState extends State<_EditBudgetDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialAmount);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void submit() {
      if (_key.currentState!.validate()) {
        Navigator.of(context).pop(_controller.text.trim());
      }
    }

    return ActionDialog(
      icon: Icons.savings_outlined,
      title: 'Edit budget for ${widget.categoryName}',
      confirm: 'Save',
      onConfirm: submit,
      child: Form(
        key: _key,
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: TextFormField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => submit(),
            validator: (v) {
              final value = double.tryParse(v ?? '');
              return value == null || !value.isFinite || value <= 0
                  ? 'Enter an amount above zero'
                  : null;
            },
            decoration: const InputDecoration(
              labelText: 'Monthly limit',
              hintText: '0.00',
            ),
          ),
        ),
      ),
    );
  }

  final _key = GlobalKey<FormState>();
}

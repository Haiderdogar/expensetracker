import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/category_provider.dart';
import '../budgets_ui_providers.dart';

class AddBudgetAmountField extends ConsumerWidget {
  const AddBudgetAmountField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = ref.watch(currencySymbolProvider).value ?? '\$';
    final initialText = ref.watch(addBudgetAmountProvider);
    final id = ref.watch(addBudgetCategoryProvider);
    final category = ref
        .watch(expenseCategoriesProvider)
        .value
        ?.where((c) => c.id == id)
        .firstOrNull;
    return TextFormField(
      initialValue: initialText,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      style: Theme.of(context).textTheme.titleMedium,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (text) {
        final value = double.tryParse(text ?? '');
        return value == null || !value.isFinite || value <= 0
            ? 'Enter an amount above zero'
            : null;
      },
      decoration: InputDecoration(
        labelText: category == null
            ? 'Monthly limit'
            : '${category.name} limit',
        hintText: '0.00',
        prefixText: '$symbol ',
      ),
      onChanged: (v) =>
          ref.read(addBudgetAmountProvider.notifier).state = v.trim(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/category_utils.dart';
import '../../../models/category_model.dart';
import '../../../providers/budget_provider.dart';
import '../../../providers/category_provider.dart';
import '../../../widgets/category_badge.dart';
import '../budgets_ui_providers.dart';

class AddBudgetCategorySelector extends ConsumerWidget {
  const AddBudgetCategorySelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(expenseCategoriesProvider);
    final selectedCategory = ref.watch(addBudgetCategoryProvider);
    final selectedMonth = ref.watch(selectedBudgetMonthProvider);
    final budgetsAsync = ref.watch(monthBudgetProgressProvider(selectedMonth));

    return categories.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: LinearProgressIndicator(),
      ),
      error: (_, _) => TextButton(
        onPressed: () => ref.invalidate(expenseCategoriesProvider),
        child: const Text('Retry loading categories'),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const Text('No expense categories available.');
        }

        return budgetsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: LinearProgressIndicator(),
          ),
          error: (_, _) => TextButton(
            onPressed: () =>
                ref.invalidate(monthBudgetProgressProvider(selectedMonth)),
            child: const Text('Retry loading budgets'),
          ),
          data: (budgets) {
            final existingBudgetCategoryIds = budgets
                .map((budget) => budget.budget.categoryId)
                .toSet();
            final activeSelection =
                selectedCategory != null &&
                    !existingBudgetCategoryIds.contains(selectedCategory)
                ? selectedCategory
                : null;

            return _CategoryGrid(
              items: items,
              selectedCategory: activeSelection,
              existingBudgetCategoryIds: existingBudgetCategoryIds,

              onSelect: (categoryId, hasBudget) {
                ref.read(addBudgetCategoryProvider.notifier).state = hasBudget
                    ? null
                    : categoryId;
              },
            );
          },
        );
      },
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.items,
    required this.selectedCategory,
    required this.existingBudgetCategoryIds,

    required this.onSelect,
  });

  final List<CategoryModel> items;
  final String? selectedCategory;
  final Set<String> existingBudgetCategoryIds;

  final void Function(String categoryId, bool hasBudget) onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Category', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final item in items)
          Builder(
            builder: (context) {
              final taken = existingBudgetCategoryIds.contains(item.id);
              final selected = item.id == selectedCategory;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CategoryBadge(
                  color: categoryColorFromHex(item.color),
                  icon: categoryIconFromName(item.icon),
                  size: 38,
                ),
                title: Text(
                  item.name,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                selected: selected,
                enabled: !taken,
                trailing: taken
                    ? Text('Already set', style: theme.textTheme.bodySmall)
                    : Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                      ),
                onTap: () => onSelect(item.id, taken),
              );
            },
          ),
      ],
    );
  }
}

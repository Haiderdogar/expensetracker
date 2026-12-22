import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/category_utils.dart';
import '../../../models/category_model.dart';
import '../../../providers/category_provider.dart';
import '../../../widgets/app_surfaces.dart';
import '../../../widgets/category_badge.dart';
import '../transactions_ui_providers.dart';

/// A stateless filter bar that drives its search text and category filter
/// state entirely through Riverpod providers.
class TransactionFilter extends ConsumerWidget {
  const TransactionFilter({
    super.key,
    required this.selectedCategories,
    required this.onSearchChanged,
    required this.onCategorySelected,
  });

  final List<String>? selectedCategories;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<List<String>?> onCategorySelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final activeFilterCount = selectedCategories?.length ?? 0;
    final hasActiveFilters = activeFilterCount > 0;
    final compact =
        MediaQuery.sizeOf(context).width < 350 ||
        MediaQuery.textScalerOf(context).scale(14) > 18;
    void open() => showUnifiedCategoryFilterSheet(
      context: context,
      selectedCategories: selectedCategories,
      onSelected: onCategorySelected,
    );
    return Row(
      children: [
        Expanded(
          child: SearchBox(
            value: ref.watch(transactionSearchProvider),
            hint: 'Search activity',
            onChanged: onSearchChanged,
          ),
        ),
        const SizedBox(width: 10),
        if (compact)
          IconButton.filledTonal(
            onPressed: open,
            tooltip: 'Filter',
            icon: Badge.count(
              count: activeFilterCount,
              isLabelVisible: hasActiveFilters,
              child: const Icon(Icons.tune_rounded),
            ),
          )
        else
          TextButton.icon(
            onPressed: open,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 50),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              backgroundColor: hasActiveFilters
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              foregroundColor: hasActiveFilters
                  ? scheme.onPrimaryContainer
                  : scheme.onSurface,
            ),
            icon: const Icon(Icons.tune_rounded, size: 19),
            label: Text(
              hasActiveFilters ? 'Filter ($activeFilterCount)' : 'Filter',
            ),
          ),
      ],
    );
  }
}

Future<void> showUnifiedCategoryFilterSheet({
  required BuildContext context,
  required List<String>? selectedCategories,
  required ValueChanged<List<String>?> onSelected,
}) async {
  FocusScope.of(context).unfocus();
  final selected = await showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _UnifiedCategoryFilterSheet(initialSelected: selectedCategories),
  );
  if (selected == null || !context.mounted) return;
  onSelected(selected.isEmpty ? null : selected);
}

class _UnifiedCategoryFilterSheet extends ConsumerStatefulWidget {
  const _UnifiedCategoryFilterSheet({required this.initialSelected});
  final List<String>? initialSelected;
  @override
  ConsumerState<_UnifiedCategoryFilterSheet> createState() => _FilterState();
}

class _FilterState extends ConsumerState<_UnifiedCategoryFilterSheet> {
  late final selected = {...?widget.initialSelected};
  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final all = categories.value ?? const <CategoryModel>[];
    final theme = Theme.of(context);
    Widget group(String name, List<CategoryModel> items) {
      if (items.isEmpty) return const SizedBox.shrink();
      final allSelected = items.every((c) => selected.contains(c.id));
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 10, 0),
            child: Row(
              children: [
                Expanded(child: Text(name, style: theme.textTheme.titleMedium)),
                TextButton(
                  onPressed: () => setState(() {
                    final ids = items.map((c) => c.id);
                    if (allSelected) {
                      selected.removeAll(ids);
                    } else {
                      selected.addAll(ids);
                    }
                  }),
                  child: Text(allSelected ? 'Deselect all' : 'Select all'),
                ),
              ],
            ),
          ),
          for (final c in items)
            CheckboxListTile(
              contentPadding: const EdgeInsets.only(left: 20, right: 10),
              value: selected.contains(c.id),
              checkboxShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              secondary: CategoryBadge(
                icon: categoryIconFromName(c.icon),
                color: categoryColorFromHex(c.color),
                size: 36,
              ),
              title: Text(c.name, style: theme.textTheme.bodyLarge),
              onChanged: (v) => setState(() {
                if (v == true) {
                  selected.add(c.id);
                } else {
                  selected.remove(c.id);
                }
              }),
            ),
        ],
      );
    }

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .82,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHeader('Filter categories'),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (all.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(30),
                      child: Center(
                        child: categories.isLoading
                            ? const CircularProgressIndicator()
                            : categories.hasError
                            ? TextButton(
                                onPressed: () =>
                                    ref.invalidate(categoriesProvider),
                                child: const Text('Try again'),
                              )
                            : const Text('No categories available'),
                      ),
                    ),
                  group(
                    'Expenses',
                    all.where((item) => item.isExpense).toList(),
                  ),
                  group('Income', all.where((item) => item.isIncome).toList()),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => setState(selected.clear),
                    child: const Text('Clear'),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 50),
                      ),
                      onPressed: () =>
                          Navigator.pop(context, selected.toList()),
                      child: Text(
                        selected.isEmpty
                            ? 'Apply'
                            : 'Apply (${selected.length})',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

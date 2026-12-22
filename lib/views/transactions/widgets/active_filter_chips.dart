import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/category_utils.dart';
import '../../../providers/category_provider.dart';
import '../transactions_ui_providers.dart';

/// Keep active filters on one scrollable line, even with the keyboard open.
class ActiveFilterChips extends ConsumerWidget {
  const ActiveFilterChips({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedCategoryFiltersProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    if (selected == null || selected.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    Widget chip(IconData icon, String title, VoidCallback clear) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: InputChip(
          avatar: Icon(icon, size: 16, color: scheme.primary),
          label: Text(title),
          onDeleted: clear,
          backgroundColor: scheme.primaryContainer,
          side: BorderSide.none,
          labelStyle: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: scheme.onPrimaryContainer),
          deleteIcon: const Icon(Icons.close_rounded, size: 16),
          deleteIconColor: scheme.onPrimaryContainer,
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          if (selected.length > 1)
            TextButton(
              onPressed: () => clearAllCategoryFilters(ref),
              child: const Text('Clear all'),
            ),
          for (final type in ['expense', 'income'])
            Builder(
              builder: (context) {
                final group = categories.where((c) => c.type == type);
                final matches = group
                    .where((c) => selected.contains(c.id))
                    .toList();
                if (matches.isEmpty) return const SizedBox.shrink();
                if (matches.length == group.length && matches.length > 1) {
                  return chip(
                    Icons.done_all_rounded,
                    type == 'expense' ? 'All expenses' : 'All income',
                    () => clearCategoryFiltersByType(ref, type, categories),
                  );
                }
                return Row(
                  children: [
                    if (matches.length > 1)
                      TextButton(
                        onPressed: () =>
                            clearCategoryFiltersByType(ref, type, categories),
                        child: Text(
                          type == 'expense' ? 'Clear expenses' : 'Clear income',
                        ),
                      ),
                    for (final c in matches)
                      chip(
                        categoryIconFromName(c.icon),
                        c.name,
                        () => removeCategoryFilter(ref, c.id),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

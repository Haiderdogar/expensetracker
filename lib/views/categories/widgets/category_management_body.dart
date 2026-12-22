import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/category_utils.dart';
import '../../../core/utils/error_handler.dart';
import '../../../providers/category_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../widgets/app_surfaces.dart';
import '../../../widgets/transaction_type_selector.dart';
import 'category_section.dart';

class CategoryManagementBody extends ConsumerStatefulWidget {
  const CategoryManagementBody({super.key, this.initialType = 'expense'});
  final String initialType;
  @override
  ConsumerState<CategoryManagementBody> createState() =>
      _CategoryManagementBodyState();
}

class _CategoryManagementBodyState
    extends ConsumerState<CategoryManagementBody> {
  late String type = widget.initialType;
  String query = '';
  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final transactions = ref.watch(transactionsProvider).value ?? const [];
    final items = sortCategories(
      (categories.value ?? [])
          .where(
            (item) =>
                item.type == type &&
                item.name.toLowerCase().contains(query.trim().toLowerCase()),
          )
          .toList(),
      transactions,
    );
    final visible = items.where((c) => !c.isArchived && !c.isHidden).toList();
    final hidden = items.where((c) => c.isArchived || c.isHidden).toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: TransactionTypeSelector(
                type: type,
                onChanged: (next) => setState(() => type = next),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SearchBox(
                hint: 'Search categories',
                value: query,
                onChanged: (v) => setState(() => query = v),
              ),
            ),
            if (categories.isLoading && !categories.hasValue)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (categories.hasError && !categories.hasValue)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(ErrorHandler.message(categories.error!)),
                    TextButton(
                      onPressed: () => ref.invalidate(categoriesProvider),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              )
            else if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(42),
                child: Text(
                  query.isEmpty
                      ? 'Tap Add to create a category.'
                      : 'No matching categories',
                  textAlign: TextAlign.center,
                ),
              )
            else ...[
              if (visible.isNotEmpty)
                CategorySection(title: 'Active', categories: visible),
              if (hidden.isNotEmpty)
                CategorySection(
                  title: 'Hidden and archived',
                  categories: hidden,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

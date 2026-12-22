import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/category_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../features/wallet_currency/providers/wallet_provider.dart';
import '../../../models/category_model.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/budget_provider.dart';
import '../../../providers/category_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/expensee_motion.dart';
import '../transactions_ui_providers.dart';

final _amountInputFormatter = TextInputFormatter.withFunction((
  oldValue,
  newValue,
) {
  return RegExp(r'^\d*\.?\d{0,2}$').hasMatch(newValue.text)
      ? newValue
      : oldValue;
});

class TransactionForm extends ConsumerWidget {
  TransactionForm({super.key, this.transaction});

  final TransactionModel? transaction;
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(transactionFormProvider(transaction));
    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          18,
          10,
          18,
          20 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        // Keep all fields mounted as the keyboard resizes the viewport.
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Only allow switching type when creating a new transaction.
              // When editing, the type is locked to the original transaction type.
              if (transaction == null) ...[
                _TypeSelector(
                  draft: draft,
                  onChanged: (type) => _changeType(ref, draft, type),
                ),
                const SizedBox(height: 5),
              ],
              const SizedBox(height: 12),
              // Key on amount ensures the field rebuilds with the correct
              // per-tab initialValue whenever the user switches expense/income.
              CustomTextField(
                key: ValueKey('amount_${draft.type}'),
                initialValue: draft.amount,
                label: AppStrings.amount,
                inputStyle: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.9,
                ),
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [_amountInputFormatter],
                prefix: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Text(ref.watch(currencySymbolProvider).value ?? '\$'),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  if (!RegExp(r'^\d*\.?\d{0,2}$').hasMatch(value)) {
                    return 'Use no more than 2 decimal places';
                  }
                  final parsed = double.tryParse(value);
                  if (parsed == null || !parsed.isFinite || parsed <= 0) {
                    return 'Enter an amount above zero';
                  }
                  return null;
                },
                onChanged: (value) =>
                    _updateDraft(ref, draft.copyWith(amount: value)),
              ),
              const SizedBox(height: 6),
              _CategorySelector(transaction: transaction, draft: draft),
              if (draft.type == 'expense' && draft.categoryId != null)
                _BudgetHint(transaction: transaction, draft: draft),
              const SizedBox(height: 15),
              _TitleField(transaction: transaction, draft: draft),
              const SizedBox(height: 14),
              CustomTextField(
                initialValue: draft.note,
                label: AppStrings.note,
                hint: draft.type == 'income'
                    ? 'Add details of your income'
                    : 'Add details of your expense',
                maxLines: 2,
                onChanged: (value) =>
                    _updateDraft(ref, draft.copyWith(note: value)),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${AppStrings.date} & Time'),
                subtitle: Text(Formatters.dateTime(draft.date)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDateTime(context, ref, draft),
              ),
              const SizedBox(height: 12),
              CustomButton(
                label: AppStrings.save,
                isLoading: draft.isSaving,
                onPressed: () => _save(
                  context,
                  ref,
                  ref.read(transactionFormProvider(transaction)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _updateDraft(WidgetRef ref, TransactionFormDraft draft) {
    ref.read(transactionFormProvider(transaction).notifier).state = draft;
  }

  void _changeType(WidgetRef ref, TransactionFormDraft draft, String type) {
    // switchType() swaps the active tab while preserving each tab's own
    // categoryId, title, and amount independently.
    _updateDraft(ref, draft.switchType(type));
  }

  Future<void> _pickDateTime(
    BuildContext context,
    WidgetRef ref,
    TransactionFormDraft draft,
  ) async {
    final date = await showDatePicker(
      context: context,
      initialDate: draft.date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(draft.date),
    );
    final selectedTime = time ?? TimeOfDay.fromDateTime(draft.date);
    _updateDraft(
      ref,
      draft.copyWith(
        date: DateTime(
          date.year,
          date.month,
          date.day,
          selectedTime.hour,
          selectedTime.minute,
        ),
      ),
    );
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    TransactionFormDraft draft,
  ) async {
    if (draft.isSaving || !_formKey.currentState!.validate()) return;
    if (draft.categoryId == null) {
      _showMessage(context, 'Select category');
      return;
    }
    final name = ref
        .read(categoriesProvider)
        .value
        ?.where((category) => category.id == draft.categoryId)
        .firstOrNull
        ?.name;
    final title = draft.title?.trim() ?? '';
    final savedTitle = title.isEmpty
        ? (name ?? (draft.type == 'expense' ? 'Expense' : 'Income'))
        : title;
    final amount = double.tryParse(draft.amount);
    if (amount == null || !amount.isFinite || amount <= 0) {
      _showMessage(context, 'Enter an amount above zero');
      return;
    }
    _updateDraft(ref, draft.copyWith(isSaving: true));
    try {
      final walletId =
          transaction?.walletId ?? ref.read(activeWalletIdProvider);
      if (walletId == null) {
        if (context.mounted) _showMessage(context, 'Create a wallet first');
        return;
      }
      final notifier = ref.read(transactionsProvider.notifier);
      if (transaction == null) {
        await notifier.create(
          title: savedTitle,
          amount: amount,
          type: draft.type,
          categoryId: draft.categoryId!,
          walletId: walletId,
          date: draft.date.toIso8601String(),
          note: draft.note.trim().isEmpty ? null : draft.note.trim(),
        );
      } else {
        await notifier.updateTransaction(
          transaction!.copyWith(
            title: savedTitle,
            amount: amount,
            type: draft.type,
            categoryId: draft.categoryId,
            date: draft.date.toIso8601String(),
            note: draft.note.trim(),
          ),
        );
      }
      if (context.mounted) {
        Navigator.of(context).pop(transaction == null ? 'created' : 'saved');
      }
    } catch (error) {
      if (context.mounted) _showMessage(context, error.toString());
    } finally {
      if (context.mounted) _updateDraft(ref, draft.copyWith(isSaving: false));
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.draft, required this.onChanged});

  final TransactionFormDraft draft;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surface,
        selectedBackgroundColor: Theme.of(context).colorScheme.primary,
        selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        minimumSize: const Size(0, 48),
      ),
      segments: const [
        ButtonSegment(value: 'expense', label: Text('Expense')),
        ButtonSegment(value: 'income', label: Text('Income')),
      ],
      selected: {draft.type},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

class _CategorySelector extends ConsumerWidget {
  const _CategorySelector({required this.transaction, required this.draft});

  final TransactionModel? transaction;
  final TransactionFormDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final transactions = ref.watch(transactionsProvider).value ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.category,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            TextButton.icon(
              onPressed: () => _addCategory(context, ref),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('New'),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                textStyle: const TextStyle(
                  fontFamily: 'Jakarta',
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        categories.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(),
          ),
          error: (error, _) => Text(error.toString()),
          data: (items) {
            final visible = items
                .where(
                  (category) =>
                      category.type == draft.type &&
                      !category.isHidden &&
                      !category.isArchived,
                )
                .toList();
            final sorted = _sortCategories(visible, transactions);
            if (sorted.isEmpty) {
              return const Text('Create a category to get started.');
            }
            final selected = sorted
                .where((c) => c.id == draft.categoryId)
                .firstOrNull;
            final shortList = sorted.take(3).toList();
            if (selected != null && !shortList.contains(selected)) {
              shortList.last = selected;
            }
            void choose(CategoryModel category) {
              ref
                  .read(transactionFormProvider(transaction).notifier)
                  .state = ref
                  .read(transactionFormProvider(transaction))
                  .selectCategory(category.id);
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final category in shortList)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _CategoryChoiceTile(
                        category: category,
                        isSelected: category.id == draft.categoryId,
                        onTap: () => choose(category),
                      ),
                    ),
                  ),
                if (sorted.length > 3)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Material(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () async {
                            final result =
                                await showModalBottomSheet<CategoryModel>(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => _CategoryPickerSheet(
                                    categories: sorted,
                                    type: draft.type,
                                    selectedCategoryId: selected?.id,
                                  ),
                                );
                            if (result != null && context.mounted) {
                              choose(result);
                            }
                          },
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 9),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 34,
                                  child: Icon(Icons.grid_view_rounded),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'More',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  List<CategoryModel> _sortCategories(
    List<CategoryModel> categories,
    List<TransactionModel> transactions,
  ) {
    final usageCounts = <String, int>{};
    for (final tx in transactions) {
      usageCounts[tx.categoryId] = (usageCounts[tx.categoryId] ?? 0) + 1;
    }

    const priorityKeywords = [
      'food',
      'transport',
      'transportation',
      'bills',
      'bill',
      'housing',
      'house',
      'rent',
      'shopping',
      'groceries',
      'grocery',
      'dining',
      'utilities',
      'salary',
      'entertainment',
      'health',
      'healthcare',
      'education',
      'general',
    ];

    int score(CategoryModel c) {
      final count = usageCounts[c.id] ?? 0;
      final name = c.name.toLowerCase().trim();
      final idx = priorityKeywords.indexWhere((k) => name.contains(k));
      int pts = count * 1000;
      if (idx != -1) {
        pts += (100 - idx);
      }
      return pts;
    }

    final sorted = List<CategoryModel>.from(categories);
    sorted.sort((a, b) => score(b).compareTo(score(a)));
    return sorted;
  }

  Future<void> _addCategory(BuildContext context, WidgetRef ref) async {
    final name = await _askForName(context, 'Add category', 'Category name');
    if (name == null) return;
    final category = await ref
        .read(categoriesProvider.notifier)
        .create(
          name: name,
          type: draft.type,
          icon: draft.type == 'income' ? 'work' : 'shopping_bag',
          color: draft.type == 'income' ? '#2ECC71' : '#FF6B6B',
        );
    ref.read(transactionFormProvider(transaction).notifier).state = draft
        .selectCategory(category.id);
  }
}

class _CategoryPickerSheet extends StatelessWidget {
  const _CategoryPickerSheet({
    required this.categories,
    required this.type,
    required this.selectedCategoryId,
  });

  final List<CategoryModel> categories;
  final String type;
  final String? selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final title = type == 'income'
        ? 'Choose income category'
        : 'Choose category';

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 14, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Select one to organize your transaction',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
            Flexible(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = (constraints.maxWidth / 96)
                      .floor()
                      .clamp(2, 8);
                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent:
                          70 + MediaQuery.textScalerOf(context).scale(22),
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = category.id == selectedCategoryId;
                      return _CategoryChoiceTile(
                        category: category,
                        isSelected: isSelected,
                        onTap: () => Navigator.of(context).pop(category),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChoiceTile extends StatelessWidget {
  const _CategoryChoiceTile({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: isSelected
          ? colorScheme.primaryContainer.withValues(alpha: 0.48)
          : colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: AnimatedContainer(
          duration: motionTime(context, 180),
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
              width: isSelected ? 1.5 : 0.8,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _CategoryIcon(category: category, size: 34),
                  if (isSelected)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorScheme.surfaceContainerLow,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 10,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 10.5,
                  height: 1.1,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.category, required this.size});

  final CategoryModel category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tint = categoryColorFromHex(category.color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        categoryIconFromName(category.icon),
        color: tint,
        size: size * 0.52,
      ),
    );
  }
}

Future<String?> _askForName(
  BuildContext context,
  String title,
  String hint,
) async {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      final controller = TextEditingController();
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      );
    },
  ).then((value) => value == null || value.isEmpty ? null : value);
}

class _TitleField extends ConsumerWidget {
  const _TitleField({required this.transaction, required this.draft});

  final TransactionModel? transaction;
  final TransactionFormDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomTextField(
      key: ValueKey('title_${draft.type}'),
      initialValue: draft.title ?? '',
      label: AppStrings.title,
      hint: 'Optional · defaults to the category',
      onChanged: (value) =>
          ref.read(transactionFormProvider(transaction).notifier).state = draft
              .copyWith(title: value),
    );
  }
}

/// Preview only. Editing an expense replaces the existing contribution
/// if it belongs to this category and month.
class _BudgetHint extends ConsumerWidget {
  const _BudgetHint({required this.transaction, required this.draft});
  final TransactionModel? transaction;
  final TransactionFormDraft draft;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = draft.date;
    final month = DateTime(date.year, date.month);
    final amount = double.tryParse(draft.amount);
    if (amount == null || !amount.isFinite || amount <= 0) {
      return const SizedBox.shrink();
    }
    final old = transaction;
    final replaces =
        old != null &&
        old.isExpense &&
        old.categoryId == draft.categoryId &&
        Formatters.monthYear(DateTime.parse(old.date)) ==
            Formatters.monthYear(month);
    if (replaces && old.amount == amount) return const SizedBox.shrink();
    final budgets = ref.watch(monthBudgetProgressProvider(month)).value;
    final item = budgets
        ?.where((b) => b.budget.categoryId == draft.categoryId)
        .firstOrNull;
    if (item == null) return const SizedBox.shrink();
    // Round to the same precision as the form before deciding over/under.
    final left =
        ((item.remaining - amount + (replaces ? old.amount : 0)) * 100)
            .round() /
        100;
    final scheme = Theme.of(context).colorScheme;
    final color = left < 0 ? scheme.error : scheme.primary;
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    return AnimatedContainer(
      duration: motionTime(context, 220),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        'After saving · ${item.categoryName} · ${Formatters.dashboardCurrency(left.abs(), symbol: symbol)} ${left < 0 ? "over budget" : "left"}',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

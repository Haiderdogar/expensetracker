import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../widgets/app_surfaces.dart';
import '../../../widgets/expensee_motion.dart';
import '../budgets_ui_providers.dart';
import 'add_budget_amount_field.dart';
import 'add_budget_category_selector.dart';
import 'add_budget_save_button.dart';

class AddBudgetSheet extends ConsumerWidget {
  const AddBudgetSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedBudgetMonthProvider);
    final selected = ref.watch(addBudgetCategoryProvider);
    final header = SheetHeader(
      'Add budget',
      subtitle: Formatters.monthYearLabel(month),
    );
    const fields = Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AddBudgetAmountField(),
          SizedBox(height: 14),
          AddBudgetSaveButton(),
        ],
      ),
    );
    const categories = Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: AddBudgetCategorySelector(),
    );
    return AnimatedPadding(
      duration: motionTime(context, 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .85,
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                // Preserve the amount field's element and focus while keyboard
                // insets animate. On short screens the header scrolls with the list.
                final compact =
                    box.maxHeight <
                    260 + MediaQuery.textScalerOf(context).scale(100);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!compact) header,
                    Flexible(
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [if (compact) header, categories],
                        ),
                      ),
                    ),
                    const Divider(),
                    if (selected == null && !compact)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          'Select a category to set a limit',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ConstrainedBox(
                      key: const ValueKey('budget-inputs'),
                      constraints: BoxConstraints(
                        maxHeight: box.maxHeight * .72,
                      ),
                      child: const SingleChildScrollView(child: fields),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/expensee_motion.dart';
import '../../../widgets/financial_summary.dart';

class BudgetSummaryCard extends ConsumerWidget {
  const BudgetSummaryCard({
    super.key,
    required this.totalBudget,
    required this.totalSpent,
  });

  final double totalBudget;
  final double totalSpent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = ref.watch(currencySymbolProvider).value ?? '\$';
    String format(double amount) =>
        Formatters.dashboardCurrency(amount, symbol: symbol);
    final remaining = totalBudget - totalSpent;
    final ratio = totalBudget > 0 ? totalSpent / totalBudget : 0.0;
    return FinancialSummary(
      title: remaining < 0 ? 'Over budget' : 'Budget remaining',
      amount: format(remaining.abs()),
      scene: MoneyScene.goal,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text('${format(totalSpent)} of ${format(totalBudget)}'),
              Text('${(ratio * 100).round()}% used'),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            duration: motionTime(context, 700),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0, end: ratio.clamp(0, 1)),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: remaining < 0
                  ? const Color(0xffffbcad)
                  : const Color(0xff8bffdf),
              backgroundColor: Colors.white24,
            ),
          ),
        ],
      ),
    );
  }
}

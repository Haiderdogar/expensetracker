import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/expensee_motion.dart';
import '../../../widgets/financial_summary.dart';
import '../../dashboard/widgets/dashboard_stat_chip.dart';
import '../analytics_data_providers.dart';

class AnalyticsSummaryCards extends ConsumerWidget {
  const AnalyticsSummaryCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(analyticsSummaryProvider);
    final symbol = ref.watch(currencySymbolProvider).value ?? '\$';
    String format(double amount) =>
        Formatters.dashboardCurrency(amount, symbol: symbol);
    return FinancialSummary(
      title: 'Net savings',
      amount: format(summary.netSavings),
      scene: MoneyScene.insights,
      footer: Row(
        children: [
          DashboardStatChip(
            label: 'Income',
            value: format(summary.totalIncome),
            color: const Color(0xff9bffde),
            icon: Icons.south_west_rounded,
          ),
          DashboardStatChip(
            label: 'Spent',
            value: format(summary.totalExpense),
            color: const Color(0xffffcdba),
            icon: Icons.north_east_rounded,
          ),
        ],
      ),
    );
  }
}

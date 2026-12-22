import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/formatters.dart';
import '../../../features/wallet_currency/providers/wallet_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../widgets/financial_summary.dart';
import '../../../widgets/shimmer_loader.dart';
import '../dashboard_ui_providers.dart';
import 'dashboard_stat_chip.dart';

class DashboardSummaryCard extends ConsumerWidget {
  const DashboardSummaryCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(dashboardDisplayBalanceProvider);
    final income = ref.watch(currentMonthIncomeProvider);
    final spending = ref.watch(currentMonthExpenseProvider);
    final hidden = ref.watch(dashboardBalanceHiddenProvider);
    final wallet = ref.watch(activeWalletNameProvider);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    if ([balance, income, spending].any((v) => v.isLoading && !v.hasValue)) {
      return const ShimmerLoader(height: 204);
    }
    String amount(AsyncValue<double> value) => hidden
        ? '•••••'
        : value.value == null
        ? '—'
        : Formatters.dashboardCurrency(value.requireValue, symbol: symbol);
    final month = DateFormat.MMM().format(DateTime.now());
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                '$wallet balance',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: c.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              tooltip: hidden ? 'Show amounts' : 'Hide amounts',
              icon: Icon(
                hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: c.onSurfaceVariant,
                size: 19,
              ),
              onPressed: () =>
                  ref.read(dashboardBalanceHiddenProvider.notifier).toggle(),
            ),
          ],
        ),
        MoneyHeading(
          symbol: symbol,
          amount: balance.value,
          hidden: hidden,
          size: 44,
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            DashboardStatChip(
              label: '$month income',
              value: amount(income),
              income: true,
            ),
            const SizedBox(width: 16),
            DashboardStatChip(
              label: '$month spent',
              value: amount(spending),
              income: false,
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

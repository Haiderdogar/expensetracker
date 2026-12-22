import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/financial_summary.dart';
import '../analytics_data_providers.dart';

class AnalyticsSummaryCards extends ConsumerWidget {
  const AnalyticsSummaryCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(analyticsSummaryProvider);
    final symbol = ref.watch(currencySymbolProvider).value ?? '\$';
    String format(double amount) =>
        Formatters.dashboardCurrency(amount, symbol: symbol);
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 22),
        Text(
          'Net savings',
          style: TextStyle(color: c.onSurfaceVariant, fontSize: 14),
        ),
        const SizedBox(height: 6),
        MoneyHeading(symbol: symbol, amount: summary.netSavings, size: 36),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            for (final entry in [
              ('In', summary.totalIncome),
              ('Out', summary.totalExpense),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    entry.$1 == 'In'
                        ? Icons.south_west_rounded
                        : Icons.north_east_rounded,
                    size: 16,
                    color: entry.$1 == 'In' ? c.primary : c.error,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      '${entry.$1}  ${format(entry.$2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 19),
        const Divider(),
      ],
    );
  }
}

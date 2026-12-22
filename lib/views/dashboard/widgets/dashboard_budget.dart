import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/formatters.dart';
import '../../../features/wallet_currency/providers/wallet_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/budget_provider.dart';
import '../../../widgets/financial_summary.dart';
import '../../app_shell/app_shell_providers.dart';
import '../../budgets/budgets_ui_providers.dart';
import '../dashboard_ui_providers.dart';

class DashboardBudget extends ConsumerWidget {
  const DashboardBudget({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Never query or show totals across wallets while selection is loading.
    if (ref.watch(activeWalletIdProvider) == null) {
      return const SizedBox.shrink();
    }
    final now = DateTime.now();
    final month = DateTime(now.year, now.month);
    final data = ref.watch(monthBudgetProgressProvider(month));
    final items = data.value ?? const <BudgetProgress>[];
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final hidden = ref.watch(dashboardBalanceHiddenProvider);
    final limit = items.fold<double>(0, (sum, p) => sum + p.budget.amount);
    final used = items.fold<double>(0, (sum, p) => sum + p.spent);
    final ratio = limit > 0 ? used / limit : 0.0;
    final scheme = Theme.of(context).colorScheme;
    final overLimits = items.where((b) => b.isOverBudget).toList();
    final over = overLimits.length;
    final monthName = DateFormat.MMMM().format(month);
    final dark = scheme.brightness == Brightness.dark;
    final show = items.isNotEmpty && !hidden;
    final subtitle = switch (data) {
      AsyncError() => 'Could not load budgets',
      AsyncLoading() => 'Loading budgets…',
      _ when items.isEmpty => 'Set a spending limit',
      _ when hidden => '••••••',
      _ =>
        '${Formatters.dashboardCurrency((limit - used).abs(), symbol: symbol)} ${used > limit ? 'over' : 'left'}',
    };
    return Material(
      borderRadius: BorderRadius.circular(17),
      clipBehavior: Clip.antiAlias,
      color: dark ? const Color(0xff153b32) : const Color(0xff073e34),
      child: InkWell(
        onTap: () {
          ref.read(selectedBudgetMonthProvider.notifier).state = month;
          ref.read(appShellVisitedIndexesProvider.notifier).addIndex(3);
          ref.read(appShellNavigationIndexProvider.notifier).setIndex(3);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: DefaultTextStyle(
            style: const TextStyle(
              fontFamily: 'Inter',
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$monthName budget',
                        style: const TextStyle(
                          color: Color(0xffddf5ed),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -.7,
                    ),
                  ),
                ),
                if (show) ...[
                  const SizedBox(height: 15),
                  BudgetMeter(ratio: ratio, onPine: true, height: 9),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      Text(
                        '${(ratio * 100).round()}% used',
                        style: const TextStyle(
                          color: Color(0xffd5ebe4),
                          fontSize: 12,
                        ),
                      ),
                      if (over > 0)
                        Text(
                          over == 1
                              ? '${overLimits.first.categoryName} over budget'
                              : '$over categories over budget',
                          style: const TextStyle(
                            color: Color(0xffffc9ae),
                            fontSize: 12,
                          ),
                        )
                      else
                        Text(
                          '${Formatters.dashboardCurrency(limit, symbol: symbol)} total',
                          style: const TextStyle(
                            color: Color(0xffd5ebe4),
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

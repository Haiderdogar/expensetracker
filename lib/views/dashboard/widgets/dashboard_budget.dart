import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/formatters.dart';
import '../../../features/wallet_currency/providers/wallet_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/budget_provider.dart';
import '../../../widgets/expensee_motion.dart';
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
    final over = items.where((b) => b.isOverBudget).length;
    final monthName = DateFormat.MMMM().format(month);
    final color = over > 0 ? scheme.error : scheme.primary;
    final subtitle = switch (data) {
      AsyncError() => 'Could not load budgets',
      AsyncLoading() => 'Loading budgets…',
      _ when items.isEmpty => 'Set your first category limit',
      _ when hidden => '••••••',
      _ =>
        '${Formatters.dashboardCurrency((limit - used).abs(), symbol: symbol)} ${used > limit ? "over" : "left"}${over > 0 ? "   •   $over over limit" : ""}',
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          ref.read(selectedBudgetMonthProvider.notifier).state = month;
          ref.read(appShellVisitedIndexesProvider.notifier).addIndex(3);
          ref.read(appShellNavigationIndexProvider.notifier).setIndex(3);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(17, 15, 12, 15),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 44,
                child: hidden || items.isEmpty
                    ? Icon(
                        Icons.savings_outlined,
                        color: scheme.primary,
                        size: 30,
                      )
                    : TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: ratio),
                        duration: motionTime(context, 740),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: CircularProgressIndicator(
                                value: value.clamp(0, 1),
                                color: ratio > 1
                                    ? scheme.error
                                    : scheme.primary,
                                strokeCap: StrokeCap.round,
                                strokeWidth: 4,
                                backgroundColor: scheme.surfaceContainerHighest,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(5),
                              child: FittedBox(
                                child: Text(
                                  '${(value * 100).round()}%',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$monthName budgets',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: over > 0 ? color : scheme.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

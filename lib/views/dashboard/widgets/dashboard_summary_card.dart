import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/formatters.dart';
import '../../../features/wallet_currency/providers/wallet_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../widgets/expensee_motion.dart';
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
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff172eac), Color(0xff3452ed), Color(0xff6f68fd)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x312d48cb),
            blurRadius: 23,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(19, 4, 15, 18),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '$wallet balance',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xffe5eaff),
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: hidden ? 'Show amounts' : 'Hide amounts',
                            icon: Icon(
                              hidden
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.white,
                              size: 19,
                            ),
                            onPressed: () => ref
                                .read(dashboardBalanceHiddenProvider.notifier)
                                .toggle(),
                          ),
                        ],
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          amount(balance),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 32,
                            letterSpacing: -1.25,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
                SizedBox.square(
                  dimension: (MediaQuery.sizeOf(context).width * .32).clamp(
                    84.0,
                    132.0,
                  ),
                  child: const OrbitArt(MoneyScene.wallet, inverse: true),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(17),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              child: Row(
                children: [
                  DashboardStatChip(
                    label: '$month income',
                    value: amount(income),
                    color: const Color(0xff7dffda),
                    icon: Icons.south_west_rounded,
                  ),
                  Container(
                    width: 1,
                    height: 34,
                    color: Colors.white24,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  DashboardStatChip(
                    label: '$month spent',
                    value: amount(spending),
                    color: const Color(0xffffcfab),
                    icon: Icons.north_east_rounded,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_surfaces.dart';
import '../../../widgets/expensee_motion.dart';
import '../analytics_data_providers.dart';
import '../analytics_filters_provider.dart';
import 'analytics_category_list.dart';

class ExpensePieChart extends ConsumerWidget {
  const ExpensePieChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakdown = ref.watch(categoryBreakdownProvider);
    final filter = ref.watch(analyticsFilterProvider);
    final symbol = ref.watch(currencySymbolProvider).value ?? '\$';
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final touchedIndex = ref.watch(pieChartTouchedIndexProvider);

    final items = breakdown.items;
    final total = breakdown.total;
    final isExpense = filter.categoryType == 'expense';

    final effectiveTouchedIndex =
        (touchedIndex != null && touchedIndex >= items.length)
        ? null
        : touchedIndex;

    final touchedItem =
        (effectiveTouchedIndex != null &&
            effectiveTouchedIndex >= 0 &&
            effectiveTouchedIndex < items.length)
        ? items[effectiveTouchedIndex]
        : null;

    final centerTitle = touchedItem != null
        ? touchedItem.category.name
        : (isExpense ? 'Total spent' : 'Total income');

    final centerAmount = touchedItem != null ? touchedItem.amount : total;

    final centerSubtitle = touchedItem != null && total > 0
        ? '${touchedItem.percentage.toStringAsFixed(1)}%'
        : '${items.length} ${items.length == 1 ? 'category' : 'categories'}';

    void select(int? i) =>
        ref.read(pieChartTouchedIndexProvider.notifier).state = i;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              'By category',
              style: theme.textTheme.titleMedium?.copyWith(fontSize: 18),
            ),
            PopupMenuButton<String>(
              tooltip: 'Change breakdown',
              initialValue: filter.categoryType,
              onSelected: (type) {
                select(null);
                ref
                    .read(analyticsFilterProvider.notifier)
                    .setCategoryType(type);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'expense',
                  child: MenuAction(Icons.north_east_rounded, 'Expenses'),
                ),
                PopupMenuItem(
                  value: 'income',
                  child: MenuAction(Icons.south_west_rounded, 'Income'),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isExpense ? 'Expenses' : 'Income',
                      style: TextStyle(
                        color: c.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.expand_more_rounded, color: c.primary, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 44),
            child: Text(
              isExpense
                  ? 'No expenses in this period'
                  : 'No income in this period',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.onSurfaceVariant),
            ),
          )
        else ...[
          const SizedBox(height: 6),
          SizedBox(
            height: 202,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    startDegreeOffset: -90,
                    sectionsSpace: items.length > 1 ? 3 : 0,
                    centerSpaceRadius: 80,
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {
                        final i = response?.touchedSection?.touchedSectionIndex;
                        if (event is FlTapUpEvent &&
                            i != null &&
                            i >= 0 &&
                            i < items.length) {
                          select(i == effectiveTouchedIndex ? null : i);
                        }
                      },
                    ),
                    sections: [
                      for (final (i, item) in items.indexed)
                        PieChartSectionData(
                          value: item.amount,
                          radius: effectiveTouchedIndex == i ? 21 : 16,
                          color: sliceColor(i).withValues(
                            alpha:
                                touchedItem == null ||
                                    i == effectiveTouchedIndex
                                ? 1
                                : .35,
                          ),
                          showTitle: false,
                        ),
                    ],
                  ),
                  duration: motionTime(context, 220),
                ),
                GestureDetector(
                  onTap: touchedItem == null ? null : () => select(null),
                  child: SizedBox(
                    width: 135,
                    height: 106,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            centerTitle,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.dashboardCurrency(
                              centerAmount,
                              symbol: symbol,
                            ),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -.9,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            centerSubtitle,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AnalyticsCategoryList(
            items: items,
            selectedIndex: effectiveTouchedIndex,
            onSelect: select,
          ),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../analytics_data_providers.dart';

/// Use the same ordered palette for slices and their text legend. A custom
/// category keeps its original color elsewhere in the transaction ledger.
Color sliceColor(int index) {
  const palette = [
    Color(0xff00866b),
    Color(0xff64d3aa),
    Color(0xffffbb6a),
    Color(0xff7895e4),
    Color(0xffe4806e),
    Color(0xff9980d0),
    Color(0xff40819c),
    Color(0xffa6ba55),
  ];
  return palette[index % palette.length];
}

class AnalyticsCategoryList extends ConsumerWidget {
  const AnalyticsCategoryList({
    super.key,
    required this.items,
    this.selectedIndex,
    required this.onSelect,
  });
  final List<CategoryBreakdownItem> items;
  final int? selectedIndex;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final (i, item) in items.indexed)
          Semantics(
            selected: selectedIndex == i,
            button: true,
            child: InkWell(
              onTap: () => onSelect(i == selectedIndex ? null : i),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                constraints: const BoxConstraints(minHeight: 50),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: i == items.length - 1
                      ? null
                      : Border(
                          bottom: BorderSide(
                            width: .6,
                            color: theme.dividerColor,
                          ),
                        ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: sliceColor(i),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        item.category.name,
                        style: TextStyle(
                          fontWeight: selectedIndex == i
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${item.percentage.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: (MediaQuery.sizeOf(context).width * .29).clamp(
                        85,
                        150,
                      ),
                      child: FittedBox(
                        alignment: Alignment.centerRight,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          Formatters.dashboardCurrency(
                            item.amount,
                            symbol: symbol,
                          ),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

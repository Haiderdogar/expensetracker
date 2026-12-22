import 'package:flutter/material.dart';

class AnalyticsTimeRangeFilter extends StatelessWidget {
  const AnalyticsTimeRangeFilter({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const ranges = [
      ('Today', 'day'),
      ('7 days', 'week'),
      ('30 days', 'month'),
      ('90 days', 'quarter'),
      ('Custom', 'custom'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: ranges
            .map(
              (range) => Padding(
                padding: const EdgeInsets.only(right: 5),
                child: ChoiceChip(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 8,
                  ),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 3),
                  showCheckmark: false,
                  label: Text(range.$1),
                  selected: selected == range.$2,
                  onSelected: (_) => onChanged(range.$2),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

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
    final c = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.outlineVariant)),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final tileWidth = box.maxWidth / 5;
          final minWidth = MediaQuery.textScalerOf(context).scale(65);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final range in ranges)
                  Semantics(
                    selected: range.$2 == selected,
                    button: true,
                    child: InkWell(
                      onTap: () => onChanged(range.$2),
                      child: Container(
                        width: tileWidth > minWidth ? tileWidth : minWidth,
                        alignment: Alignment.center,
                        constraints: const BoxConstraints(minHeight: 46),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              width: 2.2,
                              color: range.$2 == selected
                                  ? c.primary
                                  : Colors.transparent,
                            ),
                          ),
                        ),
                        child: Text(
                          range.$1,
                          style: TextStyle(
                            fontSize: 12.5,
                            letterSpacing: -.2,
                            fontWeight: range.$2 == selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: range.$2 == selected
                                ? c.primary
                                : c.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

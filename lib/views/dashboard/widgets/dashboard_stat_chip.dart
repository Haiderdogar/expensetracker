import 'package:flutter/material.dart';

class DashboardStatChip extends StatelessWidget {
  const DashboardStatChip({
    super.key,
    required this.label,
    required this.value,
    required this.income,
  });
  final String label, value;
  final bool income;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final dark = c.brightness == Brightness.dark;
    final tone = income
        ? c.primary
        : (dark ? const Color(0xffffb498) : const Color(0xffb54b24));
    return Expanded(
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: tone.withValues(alpha: .1),
            child: Icon(
              income ? Icons.south_west_rounded : Icons.north_east_rounded,
              color: tone,
              size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: c.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

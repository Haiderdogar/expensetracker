import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/expensee_motion.dart';

class BudgetSummaryCard extends ConsumerWidget {
  const BudgetSummaryCard({
    super.key,
    required this.totalBudget,
    required this.totalSpent,
  });

  final double totalBudget;
  final double totalSpent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = ref.watch(currencySymbolProvider).value ?? '\$';
    String format(double amount) =>
        Formatters.dashboardCurrency(amount, symbol: symbol);
    final remaining = totalBudget - totalSpent;
    final ratio = totalBudget > 0 ? totalSpent / totalBudget : 0.0;
    final c = Theme.of(context).colorScheme;
    final tone = remaining < 0 ? c.error : c.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 19),
      child: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 268),
              child: AspectRatio(
                aspectRatio: 1.84,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: ratio.clamp(0, 1)),
                  duration: motionTime(context, 690),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, child) => CustomPaint(
                    painter: _Arc(t, tone, c.surfaceContainerHighest),
                    child: child,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(38, 32, 38, 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomCenter,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            remaining < 0 ? 'Over budget' : 'Remaining',
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            format(remaining.abs()),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 34,
                              letterSpacing: -1.5,
                              color: remaining < 0 ? c.error : c.onSurface,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${(ratio * 100).round()}% used',
                            style: TextStyle(
                              fontSize: 13,
                              color: tone,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              for (final stat in [
                ('Spent', totalSpent),
                ('Budgeted', totalBudget),
              ]) ...[
                if (stat.$1 == 'Budgeted')
                  Container(height: 34, width: 1, color: c.outlineVariant),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        stat.$1,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          format(stat.$2),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Arc extends CustomPainter {
  const _Arc(this.progress, this.color, this.track);
  final double progress;
  final Color color, track;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.width / 2);
    final r = size.width / 2 - 10;
    final rect = Rect.fromCircle(center: center, radius: r);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, paint..color = track);
    if (progress <= 0) return;
    canvas.drawArc(
      rect,
      math.pi,
      math.pi * progress,
      false,
      paint..color = color,
    );
    final point = center + Offset.fromDirection(math.pi * (1 + progress), r);
    canvas.drawCircle(point, 3.2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_Arc old) =>
      old.progress != progress || old.color != color || old.track != track;
}

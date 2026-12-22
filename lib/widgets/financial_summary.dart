import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'expensee_motion.dart';

/// Keep the currency and cents readable without competing with the whole units.
class MoneyHeading extends StatelessWidget {
  const MoneyHeading({
    super.key,
    required this.symbol,
    required this.amount,
    this.hidden = false,
    this.size = 42,
  });
  final String symbol;
  final double? amount;
  final bool hidden;
  final double size;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final format = NumberFormat.decimalPatternDigits(decimalDigits: 2);
    final parts = amount == null || hidden
        ? null
        : format.format(amount!.abs()).split(format.symbols.DECIMAL_SEP);
    final minor = TextStyle(
      fontSize: size * .66,
      letterSpacing: -.9,
      color: colors.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    );
    return Align(
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text.rich(
          TextSpan(
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: size,
              letterSpacing: -size * .05,
              fontWeight: FontWeight.w600,
              height: 1.12,
              color: colors.onSurface,
            ),
            children: [
              if (parts == null)
                TextSpan(text: hidden ? '••••••' : '—')
              else ...[
                TextSpan(
                  text: '${amount! < 0 ? '−' : ''}${symbol.trim()} ',
                  style: minor,
                ),
                TextSpan(text: parts.first),
                TextSpan(
                  text: '${format.symbols.DECIMAL_SEP}${parts.last}',
                  style: minor,
                ),
              ],
            ],
          ),
          maxLines: 1,
          semanticsLabel: hidden ? 'Amount hidden' : null,
        ),
      ),
    );
  }
}

/// A patterned track distinguishes remaining from spent even without color.
class BudgetMeter extends StatelessWidget {
  const BudgetMeter({
    super.key,
    required this.ratio,
    this.onPine = false,
    this.height = 11,
  });
  final double ratio, height;
  final bool onPine;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fill = onPine
        ? (ratio > 1 ? const Color(0xffffaf9c) : const Color(0xff75ecc1))
        : (ratio > 1 ? colors.error : colors.primary);
    final track = onPine
        ? Colors.white.withValues(alpha: .17)
        : colors.surfaceContainerHighest;
    return Semantics(
      label: 'Budget used',
      value: '${(ratio * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: ratio.clamp(0, 1)),
          curve: Curves.easeOutCubic,
          duration: motionTime(context, 580),
          builder: (context, t, _) => CustomPaint(
            painter: _MeterPainter(
              t,
              fill,
              track,
              onPine ? Colors.white24 : colors.outlineVariant,
            ),
            child: SizedBox(width: double.infinity, height: height),
          ),
        ),
      ),
    );
  }
}

class _MeterPainter extends CustomPainter {
  const _MeterPainter(this.progress, this.fill, this.track, this.stripe);
  final double progress;
  final Color fill, track, stripe;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width * progress;
    final h = size.height;
    final brush = Paint()..color = track;
    canvas.drawRect(Offset.zero & size, brush);
    brush
      ..color = stripe
      ..strokeWidth = 2.0;
    for (double x = w; x < size.width; x += 5) {
      canvas.drawLine(Offset(x, h), Offset(x + h * .6, 0), brush);
    }
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), brush..color = fill);
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      progress != old.progress ||
      old.fill != fill ||
      old.track != track ||
      old.stripe != stripe;
}

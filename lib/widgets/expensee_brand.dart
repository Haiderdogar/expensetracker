import 'package:flutter/material.dart';

/// Three folded ledger tabs form a small E at app-bar size.
class ExpenseeBrand extends StatelessWidget {
  const ExpenseeBrand({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(28, 28),
          painter: ExpenseeMarkPainter(theme.colorScheme.primary),
        ),
        const SizedBox(width: 8),
        Text(
          'Expensee',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 21,
            fontWeight: FontWeight.w700,
            letterSpacing: -.9,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class ExpenseeMarkPainter extends CustomPainter {
  const ExpenseeMarkPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 28, size.height / 28);
    canvas.skew(-.19, 0);
    for (final row in [0, 1, 2]) {
      final rect = Rect.fromLTWH(5, 2 + row * 9, row == 1 ? 17 : 22, 6.4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.9)),
        Paint()..color = row == 0 ? const Color(0xff32be8d) : color,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ExpenseeMarkPainter oldDelegate) =>
      color != oldDelegate.color;
}

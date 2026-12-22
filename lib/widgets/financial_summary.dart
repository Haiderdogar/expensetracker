import 'package:flutter/material.dart';
import 'expensee_motion.dart';

/// Shared hierarchy for the selected period in Insights and Budgets.
class FinancialSummary extends StatelessWidget {
  const FinancialSummary({
    super.key,
    required this.title,
    required this.amount,
    required this.scene,
    required this.footer,
  });

  final String title, amount;
  final MoneyScene scene;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.fromLTRB(20, 6, 18, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: scene == MoneyScene.goal
              ? const [Color(0xff14296e), Color(0xff2853cc)]
              : const [Color(0xff162797), Color(0xff574ce5)],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(
          fontFamily: 'Jakarta',
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          amount,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox.square(
                  dimension: 100,
                  child: OrbitArt(scene, inverse: true),
                ),
              ],
            ),
            const SizedBox(height: 6),
            footer,
          ],
        ),
      ),
    );
  }
}

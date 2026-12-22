import 'package:flutter/material.dart';

import 'spending_bar_chart.dart';

class AnalyticsTrendSection extends StatelessWidget {
  const AnalyticsTrendSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Divider(), SizedBox(height: 12), SpendingBarChart()],
    );
  }
}

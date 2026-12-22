import 'package:flutter/material.dart';

import 'expense_pie_chart.dart';

class AnalyticsCategorySection extends StatelessWidget {
  const AnalyticsCategorySection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 14, bottom: 14),
      child: ExpensePieChart(),
    );
  }
}

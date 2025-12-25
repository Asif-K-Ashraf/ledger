import 'package:ledger/expense/models_expense/expense_category_data.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ExpenseRingChart extends StatelessWidget {
  final List<ExpenseCategoryData> categories;
  final double size;

  const ExpenseRingChart({
    super.key,
    required this.categories,
    this.size = 230,
  });

  @override
  Widget build(BuildContext context) {
    final double total = categories.fold(
      0.0,
      (prev, element) => prev + element.amount,
    );

    // ---------------------------------------------------------
    // CASE 1: EMPTY DATA  → show empty ring (not blank screen)
    // ---------------------------------------------------------
    if (total <= 0) {
      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Empty grey donut
            PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    color: Colors.grey.shade800,
                    value: 1,
                    showTitle: false,
                    radius: size * 0.18,
                  ),
                ],
                centerSpaceRadius: size * 0.55,
                sectionsSpace: 0,
              ),
            ),

            // Center text
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "EXPENSE",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "₹ 0",
                  style: TextStyle(color: Colors.white70, fontSize: 20),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // ---------------------------------------------------------
    // CASE 2: NORMAL DATA → show real pie chart
    // ---------------------------------------------------------
    final sections = categories.map((c) {
      return PieChartSectionData(
        color: c.color,
        value: c.amount,
        showTitle: false,
        radius: size * 0.18,
      );
    }).toList();

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: 0,
              centerSpaceRadius: size * 0.55,
              startDegreeOffset: -90,
            ),
          ),

          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "EXPENSE",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "₹ ${total.toStringAsFixed(0)}",
                style: TextStyle(color: Colors.white70, fontSize: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

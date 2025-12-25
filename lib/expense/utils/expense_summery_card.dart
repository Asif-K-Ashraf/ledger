import 'package:ledger/expense/models_expense/expense_category_data.dart';
import 'package:flutter/material.dart';

class ExpenseSummaryCard extends StatelessWidget {
  final List<ExpenseCategoryData> categories;
  final String totalLabel;

  const ExpenseSummaryCard({
    Key? key,
    required this.categories,
    this.totalLabel = 'Total Expenses',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double total = categories.fold(0.0, (p, c) => p + c.amount);

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(totalLabel, style: TextStyle(color: Colors.white70)),
              Text(
                '₹ ${total.toStringAsFixed(0)}',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),

          // legend grid
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: categories.map((c) {
              final percent = total > 0 ? (c.amount / total * 100) : 0.0;
              return SizedBox(
                width: 160,
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: c.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2),
                          Text(
                            '${percent.toStringAsFixed(0)}% · ₹ ${c.amount.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

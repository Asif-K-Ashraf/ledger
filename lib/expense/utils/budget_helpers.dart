import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models_expense/budget_model.dart';
import '../models_expense/expense_model.dart';

Future<bool?> showAddEditBudgetDialog({
  required BuildContext context,
  required String categoryName,
  required DateTime selectedMonth,
  BudgetModel? existing,
}) {
  final _formKey = GlobalKey<FormState>();
  final controller =
      TextEditingController(text: existing?.limit?.toStringAsFixed(2) ?? '');

  return showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: Text(existing == null ? 'Add Budget' : 'Edit Budget',
            style: const TextStyle(color: Colors.white)),
        content: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Align(
                alignment: Alignment.centerLeft,
                child: Text(categoryName,
                    style: const TextStyle(color: Colors.white70))),
            const SizedBox(height: 12),
            // Use your Inputf here (replace with your widget)
            // Inputf(controller: controller, label: 'Monthly limit (₹)', keyboardType: TextInputType.number),
            TextFormField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Monthly limit (₹)',
                filled: true,
                fillColor: const Color(0x73423F3F),
                labelStyle: const TextStyle(color: Colors.white54),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              validator: (v) {
                final parsed = double.tryParse(v?.trim() ?? '');
                if (parsed == null || parsed <= 0)
                  return 'Enter a valid amount';
                return null;
              },
            ),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.white70))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD6D77B),
                foregroundColor: Colors.black),
            onPressed: () async {
              if (!_formKey.currentState!.validate()) return;
              final box = Hive.box<BudgetModel>('budgetBox');
              final year = selectedMonth.year;
              final month = selectedMonth.month;
              final limit = double.parse(controller.text.trim());

              // SAFE: Get existing budget for this category/month
              BudgetModel? existingBudget;

              try {
                existingBudget = box.values.firstWhere(
                  (b) =>
                      b.categoryName.toLowerCase() ==
                          categoryName.toLowerCase() &&
                      b.year == year &&
                      b.month == month,
                );
              } catch (_) {
                existingBudget = null;
              }

              if (existingBudget != null) {
                existingBudget.limit = limit;
                await existingBudget.save();
              } else {
                await box.add(
                  BudgetModel(
                    categoryName: categoryName,
                    limit: limit,
                    year: year,
                    month: month,
                  ),
                );
              }

              Navigator.pop(ctx, true);
            },
            child: Text(existing == null ? 'Add' : 'Save'),
          ),
        ],
      );
    },
  );
}

//// details /////
///
///
///
///
///


Future<bool?> showBudgetDetailsDialog({
  required BuildContext context,
  required String categoryName,
  required DateTime selectedMonth,
}) {
  final Box<ExpenseModel> expenseBox = Hive.box<ExpenseModel>('expenseBox');
  final Box<BudgetModel> budgetBox = Hive.box<BudgetModel>('budgetBox');

  // ---------- Calculate usage ----------
  double sumFor(int year, int month) {
    double total = 0.0;

    for (final e in expenseBox.values) {
      final cat = (e.category ?? '').toLowerCase();
      if (cat == categoryName.toLowerCase() &&
          e.date.year == year &&
          e.date.month == month) {
        total += (e.amount ?? 0);
      }
    }

    return double.parse(total.toStringAsFixed(2));
  }

  final int year = selectedMonth.year;
  final int month = selectedMonth.month;

  final previousMonthDate =
      month == 1 ? DateTime(year - 1, 12) : DateTime(year, month - 1);

  final double currentSpent = sumFor(year, month);
  final double previousSpent =
      sumFor(previousMonthDate.year, previousMonthDate.month);

  // ---------- Find Budget (safe) ----------
  BudgetModel? budget;

  try {
    budget = budgetBox.values.firstWhere(
      (b) =>
          b.categoryName.toLowerCase() == categoryName.toLowerCase() &&
          b.year == year &&
          b.month == month,
    );
  } catch (e) {
    budget = null;
  }

  // ---------- Dialog ----------
  return showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        backgroundColor: const Color(0xFF232323),
        title: Text(
          categoryName,
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selected month: ${DateFormat('MMMM yyyy').format(selectedMonth)}',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 10),
            Text(
              'Current month spent: ₹${currentSpent.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              'Previous month spent: ₹${previousSpent.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),

            // Budget details
            if (budget != null) ...[
              Text(
                'Budget limit: ₹${budget.limit.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 6),
              if (currentSpent > budget.limit)
                Text(
                  'Over by ₹${(currentSpent - budget.limit).toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.redAccent),
                )
              else
                Text(
                  'Remaining ₹${(budget.limit - currentSpent).toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.greenAccent),
                ),
            ] else
              const Text(
                'No budget set for this month.',
                style: TextStyle(color: Colors.white70),
              ),
          ],
        ),

        // ---------- Actions ----------
        actions: [
          // Close
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Close',
              style: TextStyle(color: Colors.white70),
            ),
          ),

          // Delete
          if (budget != null)
            TextButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                      context: ctx,
                      builder: (c2) => AlertDialog(
                        backgroundColor: const Color(0xFF2C2C2C),
                        title: const Text(
                          'Delete Budget',
                          style: TextStyle(color: Colors.white),
                        ),
                        content: const Text(
                          'Are you sure you want to delete this budget?',
                          style: TextStyle(color: Colors.white70),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c2, false),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(c2, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                            ),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ) ??
                    false;

                if (!confirm) return;

                try {
                  await budget!.delete(); // SAFE DELETE
                  Navigator.pop(ctx, true); // return TRUE to refresh list
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Delete failed: $e")),
                  );
                }
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),

          // Edit
          TextButton(
            onPressed: () async {
              // open edit dialog ON TOP of this
              final changed = await showAddEditBudgetDialog(
                context: context,
                categoryName: categoryName,
                selectedMonth: selectedMonth,
                existing: budget,
              );

              // if edited => close details dialog too, return true to refresh
              if (changed == true) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text(
              'Edit',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    },
  );
}

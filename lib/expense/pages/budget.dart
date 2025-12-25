import 'package:ledger/expense/utils/budget_helpers.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models_expense/category_model.dart';
import '../models_expense/expense_model.dart';
import '../models_expense/budget_model.dart';

class BudgetListPage extends StatefulWidget {
  const BudgetListPage({super.key});
  @override
  State<BudgetListPage> createState() => _BudgetListPageState();
}

class _BudgetListPageState extends State<BudgetListPage> {
  late final Box<CategoryModel> _categoryBox;
  late final Box<ExpenseModel> _expenseBox;
  late final Box<BudgetModel> _budgetBox;

  DateTime _selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

  @override
  void initState() {
    super.initState();
    _categoryBox = Hive.box<CategoryModel>('categoryBox');
    _expenseBox = Hive.box<ExpenseModel>('expenseBox');
    _budgetBox = Hive.box<BudgetModel>('budgetBox');
  }

  double _sumSpentForCategory(String categoryName, int year, int month) {
    final lower = categoryName.toLowerCase();
    double sum = 0;
    for (final e in _expenseBox.values) {
      final eCat = (e.category ?? '').toLowerCase();
      if (eCat == lower) {
        final d = e.date;
        if (d.year == year && d.month == month) {
          sum += (e.amount ?? 0);
        }
      }
    }
    return double.parse(sum.toStringAsFixed(2));
  }

  BudgetModel? _getBudgetFor(String categoryName, int year, int month) {
    final lower = categoryName.toLowerCase();
    try {
      return _budgetBox.values.firstWhere(
        (b) =>
            b.categoryName.toLowerCase() == lower &&
            b.year == year &&
            b.month == month,
      );
    } catch (_) {
      return null;
    }
  }

  // open add/edit dialog
  Future<void> _openAddEdit(
    String categoryName, {
    BudgetModel? existing,
  }) async {
    final changed = await showAddEditBudgetDialog(
      context: context,
      categoryName: categoryName,
      selectedMonth: _selectedMonth,
      existing: existing,
    );

    if (changed == true) setState(() {});
  }

  Future<void> _openDetails(String categoryName) async {
    final changed = await showBudgetDetailsDialog(
      context: context,
      categoryName: categoryName,
      selectedMonth: _selectedMonth,
    );
    if (changed == true) setState(() {});
  }

  Widget _buildCard(CategoryModel cat) {
    final year = _selectedMonth.year;
    final month = _selectedMonth.month;
    final spent = _sumSpentForCategory(cat.name, year, month);
    final budget = _getBudgetFor(cat.name, year, month);
    final limit = budget?.limit ?? 0.0;

    return InkWell(
      onTap: () => _openDetails(cat.name),
      child: Card(
        color: const Color(0xFF232323),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cat.name,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 8),
              if (limit > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(
                      value: (spent / limit).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Colors.white12,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${(limit - spent) >= 0 ? '${(limit - spent).toStringAsFixed(0)} left' : '0 left'} out of ${limit.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        Text(
                          'Limit ${limit.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (spent > limit)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'inr ${(spent - limit).toStringAsFixed(0)} exceeded',
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'No budget set for ${DateFormat('MMM yyyy').format(_selectedMonth)}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    ElevatedButton(
                      onPressed: () => _openAddEdit(cat.name),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD6D77B),
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('Add budget'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B1B1B),
      appBar: AppBar(
        title: const Text('Budgets'),
        backgroundColor: const Color(0xFF2E2E2E),
      ),

      body: ValueListenableBuilder(
        valueListenable: _budgetBox.listenable(),
        builder: (context, Box<BudgetModel> box, _) {
          final year = _selectedMonth.year;
          final month = _selectedMonth.month;

          String normalize(String? s) {
            if (s == null) return '';
            final lower = s.trim().toLowerCase();

            final cleaned = lower.replaceAll(RegExp(r'[^a-z0-9]'), '');
            return cleaned;
          }

          bool isEmiInterestByNormalized(String normalized) {
            if (normalized.isEmpty) return false;
            if (normalized.contains('emiinterest')) return true;
            if (normalized.contains('loaninterest')) return true;
            if (normalized.contains('interestemi') ||
                normalized.contains('interestloan'))
              return true;
            if (normalized.contains('emi') && normalized.contains('interest'))
              return true;
            if (normalized.contains('loan') && normalized.contains('interest'))
              return true;
            return false;
          }

          final allBudgetsForMonth = box.values
              .where((b) => b.year == year && b.month == month)
              .toList();

          debugPrint(
            '--- budgets for $month/$year raw names: ${allBudgetsForMonth.map((b) => b.categoryName).toList()}',
          );
          debugPrint(
            '--- budgets for $month/$year normalized: ${allBudgetsForMonth.map((b) => normalize(b.categoryName)).toList()}',
          );

          // Filter out any budgets whose category (normalized) looks like EMI interest
          final budgetsForMonth = allBudgetsForMonth.where((b) {
            final n = normalize(b.categoryName);
            return !isEmiInterestByNormalized(n);
          }).toList();

          // If no budgets remain after excluding EMI interest
          if (budgetsForMonth.isEmpty) {
            return const Center(
              child: Text(
                "No budgets set.\nPlease set a budget.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            );
          }

          // Map budget items to categories (case-insensitive) and re-check
          final allCats = _categoryBox.values.toList();
          final categoriesWithBudget = <CategoryModel>[];

          for (final b in budgetsForMonth) {
            final bn = (b.categoryName ?? '').trim();
            final match = allCats.firstWhere(
              (c) => c.name.trim().toLowerCase() == bn.toLowerCase(),
              orElse: () => CategoryModel(name: bn),
            );
            final normalizedMatch = normalize(match.name);
            if (!isEmiInterestByNormalized(normalizedMatch)) {
              categoriesWithBudget.add(match);
            } else {
              // debug if a CategoryModel matched but was considered EMI interest
              debugPrint(
                'Excluded category (matched from categoryBox): ${match.name} (normalized: $normalizedMatch)',
              );
            }
          }

          final uniqueCats = {
            for (var c in categoriesWithBudget) c.name.trim().toLowerCase(): c,
          }.values.toList()..sort((a, b) => a.name.compareTo(b.name));

          if (uniqueCats.isEmpty) {
            return const Center(
              child: Text(
                "No budgets set.\nPlease set a budget.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 90, top: 12),
            itemCount: uniqueCats.length,
            itemBuilder: (_, i) => _buildCard(uniqueCats[i]),
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final chosen = await showModalBottomSheet<String>(
            context: context,
            backgroundColor: const Color(0xFF2C2C2C),
            builder: (_) {
              final cats = _categoryBox.values.toList()
                ..sort((a, b) => a.name.compareTo(b.name));
              return SizedBox(
                height: 360,
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'Choose category to add budget',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: cats.length,
                        itemBuilder: (cctx, idx) {
                          final c = cats[idx];
                          return ListTile(
                            title: Text(
                              c.name,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onTap: () => Navigator.pop(context, c.name),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );

          if (chosen != null) await _openAddEdit(chosen);
        },
        label: const Text('Add Budget'),
        icon: const Icon(Icons.add),
        backgroundColor: const Color(0xFF2E2E2E),
      ),
    );
  }
}

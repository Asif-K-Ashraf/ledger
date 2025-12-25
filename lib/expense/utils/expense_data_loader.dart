import 'package:ledger/expense/models_expense/expense_category_data.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Use your package imports exactly as in main.dart
import 'package:ledger/expense/models_expense/category_model.dart';
import 'package:ledger/expense/models_expense/expense_model.dart';
// import 'expense_category_data.dart'; // DTO from earlier (or import its package path)

final List<Color> _defaultPalette = [
  Colors.red,
  Colors.blue,
  Colors.green,
  Colors.yellow,
  Colors.purple,
  Colors.orange,
  Colors.teal,
  Colors.cyan,
  Colors.pink,
  Colors.amber,
  Colors.lime,
  Colors.brown,
  Colors.indigo,
  Colors.deepPurple,
  Colors.deepOrange,
];

/// Loads category summary from Hive using the box names in your main.dart.
/// - expenseBox = 'expenseBox'
/// - categoryBox = 'categoryBox'
Future<List<ExpenseCategoryData>> loadCategorySummary() async {
  // Ensure boxes are open (main.dart should already open them, but be robust)
  if (!Hive.isBoxOpen('expenseBox')) {
    await Hive.openBox<ExpenseModel>('expenseBox');
  }
  if (!Hive.isBoxOpen('categoryBox')) {
    await Hive.openBox<CategoryModel>('categoryBox');
  }

  final Box<ExpenseModel> expenseBox = Hive.box<ExpenseModel>('expenseBox');
  final Box<CategoryModel> categoryBox = Hive.box<CategoryModel>('categoryBox');

  // Sum amounts per category name
  final Map<String, double> totals = {};
  for (final e in expenseBox.values) {
    // defensive: skip null / bad values
    final String catRaw = (e.category ?? '').toString().trim();
    if (catRaw.isEmpty) continue;
    totals[catRaw] = (totals[catRaw] ?? 0) + (e.amount ?? 0);
  }

  final List<ExpenseCategoryData> result = [];

  for (final entry in totals.entries) {
    final String catName = entry.key;
    final double amount = entry.value;

    // SAFELY find a matching CategoryModel (no firstWhere with orElse: null)
    CategoryModel? catModel;
    for (final c in categoryBox.values) {
      if (c.name.trim().toLowerCase() == catName.toLowerCase()) {
        catModel = c;
        break;
      }
    }

    Color color;
    if (catModel != null) {
      // If you added colorHex field to CategoryModel, use it if present.
      try {
        final dynamic dyn = catModel as dynamic;
        final int? colorHex = dyn.colorHex as int?;
        if (colorHex != null) {
          color = Color(colorHex);
        } else {
          final idx = (catName.hashCode.abs()) % _defaultPalette.length;
          color = _defaultPalette[idx];
        }
      } catch (_) {
        // CategoryModel doesn't have colorHex — use deterministic palette
        final idx = (catName.hashCode.abs()) % _defaultPalette.length;
        color = _defaultPalette[idx];
      }
    } else {
      // No CategoryModel found — deterministic color by name
      final idx = (catName.hashCode.abs()) % _defaultPalette.length;
      color = _defaultPalette[idx];
    }

    result.add(
      ExpenseCategoryData(name: catName, amount: amount, color: color),
    );
  }

  // Sort by amount desc
  result.sort((a, b) => b.amount.compareTo(a.amount));
  return result;
}

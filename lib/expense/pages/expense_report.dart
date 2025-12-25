import 'package:ledger/expense/models_expense/category_model.dart';
import 'package:ledger/expense/pages/budget.dart';
import 'package:ledger/expense/pages/history.dart';
import 'package:ledger/widget/appbar_ui.dart';
import 'package:ledger/widget/custom_ledger_card.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ledger/expense/models_expense/expense_model.dart';
import 'package:intl/intl.dart';

class ExpenseReportPage extends StatefulWidget {
  const ExpenseReportPage({Key? key}) : super(key: key);

  @override
  State<ExpenseReportPage> createState() => _ExpenseReportPageState();
}

class _ExpenseReportPageState extends State<ExpenseReportPage> {
  List<CategoryModel> _categories = [];
  List<ExpenseModel> _expenses = [];
  String _selectedCategory = 'All';
  DateTime _currentMonth = DateTime.now();
  DateTimeRange? _customRange;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// 🔹 Load categories and expenses
  Future<void> _loadData() async {
    final categoryBox = await Hive.openBox<CategoryModel>('categoryBox');
    final expenseBox = await Hive.openBox<ExpenseModel>('expenseBox');

    setState(() {
      _categories = categoryBox.values.toList();
      _expenses = expenseBox.values.toList();
    });
  }

  /// 🔹 Filter expenses based on selected category and date range
  List<ExpenseModel> get _filteredExpenses {
    List<ExpenseModel> filtered = _expenses;

    // Filter by category
    if (_selectedCategory.isNotEmpty && _selectedCategory != 'All') {
      filtered = filtered
          .where(
            (e) =>
                e.category.toLowerCase().trim() ==
                _selectedCategory.toLowerCase().trim(),
          )
          .toList();
    }

    // Filter by custom date range or month
    if (_customRange != null) {
      final start = _customRange!.start;
      final end = _customRange!.end;
      filtered = filtered
          .where(
            (e) =>
                e.date.isAfter(start.subtract(const Duration(days: 1))) &&
                e.date.isBefore(end.add(const Duration(days: 1))),
          )
          .toList();
    } else {
      filtered = filtered
          .where(
            (e) =>
                e.date.month == _currentMonth.month &&
                e.date.year == _currentMonth.year,
          )
          .toList();
    }

    return filtered;
  }

  void _changeMonth(int direction) {
    setState(() {
      _customRange = null;
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + direction,
      );
    });
  }

  Future<void> _pickCustomDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange:
          _customRange ??
          DateTimeRange(
            start: DateTime.now().subtract(const Duration(days: 7)),
            end: DateTime.now(),
          ),
    );
    if (picked != null) {
      setState(() => _customRange = picked);
    }
  }

  void _navigateToBudgetPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BudgetListPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthName = DateFormat('MMM yyyy').format(_currentMonth);
    final dateRangeText = _customRange == null
        ? monthName
        : '${DateFormat('dd MMM').format(_customRange!.start)} - ${DateFormat('dd MMM yyyy').format(_customRange!.end)}';

    return Scaffold(
      backgroundColor: const Color(0xFF1B1B1B),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: SizedBox(height: 10),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            // 🔹 Report Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF2E2E2E),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Reports',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_left,
                          color: Colors.white70,
                        ),
                        onPressed: () => _changeMonth(-1),
                      ),
                      Text(
                        dateRangeText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_right,
                          color: Colors.white70,
                        ),
                        onPressed: () => _changeMonth(1),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.calendar_today,
                          color: Colors.white,
                        ),
                        onPressed: _pickCustomDateRange,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 🔹 Category Dropdown + Budget Button
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    dropdownColor: const Color(0xFF2E2E2E),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF2E2E2E),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: 'All',
                        child: Text('All Categories'),
                      ),
                      ..._categories.map(
                        (c) => DropdownMenuItem(
                          value: c.name,
                          child: Text(c.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedCategory = value ?? 'All');
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E2E2E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _navigateToBudgetPage,
                  icon: const Icon(
                    Icons.account_balance_wallet,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "Budget",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 🔹 Expense List
            Expanded(
              child: _filteredExpenses.isEmpty
                  ? const Center(
                      child: Text(
                        'No data found',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredExpenses.length,
                      itemBuilder: (context, index) {
                        final expense = _filteredExpenses[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CustomLedgerCard(
                            title: expense.category,
                            subtitle: DateFormat(
                              'dd MMM yyyy',
                            ).format(expense.date),
                            trailing: '₹ ${expense.amount.toStringAsFixed(2)}',
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // 🔹 FAB for History
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2E2E2E),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TransactionHistoryPage()),
          );
        },
        child: const Icon(Icons.history, color: Colors.white),
      ),
    );
  }
}

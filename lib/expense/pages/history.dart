import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:ledger/expense/models_expense/expense_model.dart';
import 'package:ledger/expense/models_expense/income_model.dart';
import 'package:ledger/widget/custom_ledger_card.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final expenseBox = await Hive.openBox<ExpenseModel>('expenseBox');
    final incomeBox = await Hive.openBox<IncomeModel>('incomeBox');

    final expenses = expenseBox.values.map((e) {
      return {
        'type': 'Expense',
        'category': e.category,
        'amount': e.amount,
        'date': e.date,
      };
    }).toList();

    final incomes = incomeBox.values.map((i) {
      return {
        'type': 'Income',
        'category': i.category,
        'amount': i.amount,
        'date': i.date,
      };
    }).toList();

    // ✅ Merge both and safely sort by date (descending)
    final allTransactions = [...incomes, ...expenses];
    allTransactions.sort((a, b) {
      final aDate = a['date'] as DateTime?;
      final bDate = b['date'] as DateTime?;

      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1; // null dates go last
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });

    setState(() => _transactions = allTransactions);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B1B1B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E2E2E),
        title: const Text('Transaction History'),
      ),
      body: _transactions.isEmpty
          ? const Center(
              child: Text(
                'No transactions found',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _transactions.length,
              itemBuilder: (context, index) {
                final tx = _transactions[index];
                final date = tx['date'] as DateTime?;
                final formattedDate = date != null
                    ? DateFormat('dd MMM yyyy').format(date)
                    : 'No date';

                final isIncome = tx['type'] == 'Income';
                final amountSign = isIncome ? '+' : '-';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CustomLedgerCard(
                    title: tx['category'] ?? 'Unknown',
                    subtitle: '$formattedDate • ${tx['type']}',
                    trailing:
                        '$amountSign ₹${tx['amount']?.toStringAsFixed(2) ?? '0.00'}',
                  ),
                );
              },
            ),
    );
  }
}

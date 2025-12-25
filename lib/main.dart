import 'package:ledger/expense/models_expense/bank_model.dart';
import 'package:ledger/expense/models_expense/budget_model.dart';
import 'package:ledger/expense/models_expense/category_model.dart';
import 'package:ledger/expense/models_expense/expense_model.dart';
import 'package:ledger/expense/models_expense/income_model.dart';
import 'package:ledger/expense/models_expense/loan_model.dart';
import 'package:ledger/expense/models_expense/loan_repayment_history_model.dart';
import 'package:ledger/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(BankModelAdapter());
  Hive.registerAdapter(LoanModelAdapter());
  Hive.registerAdapter(ExpenseModelAdapter());
  Hive.registerAdapter(CategoryModelAdapter());
  Hive.registerAdapter(IncomeModelAdapter());
  Hive.registerAdapter(LoanRepaymentHistoryModelAdapter());
  Hive.registerAdapter(BudgetModelAdapter());

  await Hive.openBox<BankModel>('bankBox');
  await Hive.openBox<LoanModel>('loanBox');
  await Hive.openBox<String>('personBox');
  await Hive.openBox<CategoryModel>('categoryBox');
  await Hive.openBox<IncomeModel>('incomeBox');
  await Hive.openBox<ExpenseModel>('expenseBox');
  await Hive.openBox<LoanRepaymentHistoryModel>('loanHistoryBox');
  await Hive.openBox<BudgetModel>('budgetBox');

  final loanBox = Hive.box<LoanModel>('loanBox');
  for (var loan in loanBox.values) {
    if (loan.repaidAmount >= loan.principalAmount - 0.01 && !loan.isCompleted) {
      loan.isCompleted = true;
      await loan.save();
    }
  }
  // final categoryBox = Hive.box<CategoryModel>('categoryBox');
  // await categoryBox.clear();

  await addDefaultCategories();

  runApp(const MyApp());
}

Future<void> addDefaultCategories() async {
  final box = Hive.box<CategoryModel>('categoryBox');

  final defaultCategories = [
    "Groceries",
    "Food",
    "Fashion",
    "Transportation",
    "Entertainment",
    "Health",
    "Education",
  ];

  for (final name in defaultCategories) {
    final exists = box.values.any(
      (cat) => cat.name.toLowerCase() == name.toLowerCase(),
    );
    if (!exists) {
      await box.add(CategoryModel(name: name));
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: SplashScreen(),
    );
  }
}

import 'package:ledger/expense/models_expense/category_model.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models_expense/expense_model.dart';
import '../models_expense/loan_model.dart';
import '../models_expense/loan_repayment_history_model.dart';
import 'loan_calculations.dart';

class LoanFunctions {
  static final Box<LoanModel> _loanBox = Hive.box<LoanModel>('loanBox');
  static final Box<ExpenseModel> _expenseBox = Hive.box<ExpenseModel>(
    'expenseBox',
  );
  static final Box<LoanRepaymentHistoryModel> _historyBox =
      Hive.box<LoanRepaymentHistoryModel>('loanHistoryBox');
  static final Box<CategoryModel> _categoryBox = Hive.box<CategoryModel>(
    'categoryBox',
  );

  /// ---------------- ADD NEW LOAN ----------------
  static Future<void> addLoan({
    required String personName,
    required double principalAmount,
    required double annualInterestRate,
    required int? tenureMonths,
    required bool isEmi,
    required DateTime date,
    required DateTime dueDate,
    required bool isBorrowed,
  }) async {
    double totalRepayable = principalAmount;
    double? emiAmount;

    if (isEmi && tenureMonths != null) {
      emiAmount = calculateEmi(
        principal: principalAmount,
        annualRate: annualInterestRate,
        months: tenureMonths,
      );
      totalRepayable = calculateTotalRepayable(emiAmount, tenureMonths);
    }

    final newLoan = LoanModel(
      personName: personName,
      principalAmount: principalAmount,
      totalRepayable: totalRepayable,
      date: date,
      dueDate: dueDate,
      isEMI: isEmi,
      tenure: tenureMonths,
      emiAmount: emiAmount,
      repaidAmount: 0,
      annualInterestRate: annualInterestRate,
      isBorrowed: isBorrowed,
    );

    await _loanBox.add(newLoan);
  }

  /// ---------------- REPAY LOAN ----------------
  static Future<void> repayLoan({
    required int loanKey,
    required double repaymentAmount,
  }) async {
    final loan = _loanBox.get(loanKey);
    if (loan == null) return;

    double interestThisMonth = 0;
    double principalPaid = repaymentAmount;

    // 🔹 Calculate monthly interest & principal split
    if (loan.isEMI && loan.annualInterestRate > 0) {
      final monthlyRate = loan.annualInterestRate / 12 / 100;
      interestThisMonth = loan.remainingPrincipal * monthlyRate;
      interestThisMonth = double.parse(interestThisMonth.toStringAsFixed(2));
      principalPaid = repaymentAmount - interestThisMonth;
      if (principalPaid < 0) principalPaid = 0;
    }

    // 🔹 Update repaid amount and loan status
    loan.repaidAmount += principalPaid;
    if (loan.repaidAmount > loan.principalAmount) {
      loan.repaidAmount = loan.principalAmount;
    }

    // 🔹 Save repayment history (for tracking)
    await _historyBox.add(
      LoanRepaymentHistoryModel(
        personName: loan.personName,
        repayedAmount: repaymentAmount,
        principalPaid: principalPaid,
        interestPaid: loan.isEMI ? interestThisMonth : null,
        date: DateTime.now(),
        isEmi: loan.isEMI,
      ),
    );

    // ✅ Only handle the EMI Interest category
    final String interestCategory = loan.isBorrowed
        ? "EMI Interest (Paid)"
        : "EMI Interest (Received)";

    // Check if category exists, else add it
    final existingInterestCategory = _categoryBox.values.firstWhere(
      (cat) => cat.name == interestCategory,
      orElse: () => CategoryModel(name: ''),
    );

    if (existingInterestCategory.name.isEmpty) {
      await _categoryBox.add(CategoryModel(name: interestCategory));
    }

    // 🔹 Add only the interest as expense
    if (loan.isEMI && interestThisMonth > 0) {
      await _expenseBox.add(
        ExpenseModel(
          amount: interestThisMonth,
          category: interestCategory,
          date: DateTime.now(),
          notes: loan.isBorrowed
              ? "Interest paid to ${loan.personName}"
              : "Interest received from ${loan.personName}",
        ),
      );
    }

    // ✅ Mark loan as completed accurately
    if (loan.repaidAmount >= loan.principalAmount - 0.01) {
      loan.repaidAmount = loan.principalAmount;
      loan.isCompleted = true;
    }

    await loan.save();
  }

  /// ---------------- REPAYMENT HISTORY ----------------
  static List<LoanRepaymentHistoryModel> getHistoryForPerson(String person) {
    return _historyBox.values.where((h) => h.personName == person).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}

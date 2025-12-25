import 'package:ledger/expense/utils/loan_function.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ledger/expense/models_expense/loan_model.dart';

class LoanHistoryDetailsPage extends StatelessWidget {
  final LoanModel loan;
  const LoanHistoryDetailsPage({super.key, required this.loan});

  @override
  Widget build(BuildContext context) {
    final history = LoanFunctions.getHistoryForPerson(loan.personName);
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Scaffold(
      backgroundColor: const Color(0xFF1B1B1B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E2E2E),
        title: Text(
          loan.personName,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLoanSummary(currency),
            const SizedBox(height: 20),
            const Text(
              "Repayment History",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Divider(color: Colors.white24),
            history.isEmpty
                ? const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(
                      child: Text(
                        "No repayments found.",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  )
                : Column(
                    children: history.map((h) {
                      return Card(
                        color: const Color(0xFF2E2E2E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(
                            "₹${h.repayedAmount.toStringAsFixed(2)}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            "Date: ${DateFormat('dd MMM yyyy').format(h.date)}\n"
                            "${h.isEmi ? 'EMI Payment' : 'Normal Payment'}",
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: h.interestPaid != null
                              ? Text(
                                  "Interest: ₹${h.interestPaid!.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                    color: Colors.amberAccent,
                                    fontSize: 12,
                                  ),
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoanSummary(NumberFormat currency) {
    final remaining = loan.principalAmount - loan.repaidAmount;
    return Card(
      color: const Color(0xFF2E2E2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loan.isCompleted ? "✅ Loan Completed" : "🕒 Active Loan",
              style: TextStyle(
                color: loan.isCompleted
                    ? Colors.greenAccent
                    : Colors.amberAccent,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Principal: ${currency.format(loan.principalAmount)}",
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              "Repaid: ${currency.format(loan.repaidAmount)}",
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              "Remaining: ${currency.format(remaining)}",
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              "Interest: ${loan.annualInterestRate.toStringAsFixed(2)}%",
              style: const TextStyle(color: Colors.white70),
            ),
            if (loan.isEMI && loan.emiAmount != null)
              Text(
                "EMI: ${currency.format(loan.emiAmount)}",
                style: const TextStyle(color: Colors.white70),
              ),
            const SizedBox(height: 8),
            Text(
              "Start Date: ${DateFormat('dd MMM yyyy').format(loan.date)}",
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              "Due Date: ${DateFormat('dd MMM yyyy').format(loan.dueDate)}",
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:ledger/expense/pages/loan/history_details.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ledger/expense/models_expense/loan_model.dart';

class LoanHistoryPage extends StatelessWidget {
  const LoanHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loanBox = Hive.box<LoanModel>('loanBox');
    final loans = loanBox.values.toList();

    return Scaffold(
      backgroundColor: const Color(0xFF1B1B1B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E2E2E),
        title: const Text(
          "Loan History",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: loanBox.listenable(),
        builder: (context, Box<LoanModel> box, _) {
          final allLoans = box.values.toList();
          if (allLoans.isEmpty) {
            return const Center(
              child: Text(
                "No loans found.",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            );
          }

          // Sort recent first
          allLoans.sort((a, b) => b.date.compareTo(a.date));

          return ListView.builder(
            itemCount: allLoans.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final loan = allLoans[index];
              final remaining = loan.principalAmount - loan.repaidAmount;
              final status = loan.isCompleted ? "Completed" : "Active";

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LoanHistoryDetailsPage(loan: loan),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E2E2E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loan.personName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${loan.isBorrowed ? "Borrowed" : "Lended"} • $status",
                              style: TextStyle(
                                color: loan.isCompleted
                                    ? Colors.greenAccent
                                    : Colors.amberAccent,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              loan.isCompleted
                                  ? "Fully repaid ₹${loan.totalRepayable.toStringAsFixed(2)}"
                                  : "Remaining: ₹${remaining.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Icon(
                      //   loan.isCompleted
                      //       ? Icons.check_circle_outline
                      //       : Icons.payments_outlined,
                      //   color: loan.isCompleted
                      //       ? Colors.greenAccent
                      //       : Colors.amberAccent,
                      // ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

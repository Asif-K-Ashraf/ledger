import 'package:ledger/expense/pages/loan/loan_history.dart';
import 'package:ledger/expense/pages/loan/loan_history_page.dart';
import 'package:ledger/expense/pages/loan/repyment_page.dart';
import 'package:ledger/widget/drawer_ui.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ledger/expense/models_expense/loan_model.dart';
import 'package:intl/intl.dart';

class LoanDetailsPage extends StatefulWidget {
  const LoanDetailsPage({super.key});

  @override
  State<LoanDetailsPage> createState() => _LoanDetailsPageState();
}

class _LoanDetailsPageState extends State<LoanDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() => _currentTabIndex = _tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBorrowed =
        _currentTabIndex == 0; // Tab 0 = Borrowed, Tab 1 = Lended

    return Scaffold(
      drawer: DrawerUi(),
      backgroundColor: const Color(0xFF1B1B1B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E2E2E),
        title: const Text(
          "Loan Details",
          style: TextStyle(color: Colors.white),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.amber,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Borrowed"),
            Tab(text: "Lended"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [BorrowedLoansTab(), LendedLoansTab()],
      ),

      // ✅ Floating buttons that change dynamically by tab
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: "fab_history",
            backgroundColor: const Color(0xFFD6D77B),
            icon: const Icon(Icons.history, color: Colors.black),
            label: const Text(
              "History",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () => _openLoanHistory(context, isBorrowed),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: "fab_repay",
            backgroundColor: const Color(0xFFD6D77B),
            icon: Icon(
              isBorrowed ? Icons.payments_outlined : Icons.payments_outlined,
              color: Colors.black,
            ),
            label: Text(
              isBorrowed ? "Payment" : "Payment",
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RepayLoanPage(
                    loanType: isBorrowed ? "Borrowed" : "Lended",
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// 🧾 Opens loan history selection dialog
  // Future<void> _openLoanHistory(BuildContext context, bool isBorrowed) async {
  //   final loanBox = Hive.box<LoanModel>('loanBox');
  //   final loans = loanBox.values
  //       .where((l) => isBorrowed ? l.isBorrowed : !l.isBorrowed)
  //       .toList();

  //   if (loans.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           isBorrowed
  //               ? "No borrowed loan history found."
  //               : "No lended loan history found.",
  //         ),
  //       ),
  //     );
  //     return;
  //   }

  //   final selected = await showDialog<LoanModel>(
  //     context: context,
  //     builder: (ctx) => AlertDialog(
  //       backgroundColor: const Color(0xFF2E2E2E),
  //       title: Text(
  //         isBorrowed ? "Select Borrowed Loan" : "Select Lended Loan",
  //         style: const TextStyle(color: Colors.white),
  //       ),
  //       content: SizedBox(
  //         width: double.maxFinite,
  //         child: ListView.builder(
  //           shrinkWrap: true,
  //           itemCount: loans.length,
  //           itemBuilder: (context, index) {
  //             final l = loans[index];
  //             return ListTile(
  //               title: Text(l.personName,
  //                   style: const TextStyle(color: Colors.white)),
  //               subtitle: Text(
  //                 "Remaining: ₹${l.remainingPrincipal.toStringAsFixed(2)}",
  //                 style: const TextStyle(color: Colors.white70),
  //               ),
  //               onTap: () => Navigator.pop(context, l),
  //             );
  //           },
  //         ),
  //       ),
  //     ),
  //   );

  //   if (selected != null) {
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (_) => LoanHistoryPage(loan: selected, isBorrowed: isBorrowed),
  //       ),
  //     );
  //   }
  // }

  /// 🧾 Opens full loan history page showing all active & completed loans
  Future<void> _openLoanHistory(BuildContext context, bool isBorrowed) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LoanHistoryPage(), // ✅ just open the page
      ),
    );
  }
}

/// ----------------- BORROWED TAB -----------------
class BorrowedLoansTab extends StatelessWidget {
  const BorrowedLoansTab({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<LoanModel>('loanBox');

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<LoanModel> loanBox, _) {
        // ✅ Only show active borrowed loans
        final borrowedLoans = loanBox.values
            .where((l) => l.isBorrowed && !l.isCompleted)
            .toList();

        if (borrowedLoans.isEmpty) {
          return const Center(
            child: Text(
              "No active borrowed loans.",
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: borrowedLoans.length,
          itemBuilder: (context, index) {
            final loan = borrowedLoans[index];
            return LoanCard(loan: loan, isBorrowed: true);
          },
        );
      },
    );
  }
}

////// ----------------- LENDED TAB -----------------
class LendedLoansTab extends StatelessWidget {
  const LendedLoansTab({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<LoanModel>('loanBox');

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<LoanModel> loanBox, _) {
        // ✅ Only show active lended loans
        final lendedLoans = loanBox.values
            .where((l) => !l.isBorrowed && !l.isCompleted)
            .toList();

        if (lendedLoans.isEmpty) {
          return const Center(
            child: Text(
              "No active lended loans.",
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: lendedLoans.length,
          itemBuilder: (context, index) {
            final loan = lendedLoans[index];
            return LoanCard(loan: loan, isBorrowed: false);
          },
        );
      },
    );
  }
}

/// ----------------- REUSABLE CARD -----------------
class LoanCard extends StatelessWidget {
  final LoanModel loan;
  final bool isBorrowed;

  const LoanCard({super.key, required this.loan, required this.isBorrowed});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2E2E2E),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loan.personName,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isBorrowed
                ? "Principal: ₹${loan.principalAmount.toStringAsFixed(2)}\n"
                      "EMI: ₹${loan.emiAmount?.toStringAsFixed(2) ?? '—'}\n"
                      "Interest: ${loan.annualInterestRate.toStringAsFixed(2)}%\n"
                      "Due: ${DateFormat('dd MMM yyyy').format(loan.dueDate)}"
                : "Amount: ₹${loan.principalAmount.toStringAsFixed(2)}\n"
                      "Due: ${DateFormat('dd MMM yyyy').format(loan.dueDate)}",
            style: const TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 10),
          Text(
            "Remaining: ₹${loan.remainingPrincipal.toStringAsFixed(2)}",
            style: const TextStyle(
              color: Colors.amber,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

// import 'package:ledger/widget/drawer_ui.dart';
// import 'package:flutter/material.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:ledger/expense/models_expense/loan_model.dart';
// import 'package:ledger/expense/models_expense/loan_repayment_history_model.dart';
// import 'package:intl/intl.dart';

// class LoanHistoryPage extends StatelessWidget {
//   final LoanModel loan;
//   final bool isBorrowed; // ✅ Added for your LoanDetailsPage navigation

//   const LoanHistoryPage({
//     super.key,
//     required this.loan,
//     required this.isBorrowed,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final historyBox = Hive.box<LoanRepaymentHistoryModel>('loanHistoryBox');

//     final histories = historyBox.values
//         .where((h) => h.personName == loan.personName)
//         .toList()
//       ..sort((a, b) => b.date.compareTo(a.date));

//     final double totalPaid = histories.fold(0.0, (s, h) => s + h.repayedAmount);
//     final double totalPrincipal = histories.fold(0.0, (s, h) => s + h.principalPaid);
//     final double totalInterest =
//         histories.fold(0.0, (s, h) => s + (h.interestPaid ?? 0));

//     return Scaffold(
//       drawer: DrawerUi(),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF2E2E2E),
//         title: Text(isBorrowed ? "Borrowed Loan History" : "Lended Loan History"),
//       ),
//       backgroundColor: const Color(0xFF1B1B1B),
//       body: histories.isEmpty
//           ? const Center(
//               child: Text(
//                 "No repayment history found.",
//                 style: TextStyle(color: Colors.white70),
//               ),
//             )
//           : ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 // Summary section
//                 Container(
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF2E2E2E),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         "Summary",
//                         style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold),
//                       ),
//                       const SizedBox(height: 10),
//                       _summaryRow("Total Paid", "₹${totalPaid.toStringAsFixed(2)}"),
//                       _summaryRow("Principal Paid",
//                           "₹${totalPrincipal.toStringAsFixed(2)}"),
//                       _summaryRow(
//                           "Interest Paid", "₹${totalInterest.toStringAsFixed(2)}"),
//                       _summaryRow("Remaining Principal",
//                           "₹${loan.remainingPrincipal.toStringAsFixed(2)}"),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 16),

//                 // Repayment history list
//                 ...histories.map((h) {
//                   final tagText = isBorrowed ? "Paid" : "Received";
//                   final tagColor =
//                       isBorrowed ? Colors.redAccent : Colors.greenAccent;
//                   return Card(
//                     color: const Color(0xFF2E2E2E),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     margin: const EdgeInsets.symmetric(vertical: 8),
//                     child: ListTile(
//                       title: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             "₹${h.repayedAmount.toStringAsFixed(2)}",
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 8, vertical: 4),
//                             decoration: BoxDecoration(
//                               color: tagColor.withOpacity(0.15),
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             child: Text(
//                               tagText,
//                               style: TextStyle(
//                                 color: tagColor,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       subtitle: Padding(
//                         padding: const EdgeInsets.only(top: 6),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "Principal: ₹${h.principalPaid.toStringAsFixed(2)}",
//                               style: const TextStyle(color: Colors.white70),
//                             ),
//                             if (h.isEmi && (h.interestPaid ?? 0) > 0)
//                               Text(
//                                 "Interest: ₹${h.interestPaid!.toStringAsFixed(2)}",
//                                 style: const TextStyle(color: Colors.white70),
//                               ),
//                             Text(
//                               "Date: ${DateFormat('dd MMM yyyy').format(h.date)}",
//                               style: const TextStyle(color: Colors.white70),
//                             ),
//                             if (h.isEmi)
//                               const Padding(
//                                 padding: EdgeInsets.only(top: 4.0),
//                                 child: Text(
//                                   "EMI Payment",
//                                   style: TextStyle(
//                                       color: Colors.amber, fontSize: 12),
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   );
//                 }),
//               ],
//             ),
//     );
//   }

//   Widget _summaryRow(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(title, style: const TextStyle(color: Colors.white70)),
//           Text(value,
//               style: const TextStyle(
//                   color: Colors.white, fontWeight: FontWeight.w600)),
//         ],
//       ),
//     );
//   }
// }

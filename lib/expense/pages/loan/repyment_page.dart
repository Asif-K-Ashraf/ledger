import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ledger/expense/models_expense/loan_model.dart';
import 'package:ledger/expense/utils/loan_function.dart';
import 'package:ledger/widget/input.dart';
import 'package:intl/intl.dart';

class RepayLoanPage extends StatefulWidget {
  final String loanType; // "Borrowed" or "Lended"

  const RepayLoanPage({super.key, required this.loanType});

  @override
  State<RepayLoanPage> createState() => _RepayLoanPageState();
}

class _RepayLoanPageState extends State<RepayLoanPage> {
  LoanModel? _selectedLoan;
  final _repayAmountController = TextEditingController();
  DateTime? _repayDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _repayAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _repayDate = picked);
    }
  }

  Future<void> _confirmRepayment() async {
    if (_selectedLoan == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select a loan.")));
      return;
    }

    if (_repayDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a payment date.")),
      );
      return;
    }

    // ✅ Auto-fill EMI if empty and applicable
    if (_selectedLoan!.isEMI &&
        (_repayAmountController.text.isEmpty ||
            double.tryParse(_repayAmountController.text) == 0)) {
      _repayAmountController.text = (_selectedLoan!.emiAmount ?? 0)
          .toStringAsFixed(2);
    }

    final repaymentAmount = double.tryParse(_repayAmountController.text) ?? 0;
    if (repaymentAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid repayment amount.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final loanBox = Hive.box<LoanModel>('loanBox');
      final loanIndex = loanBox.values.toList().indexOf(_selectedLoan!);
      final loanKey = loanBox.keyAt(loanIndex);

      await LoanFunctions.repayLoan(
        loanKey: loanKey,
        repaymentAmount: repaymentAmount,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            widget.loanType == "Borrowed"
                ? "Repayment of ₹${repaymentAmount.toStringAsFixed(2)} made to ${_selectedLoan!.personName}"
                : "Payment of ₹${repaymentAmount.toStringAsFixed(2)} received from ${_selectedLoan!.personName}",
          ),
        ),
      );

      Future.delayed(const Duration(milliseconds: 700), () {
        Navigator.pop(context, true); // Return true to trigger refresh
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loanBox = Hive.box<LoanModel>('loanBox');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E2E2E),
        title: Text(
          widget.loanType == "Borrowed" ? "Repay Loan" : "Receive Payment",
        ),
      ),
      backgroundColor: const Color(0xFF1B1B1B),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ValueListenableBuilder(
          valueListenable: loanBox.listenable(),
          builder: (context, Box<LoanModel> box, _) {
            final filteredLoans = box.values.where((loan) {
              if (loan.repaidAmount >= loan.principalAmount) return false;
              if (widget.loanType == "Borrowed") return loan.isBorrowed;
              return !loan.isBorrowed;
            }).toList();

            if (filteredLoans.isEmpty) {
              return const Center(
                child: Text(
                  "No active loans found.",
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            return ListView(
              children: [
                DropdownButtonFormField<LoanModel>(
                  value: filteredLoans.contains(_selectedLoan)
                      ? _selectedLoan
                      : null,
                  items: filteredLoans
                      .map(
                        (loan) => DropdownMenuItem(
                          value: loan,
                          child: Text(
                            "${loan.personName} - ₹${loan.remainingPrincipal.toStringAsFixed(2)} left",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (loan) {
                    setState(() {
                      _selectedLoan = loan;
                      // ✅ Auto-fill EMI if applicable
                      if (loan != null &&
                          loan.isEMI &&
                          (loan.emiAmount ?? 0) > 0) {
                        _repayAmountController.text = loan.emiAmount!
                            .toStringAsFixed(2);
                      } else {
                        _repayAmountController.clear();
                      }
                    });
                  },
                  dropdownColor: const Color(0xFF2C2C2C),
                  decoration: InputDecoration(
                    labelText: widget.loanType == "Borrowed"
                        ? "Select Loan Taken"
                        : "Select Loan Given",
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: const Color(0x73423F3F),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 🔹 Date Picker
                TextFormField(
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: InputDecoration(
                    labelText: _repayDate == null
                        ? "Select Payment Date"
                        : DateFormat('dd MMM yyyy').format(_repayDate!),
                    filled: true,
                    fillColor: const Color(0x73423F3F),
                    labelStyle: const TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 🔹 Amount input (auto-filled for EMI)
                Inputf(
                  controller: _repayAmountController,
                  label: widget.loanType == "Borrowed"
                      ? "Amount to Repay"
                      : "Amount Received",
                  keyboardType: TextInputType.number,
                ),

                const SizedBox(height: 30),

                // 🔹 Confirm Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _confirmRepayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD6D77B),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.black,
                          ),
                        )
                      : Text(
                          widget.loanType == "Borrowed"
                              ? "Confirm Repayment"
                              : "Confirm Received",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

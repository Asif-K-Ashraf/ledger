import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ledger/expense/models_expense/loan_model.dart';
import 'package:ledger/expense/utils/loan_calculations.dart';
import 'package:ledger/expense/utils/loan_function.dart';
import 'package:ledger/widget/input.dart';

class AddLoanPage extends StatefulWidget {
  const AddLoanPage({super.key});

  @override
  State<AddLoanPage> createState() => _AddLoanPageState();
}

class _AddLoanPageState extends State<AddLoanPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _emiController = TextEditingController();
  final _tenureController = TextEditingController();

  DateTime? _loanDate, _dueDate, _emiDueDate;
  bool _isEMI = false;
  String _loanType = "Borrowing"; // Default selection
  String? _selectedPerson;

  @override
  void dispose() {
    _amountController.dispose();
    _emiController.dispose();
    _tenureController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(String type) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (type == "loan") _loanDate = picked;
        if (type == "due") _dueDate = picked;
        if (type == "emi") _emiDueDate = picked;
      });
    }
  }

  Future<void> _addPersonDialog() async {
    final TextEditingController personController = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2E2E2E),
        title: const Text(
          "Add New Person",
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: personController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Enter name",
            hintStyle: TextStyle(color: Colors.white70),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (personController.text.trim().isNotEmpty) {
                final personBox = Hive.box<String>('personBox');
                await personBox.add(personController.text.trim());
                Navigator.pop(context);
                setState(() {});
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD6D77B),
            ),
            child: const Text("Save", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Future<void> _saveLoan() async {
    if (!_formKey.currentState!.validate() ||
        _selectedPerson == null ||
        _loanDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    final principal = double.parse(_amountController.text);
    final int? tenure = _isEMI ? int.tryParse(_tenureController.text) : null;
    double emi = 0;
    double interestRate = 0;

    if (_loanType == "Borrowing" && _isEMI && tenure != null) {
      emi = double.tryParse(_emiController.text) ?? 0;
      interestRate = calculateInterestRate(
        principal: principal,
        emi: emi,
        months: tenure,
      );
    }

    await LoanFunctions.addLoan(
      personName: _selectedPerson!,
      principalAmount: principal,
      annualInterestRate: _loanType == "Borrowing" ? interestRate : 0,
      tenureMonths: _loanType == "Borrowing" ? tenure : null,
      isEmi: _loanType == "Borrowing" ? _isEMI : false,
      date: _loanDate!,
      dueDate: _loanType == "Borrowing" && _isEMI
          ? _emiDueDate ?? DateTime.now()
          : _dueDate ?? DateTime.now(),
      isBorrowed: _loanType == "Borrowing", // ✅ Correctly saves loan type
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Loan (${_loanType.toLowerCase()}) added for $_selectedPerson",
        ),
      ),
    );

    _formKey.currentState!.reset();
    setState(() {
      _loanDate = _dueDate = _emiDueDate = null;
      _isEMI = false;
      _loanType = "Borrowing";
    });
  }

  @override
  Widget build(BuildContext context) {
    final personBox = Hive.box<String>('personBox');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E2E2E),
        title: const Text("Loan Manager"),
      ),
      backgroundColor: const Color(0xFF1B1B1B),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // 🔹 Loan Type Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      value: "Lending",
                      groupValue: _loanType,
                      title: const Text(
                        "Lending",
                        style: TextStyle(color: Colors.white),
                      ),
                      onChanged: (v) => setState(() => _loanType = v!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      value: "Borrowing",
                      groupValue: _loanType,
                      title: const Text(
                        "Borrowing",
                        style: TextStyle(color: Colors.white),
                      ),
                      onChanged: (v) => setState(() => _loanType = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // 🔹 Person dropdown
              ValueListenableBuilder(
                valueListenable: personBox.listenable(),
                builder: (context, Box<String> box, _) {
                  final persons = box.values.toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        value: _selectedPerson,
                        items: persons
                            .map(
                              (p) => DropdownMenuItem(
                                value: p,
                                child: Text(
                                  p,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedPerson = v),
                        dropdownColor: const Color(0xFF2C2C2C),
                        decoration: InputDecoration(
                          labelText: "Select Person",
                          labelStyle: const TextStyle(color: Colors.white70),
                          filled: true,
                          fillColor: const Color(0x73423F3F),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _addPersonDialog,
                        icon: const Icon(Icons.add, color: Colors.white70),
                        label: const Text(
                          "Add New Person",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              Inputf(
                controller: _amountController,
                label: "Loan Amount",
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),

              // Loan Date
              TextFormField(
                readOnly: true,
                onTap: () => _pickDate("loan"),
                decoration: InputDecoration(
                  labelText: _loanDate == null
                      ? "Select Loan Date"
                      : "${_loanDate!.day}/${_loanDate!.month}/${_loanDate!.year}",
                  filled: true,
                  fillColor: const Color(0x73423F3F),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 🔹 Hide normal due date when EMI is turned ON
              if (!_isEMI)
                TextFormField(
                  readOnly: true,
                  onTap: () => _pickDate("due"),
                  decoration: InputDecoration(
                    labelText: _dueDate == null
                        ? "Select Due Date"
                        : "${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}",
                    filled: true,
                    fillColor: const Color(0x73423F3F),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

              // 🔹 Borrowing EMI Section
              if (_loanType == "Borrowing") ...[
                const SizedBox(height: 12),
                SwitchListTile(
                  value: _isEMI,
                  title: const Text(
                    "Paying as EMI",
                    style: TextStyle(color: Colors.white),
                  ),
                  onChanged: (v) => setState(() => _isEMI = v),
                ),
                if (_isEMI) ...[
                  Inputf(
                    controller: _tenureController,
                    label: "Tenure (months)",
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  Inputf(
                    controller: _emiController,
                    label: "EMI Amount",
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    readOnly: true,
                    onTap: () => _pickDate("emi"),
                    decoration: InputDecoration(
                      labelText: _emiDueDate == null
                          ? "Select EMI Due Date"
                          : "${_emiDueDate!.day}/${_emiDueDate!.month}/${_emiDueDate!.year}",
                      filled: true,
                      fillColor: const Color(0x73423F3F),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ],
              ],

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: _saveLoan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD6D77B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                child: const Text(
                  "Save Loan",
                  style: TextStyle(color: Colors.black, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

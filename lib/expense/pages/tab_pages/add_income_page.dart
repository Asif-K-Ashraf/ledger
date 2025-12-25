import 'package:ledger/expense/models_expense/bank_model.dart';
import 'package:ledger/expense/models_expense/income_model.dart';
import 'package:ledger/widget/input.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AddIncomePage extends StatefulWidget {
  const AddIncomePage({super.key});

  @override
  State<AddIncomePage> createState() => _AddIncomePageState();
}

class _AddIncomePageState extends State<AddIncomePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();

  String? _selectedCategory;
  DateTime? _selectedDate;
  String _paymentMode = "Cash";
  String? _selectedBank;

  @override
  void initState() {
    super.initState();
    _initBoxes();
  }

  Future<void> _initBoxes() async {
    await Hive.openBox<String>('incomeCategoryBox');
    await Hive.openBox<BankModel>('bankBox');
    await Hive.openBox<IncomeModel>('incomeBox');
    setState(() {});
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  // 🔹 Add new Bank Dialog
  void _addBankDialog() {
    final TextEditingController bankController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2E2E2E),
        title: const Text("Add Bank", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: bankController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Enter bank name",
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
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD6D77B),
            ),
            onPressed: () async {
              if (bankController.text.trim().isNotEmpty) {
                final bankBox = Hive.box<BankModel>('bankBox');
                await bankBox.add(BankModel(name: bankController.text.trim()));
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text("Save", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  // 🔹 Add new Category Dialog
  void _addCategoryDialog() {
    final TextEditingController categoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2E2E2E),
        title: const Text(
          "Add Category",
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: categoryController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Enter category name",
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
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD6D77B),
            ),
            onPressed: () async {
              final name = categoryController.text.trim();
              if (name.isNotEmpty) {
                final categoryBox = Hive.box<String>('incomeCategoryBox');
                await categoryBox.add(name);
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text("Save", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  // 🔹 Save Income to Hive
  Future<void> _saveIncome() async {
    if (_formKey.currentState!.validate() &&
        _selectedCategory != null &&
        _selectedDate != null) {
      if (_paymentMode == "Bank" && _selectedBank == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Please select a bank")));
        return;
      }

      final incomeBox = Hive.box<IncomeModel>('incomeBox');
      final newIncome = IncomeModel(
        amount: double.parse(_amountController.text),
        category: _selectedCategory!,
        date: _selectedDate!,
        bank: _paymentMode == "Bank" ? _selectedBank : null,
      );

      await incomeBox.add(newIncome);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Income saved successfully")),
      );

      _amountController.clear();
      setState(() {
        _selectedCategory = null;
        _selectedDate = null;
        _paymentMode = "Cash";
        _selectedBank = null;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryBox = Hive.box<String>('incomeCategoryBox');
    final bankBox = Hive.box<BankModel>('bankBox');

    final categories = categoryBox.values.toList();

    return Scaffold(
      backgroundColor: const Color(0xFF1B1B1B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E2E2E),
        title: const Text("Add Income"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // 🔹 Amount Field
              Inputf(
                controller: _amountController,
                label: "Amount",
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value == null || value.isEmpty ? "Enter amount" : null,
              ),
              const SizedBox(height: 16),

              // 🔹 Category Dropdown
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      items: categories
                          .map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(
                                category,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          )
                          .toList(),
                      dropdownColor: const Color(0xFF2C2C2C),
                      decoration: InputDecoration(
                        labelText: "Category",
                        filled: true,
                        fillColor: const Color(0x73423F3F),
                        labelStyle: const TextStyle(color: Colors.white),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onChanged: (value) =>
                          setState(() => _selectedCategory = value),
                      validator: (value) =>
                          value == null ? "Please select a category" : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _addCategoryDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2C2C2C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 🔹 Date Picker
              TextFormField(
                readOnly: true,
                onTap: _pickDate,
                decoration: InputDecoration(
                  labelText: _selectedDate == null
                      ? "Select Date"
                      : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                  filled: true,
                  fillColor: const Color(0x73423F3F),
                  labelStyle: const TextStyle(color: Colors.white),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 🔹 Payment Mode
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      value: "Cash",
                      groupValue: _paymentMode,
                      onChanged: (value) {
                        setState(() {
                          _paymentMode = value!;
                          _selectedBank = null;
                        });
                      },
                      title: const Text(
                        "Cash",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      value: "Bank",
                      groupValue: _paymentMode,
                      onChanged: (value) =>
                          setState(() => _paymentMode = value!),
                      title: const Text(
                        "Bank",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),

              // 🔹 Bank Dropdown
              if (_paymentMode == "Bank")
                ValueListenableBuilder(
                  valueListenable: bankBox.listenable(),
                  builder: (context, Box<BankModel> box, _) {
                    final banks = box.values.toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (banks.isEmpty)
                          TextButton.icon(
                            onPressed: _addBankDialog,
                            icon: const Icon(Icons.add),
                            label: const Text("Add Bank"),
                          )
                        else ...[
                          DropdownButtonFormField<String>(
                            value: _selectedBank,
                            items: banks
                                .map(
                                  (bank) => DropdownMenuItem(
                                    value: bank.name,
                                    child: Text(
                                      bank.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            dropdownColor: const Color(0xFF2C2C2C),
                            decoration: InputDecoration(
                              labelText: "Select Bank",
                              filled: true,
                              fillColor: const Color(0x73423F3F),
                              labelStyle: const TextStyle(color: Colors.white),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            onChanged: (value) =>
                                setState(() => _selectedBank = value),
                          ),
                          TextButton.icon(
                            onPressed: _addBankDialog,
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text("Add another bank"),
                          ),
                        ],
                      ],
                    );
                  },
                ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveIncome,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD6D77B),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "Save Income",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

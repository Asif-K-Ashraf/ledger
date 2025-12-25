import 'dart:io';
import 'package:ledger/expense/models_expense/bank_model.dart';
import 'package:ledger/expense/models_expense/category_model.dart';
import 'package:ledger/expense/models_expense/expense_model.dart';
import 'package:ledger/widget/input.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String? _selectedCategory;
  DateTime? _selectedDate;
  File? _billFile;
  String _paymentMode = "Cash";
  String? _selectedBank;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null && result.files.single.path != null) {
      setState(() => _billFile = File(result.files.single.path!));
    }
  }

  void _addCategoryDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2E2E2E),
        title: const Text(
          "Add Category",
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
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
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                final box = Hive.box<CategoryModel>('categoryBox');
                await box.add(CategoryModel(name: name));
                if (context.mounted) Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text("Save", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void _addBankDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Bank"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter bank name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                final bankBox = Hive.box<BankModel>('bankBox');
                await bankBox.add(BankModel(name: controller.text));
                if (context.mounted) Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> _saveExpense() async {
    if (_formKey.currentState!.validate() &&
        _selectedCategory != null &&
        _selectedDate != null) {
      if (_paymentMode == "Bank" && _selectedBank == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Please select a bank")));
        return;
      }

      final box = Hive.box<ExpenseModel>('expenseBox');
      final newExpense = ExpenseModel(
        amount: double.parse(_amountController.text),
        category: _selectedCategory!,
        date: _selectedDate!,
        notes: _noteController.text.isNotEmpty ? _noteController.text : null,
        bills: _billFile?.path,
        bank: _paymentMode == "Bank" ? _selectedBank : null,
      );

      await box.add(newExpense);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Expense saved successfully")),
      );

      _amountController.clear();
      _noteController.clear();
      setState(() {
        _selectedCategory = null;
        _selectedDate = null;
        _billFile = null;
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
    final bankBox = Hive.box<BankModel>('bankBox');
    final categoryBox = Hive.box<CategoryModel>('categoryBox');

    return Scaffold(
      appBar: AppBar(title: const Text("Add Expense")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Inputf(
                controller: _amountController,
                label: "Amount",
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || v.isEmpty ? "Enter amount" : null,
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder(
                valueListenable: categoryBox.listenable(),
                builder: (context, Box<CategoryModel> box, _) {
                  final categories = box.values.toList();
                  return Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedCategory,
                          items: categories
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.name,
                                  child: Text(
                                    c.name,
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
                          onChanged: (v) => setState(() {
                            _selectedCategory = v;
                          }),
                          validator: (v) =>
                              v == null ? "Please select a category" : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addCategoryDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E2E2E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Icon(Icons.add, color: Colors.white),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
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
              Inputf(controller: _noteController, label: "Note"),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.upload_file),
                    label: const Text("Upload Bill"),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _billFile != null
                          ? _billFile!.path.split('/').last
                          : "No file selected",
                      style: const TextStyle(color: Colors.white70),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      value: "Cash",
                      groupValue: _paymentMode,
                      onChanged: (v) => setState(() => _paymentMode = v!),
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
                      onChanged: (v) => setState(() => _paymentMode = v!),
                      title: const Text(
                        "Bank",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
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
                                  (b) => DropdownMenuItem(
                                    value: b.name,
                                    child: Text(
                                      b.name,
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
                            onChanged: (v) => setState(() => _selectedBank = v),
                            validator: (v) =>
                                _paymentMode == "Bank" && v == null
                                ? "Please select a bank"
                                : null,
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
                onPressed: _saveExpense,
                child: const Text("Save Expense"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

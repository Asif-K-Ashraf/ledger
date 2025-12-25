import 'package:hive_flutter/adapters.dart';
part 'expense_model.g.dart';

@HiveType(typeId: 5)
class ExpenseModel extends HiveObject {
  @HiveField(0)
  int? id;
  @HiveField(1)
  double amount;
  @HiveField(2)
  String category;
  @HiveField(3)
  DateTime date;
  @HiveField(4)
  String? notes;
  @HiveField(5)
  String? bills;
  @HiveField(6)
  String? bank;

  ExpenseModel(
      {required this.amount,
      required this.category,
      required this.date,
      this.bank,
      this.id,
      this.notes,
      this.bills});
}

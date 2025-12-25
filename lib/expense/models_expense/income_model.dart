import 'package:hive_flutter/hive_flutter.dart';

part 'income_model.g.dart';

@HiveType(typeId: 6) 
class IncomeModel extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  double amount;

  @HiveField(2)
  String category;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  String? bank;

  IncomeModel({
    required this.amount,
    required this.category,
    required this.date,
    this.bank,
    this.id,
  });
}

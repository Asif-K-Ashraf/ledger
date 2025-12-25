import 'package:hive_flutter/hive_flutter.dart';
part 'loan_repayment_history_model.g.dart';

@HiveType(typeId: 9)
class LoanRepaymentHistoryModel extends HiveObject {
  @HiveField(0)
  String personName;

  @HiveField(1)
  double repayedAmount;

  @HiveField(2)
  double principalPaid;

  @HiveField(3)
  double? interestPaid; // optional, null if not EMI

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  bool isEmi; // new field to help decide whether to show interest

  LoanRepaymentHistoryModel({
    required this.personName,
    required this.repayedAmount,
    required this.principalPaid,
    this.interestPaid,
    required this.date,
    required this.isEmi,
  });
}

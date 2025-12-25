import 'package:hive/hive.dart';

part 'loan_model.g.dart';

@HiveType(typeId: 10)
class LoanModel extends HiveObject {
  @HiveField(0)
  String personName;

  @HiveField(1)
  double principalAmount;

  @HiveField(2)
  double totalRepayable;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  DateTime dueDate;

  @HiveField(5)
  bool isEMI;

  @HiveField(6)
  int? tenure;

  @HiveField(7)
  double? emiAmount;

  @HiveField(8)
  double repaidAmount;

  @HiveField(9)
  double annualInterestRate;

  @HiveField(10)
  bool isBorrowed;

  @HiveField(11)
  bool isCompleted; // ✅ NEW FIELD

  LoanModel({
    required this.personName,
    required this.principalAmount,
    required this.totalRepayable,
    required this.date,
    required this.dueDate,
    required this.isEMI,
    required this.tenure,
    this.emiAmount,
    required this.repaidAmount,
    required this.annualInterestRate,
    required this.isBorrowed,
    this.isCompleted = false, // ✅ default value
  });

  double get remainingPrincipal => principalAmount - repaidAmount;
}

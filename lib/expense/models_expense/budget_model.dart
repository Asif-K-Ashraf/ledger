import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 60)  
class BudgetModel extends HiveObject {

  @HiveField(0)
  String categoryName;

  @HiveField(1)
  double limit;       

  @HiveField(2)
  int year;            

  @HiveField(3)
  int month;          

  BudgetModel({
    required this.categoryName,
    required this.limit,
    required this.year,
    required this.month,
  });
}

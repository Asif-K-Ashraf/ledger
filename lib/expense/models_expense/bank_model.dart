import 'package:hive/hive.dart';
part 'bank_model.g.dart';

@HiveType(typeId: 3)
class BankModel extends HiveObject {
  @HiveField(0)
  String name;

  BankModel({required this.name});
}

import 'package:hive/hive.dart';

part 'sales_report_model.g.dart';

@HiveType(typeId: 2) // Must be unique across all Hive models
class SalesReportModel extends HiveObject {
  @HiveField(0)
  String? imagepath;

  @HiveField(1)
  String item_name;

  @HiveField(2)
  double price;

  @HiveField(3)
  double retail;

  @HiveField(4)
  int quantitySold;

  @HiveField(5)
  DateTime date;

  SalesReportModel({
    this.imagepath,
    required this.item_name,
    required this.price,
    required this.retail,
    required this.quantitySold,
    required this.date,
  });
}

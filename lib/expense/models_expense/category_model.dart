import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 8)
class CategoryModel extends HiveObject {
  @HiveField(0)
  String name;

  CategoryModel({required this.name});
}

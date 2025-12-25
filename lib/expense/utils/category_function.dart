import 'package:hive_flutter/hive_flutter.dart';
import '../models_expense/category_model.dart';

class CategoryDB {
  static const String _boxName = 'categoryDB';

  static Future<void> addCategory(CategoryModel category) async {
    final box = await Hive.openBox<CategoryModel>(_boxName);
    await box.add(category);
  }

  static Future<List<CategoryModel>> getAllCategories() async {
    final box = await Hive.openBox<CategoryModel>(_boxName);
    return box.values.toList();
  }
}

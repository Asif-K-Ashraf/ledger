import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
part 'inventory_model.g.dart';

@HiveType(typeId: 1)
class InventoryModel extends HiveObject {
  @HiveField(0)
  int? id;
  @HiveField(1)
  String? imagepath;
  @HiveField(2)
  String item_name;
  @HiveField(3)
  double price;
  @HiveField(4)
  double retail;
  @HiveField(5)
  int stock;
  @HiveField(6)
  String category;

  InventoryModel(
      {required this.imagepath,
      required this.item_name,
      required this.price,
      required this.retail,
      required this.stock,
      required this.category,
      this.id});
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../databases/models/inventory_model.dart';

class EditInventoryPopup extends StatefulWidget {
  final InventoryModel item;
  final VoidCallback onUpdated;

  const EditInventoryPopup({
    super.key,
    required this.item,
    required this.onUpdated,
  });

  @override
  State<EditInventoryPopup> createState() => _EditInventoryPopupState();
}

class _EditInventoryPopupState extends State<EditInventoryPopup> {
  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController retailController;
  late TextEditingController stockController;
  String? imagePath;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.item.item_name);
    priceController = TextEditingController(text: widget.item.price.toString());
    retailController = TextEditingController(text: widget.item.retail.toString());
    stockController = TextEditingController(text: widget.item.stock.toString());
    imagePath = widget.item.imagepath;
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        imagePath = pickedFile.path;
      });
    }
  }

  void saveChanges() async {
    widget.item
      ..item_name = nameController.text
      ..price = double.tryParse(priceController.text) ?? 0
      ..retail = double.tryParse(retailController.text) ?? 0
      ..stock = int.tryParse(stockController.text) ?? 0
      ..imagepath = imagePath;

    await widget.item.save();
    widget.onUpdated();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2C2C2C),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: const Text("Edit Item", style: TextStyle(color: Colors.white)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: pickImage,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imagePath != null
                    ? Image.file(File(imagePath!), width: 100, height: 100, fit: BoxFit.cover)
                    : Container(
                        width: 100,
                        height: 100,
                        color: Colors.grey[800],
                        child: const Icon(Icons.camera_alt, color: Colors.white),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: "Item Name", labelStyle: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Price", labelStyle: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: retailController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Retail Price", labelStyle: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: stockController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Stock", labelStyle: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel", style: TextStyle(color: Colors.white)),
        ),
        ElevatedButton(
          onPressed: saveChanges,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          child: const Text("Save"),
        ),
      ],
    );
  }
}
